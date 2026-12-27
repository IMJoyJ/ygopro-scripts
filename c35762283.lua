--凡骨の意地
-- 效果：
-- 当抽卡阶段抽到的卡是通常怪兽的场合，向对方展示抽到的卡，就可以再抽1张卡。
function c35762283.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 当抽卡阶段抽到的卡是通常怪兽的场合，向对方展示抽到的卡，就可以再抽1张卡。（缺陷提示：e2 遗漏了 e2:SetCategory(CATEGORY_DRAW)，应补上以匹配 drtg 中的 CATEGORY_DRAW 操作信息。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(35762283,0))  --"抽卡"
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DRAW)
	e2:SetCondition(c35762283.drcon)
	e2:SetCost(c35762283.drcost)
	e2:SetTarget(c35762283.drtg)
	e2:SetOperation(c35762283.drop)
	c:RegisterEffect(e2)
end
-- 发动条件函数：限定在自己的抽卡阶段
function c35762283.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己且当前阶段为抽卡阶段
	return Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_DRAW
end
-- 过滤函数：筛选未被公开的通常怪兽
function c35762283.filter(c)
	return c:IsType(TYPE_NORMAL) and not c:IsPublic()
end
-- 发动代价函数：检查本次抽卡玩家是否为自己且抽到的卡中存在未公开的通常怪兽；处理时将1张展示给对方看并洗切手卡
function c35762283.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return ep==tp and eg:IsExists(c35762283.filter,1,nil) end
	local g=eg:Filter(c35762283.filter,nil)
	if g:GetCount()==1 then
		-- 当符合条件的抽到卡只有1张时，直接向对方展示该卡
		Duel.ConfirmCards(1-tp,g)
		-- 展示完毕后洗切自己手卡以隐藏手牌位置信息
		Duel.ShuffleHand(tp)
	else
		-- 当符合条件的抽到卡多于1张时，向自己发送选择提示：请选择给对方确认的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将玩家选中的1张通常怪兽向对方展示
		Duel.ConfirmCards(1-tp,sg)
		-- 展示完毕后洗切自己手卡
		Duel.ShuffleHand(tp)
	end
end
-- 发动检测与目标设定函数：检查自己能否抽1张卡，并设定对象玩家为自己、参数为1及抽卡操作信息（【静态诊断确认：真实脚本缺陷 / YGO316】drtg 无条件登记了 CATEGORY_DRAW，但 e2 注册时完全遗漏 SetCategory(CATEGORY_DRAW)，导致检查静态效果分类时无法识别 e2 为抽卡效果。）
function c35762283.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否处于可以按效果抽1张卡的状态
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为1（抽卡数量）
	Duel.SetTargetParam(1)
	-- 登记当前连锁的抽卡操作信息（【静态诊断确认：真实脚本缺陷 / YGO316】此处无条件声明了 CATEGORY_DRAW 且 drop 执行 Duel.Draw，但效果 e2 完全省略了 e2:SetCategory(CATEGORY_DRAW)，会导致依赖 Effect.IsHasCategory(CATEGORY_DRAW) 的判定或 AI 漏判，修复思路是在注册 e2 时补写 e2:SetCategory(CATEGORY_DRAW)。）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理函数：读取连锁记录的对象玩家与抽卡数量并执行抽卡
function c35762283.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家(p)和对象参数(d)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让对象玩家p按效果原因抽取d张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
