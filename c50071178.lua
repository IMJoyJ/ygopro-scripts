--闇魔導の覇王
local s,id,o=GetID()
-- 注册记述卡名「暗」以及这张卡的手卡特殊召唤、抗性赋予与破坏低攻击力怪兽等效果
function s.initial_effect(c)
	-- 在卡片信息中记录记述卡名「暗」(59197169)
	aux.AddCodeList(c,59197169)
	-- ①：场上有表侧表示的「暗」或者2张以上里侧表示的卡存在的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：只要自己场上有里侧表示的卡存在，场上的这张卡不会成为对方的效果的对象，不会被对方的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.dcon)
	-- 设置不会成为对方效果对象的过滤值（仅己方效果可选作对象）
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 设置不会被对方效果破坏的过滤值（免疫对方效果破坏）
	e3:SetValue(aux.indoval)
	c:RegisterEffect(e3)
	-- ③：比这张卡攻击力低的怪兽攻击宣言时，或者场上的比这张卡攻击力低的怪兽把效果发动时才能发动。那只怪兽破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_ATTACK_ANNOUNCE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.descon)
	e4:SetTarget(s.destg)
	e4:SetOperation(s.desop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetDescription(aux.Stringid(id,1))
	e5:SetType(EFFECT_TYPE_QUICK_O)
	e5:SetCode(EVENT_CHAINING)
	e5:SetCondition(s.descon2)
	e5:SetTarget(s.destg2)
	e5:SetOperation(s.desop2)
	c:RegisterEffect(e5)
end
-- 过滤函数：检查卡片是否为表侧表示的「暗」(59197169)
function s.cfilter(c)
	return c:IsCode(59197169) and c:IsFaceup()
end
-- ①效果的发动条件检查：场上存在表侧表示的「暗」、2张以上里侧表示的卡，或场地环境视为「暗」
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查双方场上是否存在至少1张表侧表示的「暗」
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		-- 检查双方场上是否存在至少2张里侧表示的卡
		or Duel.IsExistingMatchingCard(Card.IsFacedown,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,2,nil)
		-- 检查当前生效的场地环境是否为「暗」
		or Duel.IsEnvironment(59197169)
end
-- ①效果的目标检查：确认自己怪兽区有空位且这张卡可以通常特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置本次效果操作信息为特殊召唤这张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若这张卡仍与当前连锁有联系，则以表侧表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的适用条件检查：自己场上存在里侧表示的卡时适用
function s.dcon(e)
	-- 检查自己场上是否存在至少1张里侧表示的卡
	return Duel.IsExistingMatchingCard(Card.IsFacedown,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
-- ③效果（攻击宣言分支）的发动条件：检查攻击宣言的怪兽攻击力是否低于这张卡
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:GetFirst():IsAttackAbove(e:GetHandler():GetAttack())
end
-- ③效果（攻击宣言分支）的目标检查：确认攻击怪兽可被破坏并关联为当前连锁的处理对象
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取本次攻击宣言的攻击怪兽
	local tc=Duel.GetAttacker()
	if chk==0 then return tc:IsDestructable() end
	-- 将攻击怪兽设为当前连锁的处理对象
	Duel.SetTargetCard(tc)
	-- 设置本次效果操作信息为破坏该攻击怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
end
-- ③效果（攻击宣言分支）的处理函数：若攻击怪兽仍与连锁有联系且为怪兽，则将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次攻击宣言的攻击怪兽
	local tc=Duel.GetAttacker()
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) then
		-- 以效果破坏该攻击怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ③效果（怪兽效果发动分支）的发动条件：检查场上发动怪兽效果的怪兽在发动时攻击力是否低于这张卡
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁ev发生时发动效果怪兽的攻击力
	local atk=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_ATTACK)
	return re:GetHandler():IsOnField() and re:GetHandler():IsRelateToEffect(re) and re:IsActiveType(TYPE_MONSTER)
		and e:GetHandler():GetAttack()>atk
end
-- ③效果（怪兽效果发动分支）的目标检查：确认发动效果的怪兽可被破坏并记录操作信息
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=re:GetHandler()
	if chk==0 then return tc:IsDestructable() end
	-- 设置本次效果操作信息为破坏发动效果的怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
end
-- ③效果（怪兽效果发动分支）的处理函数：若发动效果的怪兽仍与该连锁有联系且在怪兽区，则将其破坏
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	local tc=re:GetHandler()
	if tc:IsRelateToChain(ev) and tc:IsLocation(LOCATION_MZONE) then
		-- 以效果破坏该发动效果的怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
