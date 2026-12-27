--不退の荒武者
-- 效果：
-- 战士族调整＋调整以外的战士族怪兽1只以上
-- 从持有比这张卡的攻击力高的攻击力的怪兽受到攻击的场合，这张卡不会被那次战斗破坏，进行战斗的对方怪兽在伤害计算后破坏。
function c93353691.initial_effect(c)
	-- 设置同调召唤手续：战士族调整1只＋调整以外的战士族怪兽1只以上。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_WARRIOR),aux.NonTuner(Card.IsRace,RACE_WARRIOR),1)
	c:EnableReviveLimit()
	-- 从持有比这张卡的攻击力高的攻击力的怪兽受到攻击的场合，这张卡不会被那次战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	-- [缺陷/YGO302] 单卡永续效果e1设置了SetRange(LOCATION_MZONE)，但漏写e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。在ocgcore（effect.cpp）中，EFFECT_TYPE_SINGLE仅在带有EFFECT_FLAG_SINGLE_RANGE标志时才会检查in_range、STATUS_EFFECT_ENABLED及POS_FACEUP，因此此处SetRange(LOCATION_MZONE)实际上不会生效；虽因EFFECT_INDESTRUCTABLE_BATTLE仅在战斗伤害计算时判定而表侧在场时通常仍可正常触发，但仍属无效范围声明/规范缺陷，应补上e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(c93353691.indes)
	c:RegisterEffect(e1)
	-- （从持有比这张卡的攻击力高的攻击力的怪兽受到攻击的场合，）进行战斗的对方怪兽在伤害计算后破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLED)
	e2:SetCondition(c93353691.descon)
	e2:SetTarget(c93353691.destg)
	e2:SetOperation(c93353691.desop)
	c:RegisterEffect(e2)
end
-- 战斗抗性效果的值回调：仅当这张卡是被攻击对象且攻击怪兽的攻击力高于自身时返回true（不被战破）。
function c93353691.indes(e,c)
	local ec=e:GetHandler()
	-- 判断自身ec是否为被攻击对象，且攻击怪兽c的当前攻击力是否严格大于ec的当前攻击力。
	return ec==Duel.GetAttackTarget() and c:GetAttack()>ec:GetAttack()
end
-- 伤害计算后破坏效果的发动条件：自身作为被攻击方（ev==1）、攻击怪兽仍与本次战斗关联且攻击力高于自身。
function c93353691.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自身是否为本次战斗的受攻击方（ev==1），且攻击怪兽仍与本次战斗关联。
	return ev==1 and Duel.GetAttacker():IsRelateToBattle()
		-- 判断攻击怪兽的当前攻击力是否严格大于这张卡自身的当前攻击力。
		and Duel.GetAttacker():GetAttack()>e:GetHandler():GetAttack()
end
-- 破坏效果的目标函数：必发效果始终返回true，并声明破坏攻击怪兽的操作信息。
function c93353691.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向系统声明本次效果处理将破坏攻击怪兽Duel.GetAttacker()的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,Duel.GetAttacker(),1,0,0)
end
-- 破坏效果的处理函数：若攻击怪兽仍与本次战斗关联，则以效果原因将其破坏。
function c93353691.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗的攻击怪兽a。
	local a=Duel.GetAttacker()
	if a:IsRelateToBattle() then
		-- 以效果原因破坏攻击怪兽a。
		Duel.Destroy(a,REASON_EFFECT)
	end
end
