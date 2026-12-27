--零鳥獣シルフィーネ
-- 效果：
-- 鸟兽族4星怪兽×2
-- 1回合1次，把这张卡1个超量素材取除才能发动。对方场上表侧表示存在的全部卡的效果无效，这张卡的攻击力上升这张卡以外的场上表侧表示存在的卡数量×300的数值。这张卡的效果直到下次的自己的准备阶段时适用。
function c86848580.initial_effect(c)
	-- 鸟兽族4星怪兽×2（定义该超量怪兽的超量召唤素材条件）。
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_WINDBEAST),4,2)
	c:EnableReviveLimit()
	-- 1回合1次，把这张卡1个超量素材取除才能发动。对方场上表侧表示存在的全部卡的效果无效，这张卡的攻击力上升这张卡以外的场上表侧表示存在的卡数量×300的数值。这张卡的效果直到下次的自己的准备阶段时适用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(86848580,0))  --"效果无效"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c86848580.discost)
	e1:SetTarget(c86848580.distg)
	e1:SetOperation(c86848580.disop)
	c:RegisterEffect(e1)
end
-- 发动代价：检查并取除这张卡的1个超量素材（REASON_COST）。
function c86848580.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 发动条件检测：检查对方场上是否存在可被无效效果的表侧表示卡（aux.NegateAnyFilter）。
function c86848580.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判定对方场上至少存在1张可被无效的表侧表示的卡（怪兽/魔法/陷阱/陷阱怪兽）。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil) end
end
-- 效果处理：获取对方场上所有可被无效的表侧表示卡，逐一赋予效果无效（直到下次自己的准备阶段），随后若自身仍与效果关联且表侧表示，则按自身以外场上表侧表示卡数量×300提升攻击力（持续至下次自己的准备阶段）。
function c86848580.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上所有满足aux.NegateAnyFilter的表侧表示卡片组。
	local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,nil)
	local tc=g:GetFirst()
	if not tc then return end
	local c=e:GetHandler()
	while tc do
		-- 对方场上表侧表示存在的全部卡的效果无效（通过EFFECT_DISABLE无效化怪兽的永续/诱发等效果，持续至第2个准备阶段或离场/变里侧）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,2)
		tc:RegisterEffect(e1)
		-- 对方场上表侧表示存在的全部卡的效果无效（通过EFFECT_DISABLE_EFFECT无效化已发动或待发动的效果）。【缺陷/YGO307】缺少e2:SetValue(RESET_TURN_SET)：在ocgcore/processor.cpp:2067与4115中，EFFECT_DISABLE_EFFECT生成EFFECT_DISABLE_CHAIN时其reset_flag直接取deffect->get_value()；漏写SetValue(RESET_TURN_SET)会导致该卡发动效果后若变为里侧表示，生成的EFFECT_DISABLE_CHAIN可能无法在翻面时正确重置而继续无效该连锁。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 设置e2为EFFECT_DISABLE_EFFECT。【缺陷/YGO307】缺少e2:SetValue(RESET_TURN_SET)！虽然e2的SetReset包含RESETS_STANDARD（含RESET_TURN_SET），但ocgcore源码processor.cpp:2067及4115在构建EFFECT_DISABLE_CHAIN时将reset_flag设为RESET_EVENT|deffect->get_value()（仅读取SetValue的值）；不设RESET_TURN_SET会导致相关连锁无效效果在卡片变为里侧表示时无法按规则正确重置，应在e2上补充e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,2)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 对方场上表侧表示存在的全部卡的效果无效（若为陷阱怪兽，额外赋予EFFECT_DISABLE_TRAPMONSTER使其陷阱怪兽效果也被无效）。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,2)
			tc:RegisterEffect(e3)
		end
		tc=g:GetNext()
	end
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 计算这张卡以外的双方场上所有表侧表示卡的数量并乘以300，得到攻击力上升值。
	local atk=Duel.GetMatchingGroupCount(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)*300
	if atk>0 then
		-- 这张卡的攻击力上升这张卡以外的场上表侧表示存在的卡数量×300的数值。这张卡的效果直到下次的自己的准备阶段时适用。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_STANDBY,2)
		c:RegisterEffect(e1)
	end
end
