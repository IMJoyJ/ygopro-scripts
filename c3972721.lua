--グリード・グラード
-- 效果：
-- 自己把对方场上表侧表示存在的同调怪兽战斗或者卡的效果破坏的回合才能发动。从自己卡组抽2张卡。
function c3972721.initial_effect(c)
	-- 卡片发动效果：自己把对方场上表侧表示存在的同调怪兽战斗或者卡的效果破坏的回合才能发动。从自己卡组抽2张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_END_PHASE)
	e1:SetCondition(c3972721.condition)
	e1:SetTarget(c3972721.target)
	e1:SetOperation(c3972721.activate)
	c:RegisterEffect(e1)
	if not c3972721.global_check then
		c3972721.global_check=true
		-- 全局事件监听初始化，注册不入连锁的持续效果 ge1 监听场上卡片被破坏事件（EVENT_DESTROYED），记录当回合把对方表侧同调怪兽破坏的玩家（对应“自己把对方场上表侧表示存在的同调怪兽战斗或者卡的效果破坏的回合才能发动”）
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_DESTROYED)
		ge1:SetOperation(c3972721.checkop)
		-- 将全局监听效果 ge1 注册给玩家 0 以持续监控整场决斗中的破坏事件
		Duel.RegisterEffect(ge1,0)
	end
end
-- 破坏事件监听回调，遍历被破坏的卡组 eg，筛选原本位于怪兽区且表侧存在（含战斗中翻开的里侧同调怪兽，符合官方 FAQ 13826）并被对方破坏的同调怪兽，并标记对应破坏者玩家（【真缺陷】第32行用 ~= 判定对方操作，详见该行注释）
function c3972721.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local p1=false
	local p2=false
	while tc do
		if tc:IsType(TYPE_SYNCHRO) and tc:IsPreviousLocation(LOCATION_MZONE)
			and ((tc:IsReason(REASON_BATTLE) and bit.band(tc:GetBattlePosition(),POS_FACEUP)~=0)
			or (not tc:IsReason(REASON_BATTLE) and tc:IsPreviousPosition(POS_FACEUP)))
			-- 【真实缺陷/YGO104】判定“对方破坏”误用 tc:GetPreviousControler()~=tc:GetReasonPlayer()；当同调怪兽因规则/失去对象/自爆等原因被破坏且原因玩家为 PLAYER_NONE（2，见 ocgcore card.cpp:1661）时，0~=2 与 1~=2 均成立，且第33行会落入 else 分支将 p2 置为 true，错误地给玩家 1 注册可发动标记导致其可违规抽2张卡；应改为 and tc:GetReasonPlayer()==1-tc:GetPreviousControler() then
			and tc:GetPreviousControler()~=tc:GetReasonPlayer() then
			if tc:GetReasonPlayer()==0 then p1=true else p2=true end
		end
		tc=eg:GetNext()
	end
	-- 若标记玩家 0 破坏了对方表侧同调怪兽，则为其注册持续至回合结束的 FlagEffect
	if p1 then Duel.RegisterFlagEffect(0,3972721,RESET_PHASE+PHASE_END,0,1) end
	-- 若标记玩家 1 破坏了对方表侧同调怪兽，则为其注册持续至回合结束的 FlagEffect
	if p2 then Duel.RegisterFlagEffect(1,3972721,RESET_PHASE+PHASE_END,0,1) end
end
-- 发动条件函数，检查发动者 tp 本回合是否已满足破坏对方表侧同调怪兽的标记条件
function c3972721.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断玩家 tp 的卡号 FlagEffect 数量是否不为 0
	return Duel.GetFlagEffect(tp,3972721)~=0
end
-- 发动检查与目标信息设置函数，验证能否抽2张卡并设置对象玩家、参数及操作信息
function c3972721.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家 tp 是否可以效果抽2张卡（若卡组不足2张则无法发动，符合官方裁定）
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将发动者 tp 设为效果的对象玩家
	Duel.SetTargetPlayer(tp)
	-- 将抽卡数量 2 设为效果的对象参数
	Duel.SetTargetParam(2)
	-- 设置操作信息：预计玩家 tp 抽 2 张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 效果处理函数，读取对象玩家和参数并执行抽2张卡
function c3972721.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象玩家 p 和对象参数 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果为原因抽 d 张卡（2张）
	Duel.Draw(p,d,REASON_EFFECT)
end
