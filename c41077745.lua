--E・HERO アイスエッジ
-- 效果：
-- 1回合1次，自己的主要阶段一丢弃1张手卡发动。这个回合这张卡可以直接攻击对方玩家。此外，这张卡直接攻击给与对方基本分战斗伤害时，可以把对方的魔法与陷阱卡区域盖放的1张卡破坏。
function c41077745.initial_effect(c)
	-- 1回合1次，自己的主要阶段一丢弃1张手卡发动。这个回合这张卡可以直接攻击对方玩家。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(41077745,0))  --"直接攻击"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c41077745.datcon)
	e1:SetCost(c41077745.datcost)
	e1:SetOperation(c41077745.datop)
	-- 【真实缺陷 / YGO400】本效果条件datcon仅判断Duel.GetCurrentPhase()==PHASE_MAIN1，未校验先攻第1回合或无法进入战斗阶段（EFFECT_CANNOT_BP）的情况；官方FAQ明确裁定这些回合不能发动，当前脚本会错误允许玩家丢手卡空发动。正确做法是补充Duel.IsAbleToEnterBP()或改用aux.bpcon。
	c:RegisterEffect(e1)
	-- 此外，这张卡直接攻击给与对方基本分战斗伤害时，可以把对方的魔法与陷阱卡区域盖放的1张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(41077745,1))  --"魔陷破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DAMAGE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(c41077745.descon)
	e2:SetTarget(c41077745.destg)
	e2:SetOperation(c41077745.desop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件判断：目前仅检查当前是否为主要阶段1。【真实缺陷 / YGO400】未校验先攻第1回合及能否进入战斗阶段（Duel.IsAbleToEnterBP()），违背官方FAQ裁定。
function c41077745.datcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为主要阶段1。【真实缺陷 / YGO400】缺少先攻第1回合和EFFECT_CANNOT_BP检查，应改为Duel.IsAbleToEnterBP()或配合aux.bpcon。
	return Duel.GetCurrentPhase()==PHASE_MAIN1
end
-- ①效果的发动代价：确认有可丢弃手卡并丢弃1张手卡。
function c41077745.datcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：确认自己手卡至少有1张可以丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 以代价和丢弃原因从自己手卡选择并丢弃1张卡。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ①效果处理：给自身赋予本回合可以直接攻击对方玩家的效果。【附加裁定缺陷】条件写了and c:IsFaceup()，但官方FAQ明确裁定处理时此卡变成里侧守备表示也仍适用直接攻击效果（同回合变回攻击表示时可直接攻击），多写IsFaceup会导致该情形下漏赋效果。
function c41077745.datop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这个回合这张卡可以直接攻击对方玩家。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- ②效果的发动条件判断：确认受到战斗伤害的是对方玩家且此次攻击无攻击对象（即直接攻击）。
function c41077745.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断承受战斗伤害的玩家不是自己且攻击目标为空（直接攻击）。
	return ep~=tp and Duel.GetAttackTarget()==nil
end
-- 定义②效果的对象过滤函数：筛选里侧表示且序号不为5（排除场地区域）的卡。
function c41077745.filter(c)
	return c:IsFacedown() and c:GetSequence()~=5
end
-- ②效果的对象选择与操作信息设置：选择对方魔法与陷阱区域盖放的1张卡作为对象并登记破坏信息。
function c41077745.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(1-tp) and c41077745.filter(chkc) end
	-- 发动前提检查：确认对方魔法与陷阱区域至少存在1张满足filter条件的盖放卡。
	if chk==0 then return Duel.IsExistingTarget(c41077745.filter,tp,0,LOCATION_SZONE,1,nil) end
	-- 向控制者显示选择提示信息：请选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让控制者选择对方魔法与陷阱区域1张里侧表示的非场地卡作为破坏对象。
	local g=Duel.SelectTarget(tp,c41077745.filter,tp,0,LOCATION_SZONE,1,1,nil)
	-- 设置连锁操作信息：预计破坏选定的1张对象卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果处理：若对象卡仍为里侧表示且与效果保持关联，将其破坏。
function c41077745.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时选定的对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() and tc:IsRelateToEffect(e) then
		-- 以效果原因破坏对象卡。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
