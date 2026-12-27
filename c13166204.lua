--ガガガラッシュ
-- 效果：
-- 自己场上的名字带有「我我我」的怪兽成为对方怪兽的效果的对象时才能发动。那只对方怪兽的效果无效并破坏。那之后，给与对方基本分破坏的怪兽的攻击力和守备力之内较高方数值的伤害。
function c13166204.initial_effect(c)
	-- 自己场上的名字带有「我我我」的怪兽成为对方怪兽的效果的对象时才能发动。那只对方怪兽的效果无效并破坏。那之后，给与对方基本分破坏的怪兽的攻击力和守备力之内较高方数值的伤害。（缺陷：e1:SetCategory误写为CATEGORY_NEGATE而漏标CATEGORY_DISABLE，详见第22行）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_BECOME_TARGET)
	e1:SetCondition(c13166204.condition)
	e1:SetTarget(c13166204.target)
	e1:SetOperation(c13166204.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选自己怪兽区（LOCATION_MZONE）内表侧表示且卡名带有「我我我」（0x54）的怪兽。
function c13166204.filter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsSetCard(0x54)
end
-- 发动条件函数：检查对方怪兽效果是否以自己场上的「我我我」怪兽为对象且该连锁效果可以被无效。
function c13166204.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 同时满足：发动者为对方（rp==1-tp）、效果类型为怪兽、取对象卡片组eg中存在满足filter条件的己方「我我我」怪兽、且连锁ev的效果可被无效。
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER) and eg:IsExists(c13166204.filter,1,nil,tp) and Duel.IsChainDisablable(ev)
end
-- target函数：登记效果无效、破坏及伤害的操作信息。
function c13166204.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 【脚本缺陷/YGO316】此处SetOperationInfo声明了CATEGORY_DISABLE，但第6行e1:SetCategory写的是CATEGORY_NEGATE而漏标了CATEGORY_DISABLE；本卡实际调用Duel.NegateEffect(ev)使效果无效（非发动无效），会导致依赖CATEGORY_DISABLE/CATEGORY_NEGATE判定的检测与AI判断失真，应将e1:SetCategory中的CATEGORY_NEGATE改为CATEGORY_DISABLE（另注：第3参数eg是成为对象的己方怪兽而非发动效果的对方怪兽re:GetHandler()）。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若对方怪兽仍与效果re关联且可被破坏，登记将其破坏（CATEGORY_DESTROY）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,re:GetHandler(),1,0,0)
		-- 在满足上述破坏前提时，登记给对方（1-tp）造成伤害（CATEGORY_DAMAGE）的操作信息（具体数值于处理时计算，故传0）。
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
	end
end
-- 效果处理函数：无效对方怪兽效果并破坏之，成功后以破坏怪兽攻守较高值给对方造成效果伤害。
function c13166204.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 依次使连锁ev的效果无效，并确认其发动源怪兽仍与效果re关联，然后以效果破坏（REASON_EFFECT）将其破坏且确认实际破坏成功。
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(re:GetHandler(),REASON_EFFECT)~=0 then
		local a=re:GetHandler():GetAttack()
		local b=re:GetHandler():GetDefense()
		if b>a then a=b end
		if a>0 then
			-- 中断当前效果处理，使后续伤害视为与破坏不同时处理（可造成错时点）。
			Duel.BreakEffect()
			-- 给对方玩家（1-tp）造成数值为破坏怪兽攻守较高值a的效果伤害（REASON_EFFECT）。
			Duel.Damage(1-tp,a,REASON_EFFECT)
		end
	end
end
