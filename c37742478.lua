--オネスト
-- 效果：
-- ①：自己主要阶段才能发动。场上的表侧表示的这张卡回到手卡。
-- ②：自己的光属性怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡送去墓地才能发动。那只怪兽的攻击力直到回合结束时上升进行战斗的对方怪兽的攻击力数值。
function c37742478.initial_effect(c)
	-- ①：自己主要阶段才能发动。场上的表侧表示的这张卡回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetDescription(aux.Stringid(37742478,0))  --"返回手牌"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c37742478.target1)
	e1:SetOperation(c37742478.operation1)
	c:RegisterEffect(e1)
	-- ②：自己的光属性怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡送去墓地才能发动。那只怪兽的攻击力直到回合结束时上升进行战斗的对方怪兽的攻击力数值。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetDescription(aux.Stringid(37742478,1))  --"攻击上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetRange(LOCATION_HAND)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCondition(c37742478.condition2)
	e2:SetCost(c37742478.cost2)
	e2:SetOperation(c37742478.operation2)
	c:RegisterEffect(e2)
end
-- ①效果目标函数：检查本卡自身能否回到手卡，并登记回手卡操作信息。
function c37742478.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记当前连锁的操作信息：将本卡自身（1张）返回手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：若本卡仍表侧表示且与效果关联，则将其返回手卡。
function c37742478.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 以效果原因（REASON_EFFECT）将本卡自身返回其持有者的手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
-- 【脚本缺陷/YGO399】②效果发动条件函数，判断当前处于伤害步骤开始时到伤害计算前、非直接攻击、被攻击怪兽为表侧表示且进行战斗的己方怪兽为光属性并关联战斗。缺陷：未校验进行战斗的对方怪兽攻击力是否大于0；按官方FAQ裁定（id=37742478），与攻击力为0的怪兽进行战斗时不能发动欧尼斯特②效果。实战中当前脚本允许在对方怪兽攻击力为0时空发白丢手牌（上升0点），正确写法应在己方攻击时校验d:GetAttack()>0、被攻击时校验a:GetAttack()>0。
function c37742478.condition2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段。
	local phase=Duel.GetCurrentPhase()
	-- 若当前不在伤害步骤（PHASE_DAMAGE）或已完成伤害计算，则返回false不可发动。
	if phase~=PHASE_DAMAGE or Duel.IsDamageCalculated() then return false end
	-- 获取本次战斗的攻击怪兽。
	local a=Duel.GetAttacker()
	-- 获取本次战斗的被攻击怪兽（直接攻击时为nil）。
	local d=Duel.GetAttackTarget()
	return d~=nil and d:IsFaceup() and ((a:IsControler(tp) and a:IsAttribute(ATTRIBUTE_LIGHT) and a:IsRelateToBattle())
		or (d:IsControler(tp) and d:IsAttribute(ATTRIBUTE_LIGHT) and d:IsRelateToBattle()))
end
-- ②效果代价函数：检查本卡能否作为代价送去墓地，发动时将其从手卡送去墓地。
function c37742478.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 以代价原因（REASON_COST）将手卡中的这张卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ②效果处理函数：确认双方战斗怪兽仍关联战斗后，使己方战斗怪兽的攻击力直到回合结束时上升对方战斗怪兽当前的攻击力数值。
function c37742478.operation2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗的攻击怪兽。
	local a=Duel.GetAttacker()
	-- 获取本次战斗的被攻击怪兽。
	local d=Duel.GetAttackTarget()
	if not a:IsRelateToBattle() or not d:IsRelateToBattle() then return end
	-- 那只怪兽的攻击力直到回合结束时上升进行战斗的对方怪兽的攻击力数值（新建单卡攻击力增益效果并附加至己方攻击怪兽a，数值为被攻击怪兽d的当前攻击力；else分支处理己方怪兽被攻击的情况）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetOwnerPlayer(tp)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	if a:IsControler(tp) then
		e1:SetValue(d:GetAttack())
		a:RegisterEffect(e1)
	else
		e1:SetValue(a:GetAttack())
		d:RegisterEffect(e1)
	end
end
