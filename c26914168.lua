--ダーク・オネスト
-- 效果：
-- ①：1回合1次，自己主要阶段才能发动。场上的表侧表示的这张卡回到持有者手卡。
-- ②：自己的暗属性怪兽和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡送去墓地才能发动。那只对方怪兽的攻击力直到回合结束时下降那自身攻击力数值。
function c26914168.initial_effect(c)
	-- ①：1回合1次，自己主要阶段才能发动。场上的表侧表示的这张卡回到持有者手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(26914168,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c26914168.target1)
	e1:SetOperation(c26914168.operation1)
	c:RegisterEffect(e1)
	-- ②：自己的暗属性怪兽和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡送去墓地才能发动。那只对方怪兽的攻击力直到回合结束时下降那自身攻击力数值。（注：condition2未校验对方怪兽攻击力>0，存在YGO399/欧尼斯特系裁定缺陷）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(26914168,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetRange(LOCATION_HAND)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetCondition(c26914168.condition2)
	e2:SetCost(c26914168.cost2)
	e2:SetTarget(c26914168.target2)
	e2:SetOperation(c26914168.operation2)
	c:RegisterEffect(e2)
end
-- 效果①的target回调：校验这张卡是否能够返回手卡，并声明回手操作信息
function c26914168.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 声明当前连锁将把这张卡自身返回持有者手卡（1张）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 效果①的operation回调：确认这张卡仍表侧表示且与本效果关联时，将其返回持有者手卡
function c26914168.operation1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 以效果原因将这张卡返回持有者手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
-- 【脚本缺陷/YGO399】效果②的发动条件函数condition2：检查处于伤害步骤开始时至伤害计算前、自己表侧暗属性怪兽与对方表侧怪兽正在战斗并将对方怪兽存入LabelObject。但此处未校验对方怪兽攻击力>0（如d:GetAttack()>0或d:IsAttackAbove(1)）；参考Konami官方「欧尼斯特」(37742478)裁定「攻撃力０のモンスターと戦闘を行う際には発動できません」，本效果仅令对方怪兽攻击力下降自身攻击力数值，对方攻击力为0时不应允许发动（注：静态诊断原文表述为「纯攻击力数值增益」，实际本卡为纯攻击力数值下降，但缺陷本质相同）
function c26914168.condition2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的回合阶段
	local phase=Duel.GetCurrentPhase()
	-- 若当前不在伤害步骤（PHASE_DAMAGE）或已经完成伤害计算，则不能发动（对应「从伤害步骤开始时到伤害计算前」）
	if phase~=PHASE_DAMAGE or Duel.IsDamageCalculated() then return false end
	-- 获取本次战斗进行攻击的怪兽
	local a=Duel.GetAttacker()
	-- 获取本次战斗被攻击的怪兽（若为直接攻击则为nil）
	local d=Duel.GetAttackTarget()
	if not d then return false end
	if not a:IsControler(tp) then a,d=d,a end
	e:SetLabelObject(d)
	return a:IsControler(tp) and a:IsFaceup() and a:IsAttribute(ATTRIBUTE_DARK) and d:IsControler(1-tp) and d:IsFaceup() and d:IsRelateToBattle()
end
-- 效果②的cost回调：检查并将手卡的这张卡作为发动代价送去墓地
function c26914168.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 以代价原因将手卡的这张卡送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 效果②的target回调：从LabelObject读取正在战斗的对方怪兽，并将其设置为广义对象（不取对象效果的关联追踪）
function c26914168.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	local d=e:GetLabelObject()
	if chk==0 then return d end
	-- 将对方怪兽d与当前连锁建立联系（不取对象，用于处理时判断其是否仍在战斗/场上）
	Duel.SetTargetCard(d)
end
-- 效果②的operation回调：确认对方怪兽仍与本次战斗关联、表侧表示且由对方控制后，使其攻击力直到回合结束时下降其自身当前攻击力数值
function c26914168.operation2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时关联的对方怪兽d
	local d=Duel.GetFirstTarget()
	if not (d:IsRelateToBattle() and d:IsFaceup() and d:IsControler(1-tp)) then return end
	-- 那只对方怪兽的攻击力直到回合结束时下降那自身攻击力数值。（创建不可无效的单体EFFECT_UPDATE_ATTACK，增减值为处理时的-d:GetAttack()，回合结束或离场时重置）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e1:SetValue(-d:GetAttack())
	d:RegisterEffect(e1)
end
