--ファイアウォール・ドラゴン・ダークフルード
-- 效果：
-- 效果怪兽3只以上
-- ①：这张卡连接召唤的场合才能发动。自己墓地的电子界族怪兽种类（仪式·融合·同调·超量）数量的指示物给这张卡放置。
-- ②：这张卡的攻击力在战斗阶段内上升这张卡的指示物数量×2500。
-- ③：对方把怪兽的效果发动时，把这张卡1个指示物取除才能发动。那个发动无效。这个效果在从这张卡的攻击宣言时到伤害步骤结束时发动的场合，这张卡再1次可以继续攻击。
function c68934651.initial_effect(c)
	c:EnableCounterPermit(0x52)
	-- 添加连接召唤手续：要求3只以上效果怪兽作为连接素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_EFFECT),3)
	c:EnableReviveLimit()
	-- ①：这张卡连接召唤的场合才能发动。自己墓地的电子界族怪兽种类（仪式·融合·同调·超量）数量的指示物给这张卡放置。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(68934651,0))
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c68934651.ctcon)
	e1:SetTarget(c68934651.cttg)
	e1:SetOperation(c68934651.ctop)
	c:RegisterEffect(e1)
	-- ②：这张卡的攻击力在战斗阶段内上升这张卡的指示物数量×2500。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c68934651.atkcon)
	e2:SetValue(c68934651.atkval)
	c:RegisterEffect(e2)
	-- ③：对方把怪兽的效果发动时，把这张卡1个指示物取除才能发动。那个发动无效。这个效果在从这张卡的攻击宣言时到伤害步骤结束时发动的场合，这张卡再1次可以继续攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(68934651,1))
	e3:SetCategory(CATEGORY_NEGATE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c68934651.discon)
	e3:SetCost(c68934651.discost)
	e3:SetTarget(c68934651.distg)
	e3:SetOperation(c68934651.disop)
	c:RegisterEffect(e3)
end
-- 定义①效果的发动条件函数：检查这张卡是否是通过连接召唤特殊召唤的
function c68934651.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 定义卡片过滤函数：检查卡片是否为电子界族且属于指定种类type（融合·仪式·同调·超量）
function c68934651.cfilter(c,type)
	return c:IsRace(RACE_CYBERSE) and c:IsType(type)
end
-- 定义①效果的发动检测函数：统计自己墓地中电子界族的融合·仪式·同调·超量怪兽种类数，检查是否大于0且这张卡能否放置对应数量的0x52指示物
function c68934651.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=0
	for i,type in ipairs({TYPE_FUSION,TYPE_RITUAL,TYPE_SYNCHRO,TYPE_XYZ}) do
		-- 检查自己墓地中是否存在至少1只满足条件的电子界族指定种类怪兽
		if Duel.IsExistingMatchingCard(c68934651.cfilter,tp,LOCATION_GRAVE,0,1,nil,type) then
			ct=ct+1
		end
	end
	if chk==0 then return ct>0 and e:GetHandler():IsCanAddCounter(0x52,ct) end
end
-- 定义①效果的处理函数：若这张卡表侧表示且与效果关联，则重新统计自己墓地的电子界族怪兽种类数（融合·仪式·同调·超量）并给这张卡放置对应数量的指示物
function c68934651.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	local ct=0
	for i,type in ipairs({TYPE_FUSION,TYPE_RITUAL,TYPE_SYNCHRO,TYPE_XYZ}) do
		-- 结算时再次检查自己墓地中是否存在满足条件的电子界族指定种类怪兽
		if Duel.IsExistingMatchingCard(c68934651.cfilter,tp,LOCATION_GRAVE,0,1,nil,type) then
			ct=ct+1
		end
	end
	if ct>0 then
		c:AddCounter(0x52,ct)
	end
end
-- 定义②效果的适用条件函数：仅在战斗阶段内（从战斗阶段开始到战斗阶段结束）返回true
function c68934651.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段
	local ph=Duel.GetCurrentPhase()
	return ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE
end
-- 定义②效果的攻击力加成值：这张卡上放置的0x52指示物数量×2500
function c68934651.atkval(e,c)
	return c:GetCounter(0x52)*2500
end
-- 定义③效果的发动条件函数：对方发动怪兽效果、这张卡未被战斗破坏且该连锁的发动可被无效时才能发动
function c68934651.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动者是否为对方、这张卡未处于被战斗破坏状态、连锁ev可被无效且发动的为怪兽效果
	return rp==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev) and re:IsActiveType(TYPE_MONSTER)
end
-- 定义③效果的发动代价函数：检查并从这张卡上取除1个0x52指示物
function c68934651.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x52,1,REASON_COST) end
	e:GetHandler():RemoveCounter(tp,0x52,1,REASON_COST)
end
-- 定义③效果的目标函数：记录此次发动时这张卡是否为攻击怪兽（用于结算时判断是否追加连续攻击），并登记无效发动的操作信息
function c68934651.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁0的CATEGORY_NEGATE操作信息，对象为被响应的连锁卡组eg，数量1
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 检查当前攻击怪兽是否为这张卡，若是在攻击宣言时到伤害步骤结束时期间发动则将label设为1
	if Duel.GetAttacker()==e:GetHandler() then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
end
-- 定义③效果的处理函数：无效对方怪兽效果的发动；若在攻击期间发动且满足连续攻击条件，则让这张卡可再进行1次攻击
function c68934651.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 使连锁ev的发动无效（静态分析YGO310提示未检查返回值，但按官方裁定与卡文，只要满足在攻击宣言时至伤害步骤结束时发动的条件即适用追加攻击，不以成功无效为前提，此处属静态误报/合法惯用法）
	Duel.NegateActivation(ev)
	if e:GetLabel()==1 and c:IsRelateToEffect(e) and c:IsChainAttackable(0) then
		-- 让这张卡再1次可以继续攻击
		Duel.ChainAttack()
	end
end
