--ビッグ・シールド・ガードナー
-- 效果：
-- ①：只以里侧表示的这只怪兽1只为对象的魔法卡发动时发动。这张卡变成表侧守备表示，那个发动无效。
-- ②：这张卡被攻击的场合，伤害步骤结束时变成攻击表示。
function c65240384.initial_effect(c)
	-- ②：这张卡被攻击的场合，伤害步骤结束时变成攻击表示。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_DAMAGE_STEP_END)
	e1:SetOperation(c65240384.posop)
	c:RegisterEffect(e1)
	-- ①：只以里侧表示的这只怪兽1只为对象的魔法卡发动时发动。这张卡变成表侧守备表示，那个发动无效。【脚本缺陷/YGO402】e2是必发诱发即时效果(EFFECT_TYPE_QUICK_F)，在negop中调用了Duel.NegateActivation(ev)，但完全未调用e2:SetCategory(CATEGORY_NEGATE)，导致依赖CATEGORY_NEGATE检测发动无效类效果的判定无法识别该效果；应补充SetCategory(CATEGORY_NEGATE)（并通常在target中设置SetOperationInfo）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_F)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL+EFFECT_FLAG_SET_AVAILABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c65240384.negcon)
	e2:SetOperation(c65240384.negop)
	c:RegisterEffect(e2)
end
-- 执行②效果的不入连锁处理：在伤害步骤结束时，若这张卡是本次攻击对象、处于守备表示且仍与本次战斗关联，则将其变为表侧攻击表示
function c65240384.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断这张卡是否是本次攻击的目标、当前是否为守备表示，并且仍与本次战斗关联
	if c==Duel.GetAttackTarget() and c:IsDefensePos() and c:IsRelateToBattle() then
		-- 将这张卡的表示形式变更为表侧攻击表示
		Duel.ChangePosition(c,POS_FACEUP_ATTACK)
	end
end
-- 检查①效果的发动条件：当连锁发动的是取对象魔法卡的发动(EFFECT_TYPE_ACTIVATE)，且唯一的对象是处于里侧表示的这张卡时返回true
function c65240384.negcon(e,tp,eg,ep,ev,re,r,rp)
	if re:IsActiveType(TYPE_SPELL) and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
		-- 获取当前发动的连锁ev所指定的对象卡片组tg
		local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		return tg:GetCount()==1 and tg:GetFirst()==e:GetHandler() and e:GetHandler():IsFacedown()
	else
		return false
	end
end
-- 执行①效果处理：若这张卡仍与本效果关联，将其变为表侧守备表示；成功变更后，使连锁ev的魔法卡发动无效
function c65240384.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与本效果关联，尝试将其变更为表侧守备表示并判断是否变更成功
	if c:IsRelateToEffect(e) and Duel.ChangePosition(c,POS_FACEUP_DEFENSE)>0 then
		-- 使连锁ev（那张只以里侧表示的这张卡为对象的魔法卡）的发动无效【脚本缺陷/YGO402】e2未设置SetCategory(CATEGORY_NEGATE)，会导致检查CATEGORY_NEGATE分类的效果无法正确识别此发动无效效果，应在e2注册时补上e2:SetCategory(CATEGORY_NEGATE)并配合target中的SetOperationInfo。
		Duel.NegateActivation(ev)
	end
end
