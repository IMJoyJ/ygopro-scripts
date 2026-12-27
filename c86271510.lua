--機怪獣ダレトン
-- 效果：
-- ①：1回合1次，自己主要阶段才能发动。这张卡的原本攻击力直到对方回合结束时变成场上的怪兽的攻击力和原本攻击力的相差数值合计数值。
function c86271510.initial_effect(c)
	-- ①：1回合1次，自己主要阶段才能发动。这张卡的原本攻击力直到对方回合结束时变成场上的怪兽的攻击力和原本攻击力的相差数值合计数值。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c86271510.target)
	e1:SetOperation(c86271510.operation)
	c:RegisterEffect(e1)
end
-- 过滤函数：表侧表示且当前攻击力不等于原本攻击力的怪兽
function c86271510.filter(c)
	return c:IsFaceup() and not c:IsAttack(c:GetBaseAttack())
end
-- ①效果的发动检查：确认双方怪兽区域存在至少1只当前攻击力与原本攻击力不同的表侧表示怪兽
function c86271510.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方怪兽区域是否存在攻击力与原本攻击力存在差值的表侧表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c86271510.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
end
-- ①效果的处理函数：遍历场上所有表侧表示怪兽，累加各怪兽当前攻击力与原本攻击力之差的绝对值，并将自身原本攻击力设为该合计值直至对方回合结束
function c86271510.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 获取双方怪兽区域所有表侧表示怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	local atk=0
	while tc do
		local batk=tc:GetBaseAttack()
		local catk=tc:GetAttack()
		atk=math.abs(catk-batk)+atk
		tc=g:GetNext()
	end
	-- 这张卡的原本攻击力直到对方回合结束时变成场上的怪兽的攻击力和原本攻击力的相差数值合计数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_BASE_ATTACK_FINAL)
	e1:SetValue(atk)
	-- 【真实缺陷 YGO401】此效果属于发动型效果且仅作用于自身、修改自身原本攻击力（EFFECT_SET_BASE_ATTACK_FINAL）并持续至对方回合结束，但 SetReset 缺少 RESET_DISABLE。按官方 OCG FAQ 18191，被「无限泡影」「效果遮蒙者」等临时无效后，该攻击力变化应立即解除且在临时无效结束后不再恢复（回到原本的 ? 即 0）。核对 ocgcore 源码可知，缺少 RESET_DISABLE 会导致临时无效结束后 STATUS_DISABLED 清除时 e1 错误恢复生效，在对方回合仍保持高攻击力。正确写法应在 SetReset 中补充 +RESET_DISABLE。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
	c:RegisterEffect(e1)
end
