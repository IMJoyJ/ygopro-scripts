--FA－クリスタル・ゼロ・ランサー
-- 效果：
-- 水属性6星怪兽×3
-- 这张卡也能在自己场上的5阶水属性超量怪兽上面重叠来超量召唤。
-- ①：这张卡的攻击力上升这张卡的超量素材数量×500。
-- ②：1回合1次，把这张卡1个超量素材取除才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效。
-- ③：场上的这张卡被战斗·效果破坏的场合，可以作为代替把这张卡1个超量素材取除。
function c99469936.initial_effect(c)
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER),6,3,c99469936.ovfilter,aux.Stringid(99469936,0))  --"是否在水属性·5阶超量怪兽上面重叠超量召唤？"
	c:EnableReviveLimit()
	-- ①：这张卡的攻击力上升这张卡的超量素材数量×500。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(c99469936.atkval)
	c:RegisterEffect(e1)
	-- ③：场上的这张卡被战斗·效果破坏的场合，可以作为代替把这张卡1个超量素材取除。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c99469936.reptg)
	c:RegisterEffect(e2)
	-- ②：1回合1次，把这张卡1个超量素材取除才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(99469936,2))  --"效果无效"
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(c99469936.cost)
	e3:SetTarget(c99469936.target)
	e3:SetOperation(c99469936.operation)
	c:RegisterEffect(e3)
end
-- 叠放超量召唤过滤函数：筛选对方/自己指定的表侧表示、阶级为5且属性为水属性的怪兽（用于指示可重叠超量召唤的5阶水属性超量怪兽）。
function c99469936.ovfilter(c)
	return c:IsFaceup() and c:IsRank(5) and c:IsAttribute(ATTRIBUTE_WATER)
end
-- 攻击力数值计算函数：返回这张卡当前超量素材数量×500作为攻击力上升值。
function c99469936.atkval(e,c)
	return c:GetOverlayCount()*500
end
-- 破坏代替效果的目标函数：在chk==0阶段确认本次破坏并非由代替破坏引起，且这张卡至少可以按效果原因取除1个超量素材。
function c99469936.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsReason(REASON_REPLACE)
		and e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_EFFECT) end
	-- 询问控制者是否选择使用这张卡的效果（取除1个超量素材）来代替本次破坏。
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then
		e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_EFFECT)
		return true
	else return false end
end
-- 效果②的发动代价函数：检查并在发动时按COST原因取除这张卡的1个超量素材。
function c99469936.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 效果②的target函数：确认对方主要怪兽区至少存在1只满足aux.NegateMonsterFilter的可被无效效果的表侧表示怪兽。
function c99469936.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方主要怪兽区是否存在至少1只表侧表示且未被无效的效果怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
end
-- 效果②的处理函数：获取对方场上全部满足aux.NegateMonsterFilter的表侧表示怪兽，逐一附加直到回合结束时生效的EFFECT_DISABLE和EFFECT_DISABLE_EFFECT。
function c99469936.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方主要怪兽区全部表侧表示且未被无效的效果怪兽组成的卡片组。
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		-- 对方场上的全部表侧表示怪兽的效果直到回合结束时无效（赋予针对怪兽本体效果的EFFECT_DISABLE）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 对方场上的全部表侧表示怪兽的效果直到回合结束时无效（赋予针对其已/将发动效果连锁的EFFECT_DISABLE_EFFECT）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【脚本缺陷/YGO307】缺少e2:SetValue(RESET_TURN_SET)。经核对D:\Git\ygopro\ocgcore\processor.cpp（第2060/4109行），引擎生成EFFECT_DISABLE_CHAIN时直接使用EFFECT_DISABLE_EFFECT的value作为reset_flag（RESET_EVENT | deffect->get_value()）；此处未设置value导致默认值为0、缺少RESET_TURN_SET，怪兽发动效果后若变为里侧表示，其EFFECT_DISABLE_CHAIN不会正确重置，可能错误地仍使其效果无效。应补上e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
