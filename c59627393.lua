--No.105 BK 流星のセスタス
-- 效果：
-- 4星怪兽×3
-- ①：自己的「燃烧拳击手」怪兽和对方怪兽进行战斗的自己·对方的战斗步骤，把这张卡1个超量素材取除才能发动（同一连锁上最多1次）。直到回合结束时那只对方怪兽的效果只在表侧表示的期间无效化，那只自己怪兽不会被那次战斗破坏，那次战斗发生的对自己的战斗伤害由对方代受。
function c59627393.initial_effect(c)
	-- 4星怪兽×3（添加超量召唤手续）
	aux.AddXyzProcedure(c,nil,4,3)
	c:EnableReviveLimit()
	-- ①：自己的「燃烧拳击手」怪兽和对方怪兽进行战斗的自己·对方的战斗步骤，把这张卡1个超量素材取除才能发动（同一连锁上最多1次）。直到回合结束时那只对方怪兽的效果只在表侧表示的期间无效化，那只自己怪兽不会被那次战斗破坏，那次战斗发生的对自己的战斗伤害由对方代受。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(59627393,0))  --"效果无效"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_BATTLE_PHASE)
	e1:SetCondition(c59627393.condition)
	e1:SetCost(c59627393.cost)
	e1:SetTarget(c59627393.target)
	e1:SetOperation(c59627393.operation)
	c:RegisterEffect(e1)
end
-- 在全局aux.xyz_number表中登记该卡的No.编号为105
aux.xyz_number[59627393]=105
-- ①效果的发动条件函数：在战斗步骤（攻击宣言至伤害步骤前），存在战斗双方，且其中一方为自己场上表侧表示（攻击时）或自己场上的「燃烧拳击手」（0x1084）怪兽
function c59627393.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取本次战斗的被攻击怪兽
	local at=Duel.GetAttackTarget()
	-- 判定当前处于战斗阶段（含战斗步骤）且存在攻击对象，检查攻击方是否为自己场上的「燃烧拳击手」怪兽
	return (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE) and at and ((a:IsControler(tp) and a:IsOnField() and a:IsSetCard(0x1084))
		or (at:IsControler(tp) and at:IsOnField() and at:IsFaceup() and at:IsSetCard(0x1084)))
end
-- ①效果的Cost函数：检查同一连锁上尚未发动过（通过玩家标识实现）且这张卡至少有1个超量素材，然后取除1个素材并登记标识
function c59627393.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查当前尚未在同一连锁（伤害步骤结束前重置）内发动过同名限制标识，且自身可以取除1个超量素材
	if chk==0 then return Duel.GetFlagEffect(tp,59627393)==0 and e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
	-- 为自己登记本卡号的全局标识（重置时点为伤害步骤结束），用于实现同一连锁上最多发动1次等限制
	Duel.RegisterFlagEffect(tp,59627393,RESET_PHASE+PHASE_DAMAGE,0,1)
end
-- ①效果的Target函数：不取对象，将进行战斗的两只怪兽都设置为本次连锁的广义关联对象
function c59627393.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将攻击怪兽设为本连锁的广义对象以便结算时校验联系
	Duel.SetTargetCard(Duel.GetAttacker())
	-- 将攻击目标怪兽设为本连锁的广义对象以便结算时校验联系
	Duel.SetTargetCard(Duel.GetAttackTarget())
end
-- ①效果的Operation函数：确认两只战斗怪兽均与本效果有联系且己方怪兽表侧表示后，给己方怪兽施加本战斗不被战破与反射战伤效果，若对方怪兽为效果怪兽则直到回合结束无效其效果
function c59627393.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取当前战斗的被攻击怪兽
	local at=Duel.GetAttackTarget()
	if at:IsControler(tp) then a,at=at,a end
	if a:IsFacedown() or not a:IsRelateToEffect(e) or not at:IsRelateToEffect(e) then return end
	-- 那只自己怪兽不会被那次战斗破坏（直到伤害步骤结束重置）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_DAMAGE)
	a:RegisterEffect(e1,true)
	-- 那次战斗发生的对自己的战斗伤害由对方代受（直到伤害步骤结束重置）
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_REFLECT_BATTLE_DAMAGE)
	e2:SetValue(1)
	e2:SetReset(RESET_PHASE+PHASE_DAMAGE)
	a:RegisterEffect(e2,true)
	if at:IsType(TYPE_EFFECT) then
		-- 直到回合结束时那只对方怪兽的效果无效化（EFFECT_DISABLE，离场或里侧表示时按RESETS_STANDARD重置）
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		at:RegisterEffect(e3)
		-- 直到回合结束时那只对方怪兽的效果只在表侧表示的期间无效化（EFFECT_DISABLE_EFFECT）；【真实脚本缺陷/YGO307】缺少e4:SetValue(RESET_TURN_SET)
		local e4=Effect.CreateEffect(e:GetHandler())
		e4:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷/YGO307】e4（EFFECT_DISABLE_EFFECT）缺少SetValue(RESET_TURN_SET)。据ygopro引擎ocgcore/processor.cpp第2060-2069及4109-4117行，怪兽发动效果时派生的EFFECT_DISABLE_CHAIN子效果其reset_flag取自deffect->get_value()；缺省为0时不含RESET_TURN_SET，若对方怪兽发动效果后被变为里侧表示，该效果仍会被错误无效，违背卡文「只在表侧表示的期间无效化」。应补充e4:SetValue(RESET_TURN_SET)
		e4:SetCode(EFFECT_DISABLE_EFFECT)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		at:RegisterEffect(e4)
	end
end
