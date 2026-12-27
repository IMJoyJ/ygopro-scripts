--ダイナレスラー・マーシャルアンキロ
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡以外的自己的「恐龙摔跤手」怪兽和对方怪兽进行战斗的伤害计算时，把手卡·场上的这张卡送去墓地才能发动。那只自己怪兽不会被那次战斗破坏，那只对方怪兽的攻击力在伤害步骤结束时变成一半。
-- ②：这张卡从场上送去墓地的回合的结束阶段才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
function c35770983.initial_effect(c)
	-- ①：这张卡以外的自己的「恐龙摔跤手」怪兽和对方怪兽进行战斗的伤害计算时，把手卡·场上的这张卡送去墓地才能发动。那只自己怪兽不会被那次战斗破坏，那只对方怪兽的攻击力在伤害步骤结束时变成一半。（注：真实脚本缺陷——atkop2内用GetBaseAttack()而非GetAttack()且owner误设为对方怪兽，详见第75行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(35770983,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCondition(c35770983.atkcon)
	e1:SetCost(c35770983.atkcost)
	e1:SetOperation(c35770983.atkop)
	c:RegisterEffect(e1)
	-- 为②效果登记辅助监视效果：这张卡从场上送去墓地时，在墓地注册持续至回合结束的标记
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c35770983.regcon)
	e2:SetOperation(c35770983.regop)
	c:RegisterEffect(e2)
	-- ②：这张卡从场上送去墓地的回合的结束阶段才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。（注：本卡名②效果1回合只能使用1次，由SetCountLimit(1,35770983)限制）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(35770983,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,35770983)
	e3:SetCondition(c35770983.spcon)
	e3:SetTarget(c35770983.sptg)
	e3:SetOperation(c35770983.spop)
	c:RegisterEffect(e3)
end
-- 定义e1的发动条件函数atkcon：检查当前战斗双方为自己场上这张卡以外的表侧「恐龙摔跤手」怪兽与对方表侧怪兽
function c35770983.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗的攻击怪兽a
	local a=Duel.GetAttacker()
	-- 获取此次战斗的攻击对象怪兽d
	local d=Duel.GetAttackTarget()
	if not a or not d then return false end
	if a:IsControler(1-tp) then a,d=d,a end
	return a~=e:GetHandler() and a:IsFaceup() and a:IsSetCard(0x11a) and a:IsRelateToBattle() and d:IsFaceup() and d:IsRelateToBattle()
end
-- 定义e1的发动代价函数atkcost：检查这张卡能否作为代价送去墓地并支付代价
function c35770983.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 作为发动代价将这张卡送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 定义e1的效果处理函数atkop：若战斗双方怪兽仍有效，赋予自己怪兽本次战斗不被破坏的效果，并在对方怪兽上附加伤害步骤结束时减半攻击力的持续效果
function c35770983.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前战斗的攻击怪兽a
	local a=Duel.GetAttacker()
	-- 获取当前战斗的攻击对象怪兽d
	local d=Duel.GetAttackTarget()
	if not a or not d then return end
	if a:IsControler(1-tp) then a,d=d,a end
	if a:IsFaceup() and a:IsRelateToBattle() and d:IsFaceup() and d:IsRelateToBattle() then
		-- 那只自己怪兽不会被那次战斗破坏
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		a:RegisterEffect(e1)
		-- 那只对方怪兽的攻击力在伤害步骤结束时变成一半。（注：e2注册在对方怪兽d上，后续atkop2内存在GetBaseAttack与owner错位缺陷）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_DAMAGE_STEP_END)
		e2:SetOperation(c35770983.atkop2)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		d:RegisterEffect(e2)
	end
end
-- 定义伤害步骤结束时的攻击力减半处理函数atkop2（注：此处handler为对方怪兽d，真实脚本缺陷是第71行owner误用c而非e:GetOwner()，且第74行误用GetBaseAttack()而非GetAttack()）
function c35770983.atkop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToBattle() then
		-- 那只对方怪兽的攻击力在伤害步骤结束时变成一半。（注：真实脚本缺陷——官方FAQ 22581明确裁定2张武术甲龙连锁时ATK 3000怪兽最终变为750，脚本误用GetBaseAttack()/2导致多重减半或受攻防变化时结算错误）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(math.ceil(c:GetBaseAttack()/2))
		-- [误报/YGO401] 此处e1并非「怪兽自身效果改变自己攻守」：atkop2挂在对方怪兽d上，c是对方怪兽而非武术甲龙，这是武术甲龙赋予对方怪兽的减攻效果，不适用FAQ 18191。因第71行Effect.CreateEffect(c)误将owner设成对方怪兽d（owner==handler），按ocgcore/effect.cpp:629-636若盲目加+RESET_DISABLE，对方怪兽被无限泡影无效时反而会错误解除减攻；正确做法是将owner改为e:GetOwner()且不加RESET_DISABLE（另注：第74行GetBaseAttack()也是真缺陷，应改为GetAttack()）
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- 定义e2的触发条件函数regcon：判定这张卡送去墓地前的位置是否在场上
function c35770983.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 定义e2的处理函数regop：为进入墓地的这张卡注册持续到回合结束的标记35770983
function c35770983.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:RegisterFlagEffect(35770983,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 定义e3的发动条件函数spcon：判定这张卡本回合是否曾从场上送去墓地（带有标记35770983）
function c35770983.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(35770983)>0
end
-- 定义e3的发动处理函数sptg：检查自己怪兽区有空位且这张卡可特殊召唤，并登记特殊召唤操作信息
function c35770983.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：特殊召唤墓地的这张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义e3的效果处理函数spop：若成功特殊召唤这张卡，则赋予其离场时除外的重定向效果
function c35770983.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡仍与效果有联系且成功将其表侧特殊召唤到自己场上
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
