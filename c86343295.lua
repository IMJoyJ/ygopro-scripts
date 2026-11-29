--暗黒魔族ギルファー・デーモン－暗黒魔炎葬
local s,id,o=GetID()
-- 注册这张卡的效果：手卡发动的抽卡丢卡并降低对方怪兽攻击力的诱发即时效果，以及墓地发动的自身特殊召唤的诱发选发效果
function s.initial_effect(c)
	-- ①：自己·对方的主要阶段，把这张卡从手卡送去墓地才能发动。自己抽1张，那之后选1张手卡丢弃。此外，对方场上的怪兽的攻击力直到回合结束时下降500。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_HANDES_SELF+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.drcon)
	e1:SetCost(s.drcost)
	e1:SetTarget(s.drtg)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在，这张卡以外的自己的恶魔族怪兽被战斗破坏时或者把怪兽战斗破坏时才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 效果①的发动条件检查：判断当前是否处于主要阶段
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 返回当前是否为自己或对方的主要阶段
	return Duel.IsMainPhase()
end
-- 效果①的代价处理：检查并把自身从手卡送去墓地
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 把这张卡作为发动代价送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 效果①的目标检查：确认自己能否抽1张卡，并设置对象玩家、参数及抽卡与丢弃手卡的操作信息
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为发动玩家tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为1
	Duel.SetTargetParam(1)
	-- 声明自己将抽1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	-- 声明自己将丢弃1张手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- 效果①的处理：抽1张卡并选1张手卡丢弃，之后使对方场上的怪兽攻击力直到回合结束时下降500
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象玩家
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 让对象玩家抽1张卡，若抽卡数量不为0则继续执行丢弃手卡处理
	if Duel.Draw(p,1,REASON_EFFECT)~=0 then
		-- 发送选择提示，让玩家选择要丢弃的手卡
		Duel.Hint(HINT_SELECTMSG,p,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
		-- 从玩家手卡中选择1张可以因效果丢弃的卡
		local dg=Duel.SelectMatchingCard(p,Card.IsDiscardable,p,LOCATION_HAND,0,1,1,nil,REASON_DISCARD+REASON_EFFECT)
		if dg:GetCount()>0 then
			-- 中断效果处理，使抽卡与之后的丢弃手卡视为不同时处理
			Duel.BreakEffect()
			-- 洗切玩家的手卡
			Duel.ShuffleHand(p)
			-- 将选中的手卡作为效果丢弃送去墓地
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
		end
	end
	-- 此外，对方场上的怪兽的攻击力直到回合结束时下降500。②：这张卡在墓地存在，这张卡以外的自己的恶魔族怪兽被战斗破坏时或者把怪兽战斗破坏时才能发动，把这张卡特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetValue(-500)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 注册使对方场上怪兽攻击力直到回合结束时下降500的场地效果
	Duel.RegisterEffect(e1,tp)
end
-- 过滤函数：判断被战斗破坏的怪兽或其战斗对象是否为自己控制过的恶魔族怪兽
function s.bdfilter(c,tp)
	if c:IsRace(RACE_FIEND) and c:IsPreviousControler(tp) then return true end
	local rc=c:GetBattleTarget()
	return rc and rc:IsRace(RACE_FIEND)
		and (not rc:IsLocation(LOCATION_MZONE) and rc:IsPreviousControler(tp)
			or rc:IsLocation(LOCATION_MZONE) and rc:IsControler(tp))
end
-- 效果②的发动条件检查：确认自身未被本次战斗破坏，且存在满足条件的自己恶魔族怪兽参与了战斗破坏
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler()) and eg:IsExists(s.bdfilter,1,nil,tp)
end
-- 效果②的目标检查（部分）：检查自己怪兽区空位以及自身是否满足特殊召唤条件
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 声明将这张卡特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的处理：从墓地特殊召唤这张卡，并为其附加从场上离开时除外的效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍在连锁关联且不受王家长眠之谷效果阻碍后，以表侧表示特殊召唤自身
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
