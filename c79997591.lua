--ドゥーブルパッセ
-- 效果：
-- ①：对方怪兽向自己场上的表侧攻击表示怪兽攻击宣言时才能发动。给与对方为攻击对象怪兽的攻击力数值的伤害，那只对方怪兽的攻击变成向自己的直接攻击。那只自己怪兽在下次的自己回合可以直接攻击。
function c79997591.initial_effect(c)
	-- ①：对方怪兽向自己场上的表侧攻击表示怪兽攻击宣言时才能发动。给与对方为攻击对象怪兽的攻击力数值的伤害，那只对方怪兽的攻击变成向自己的直接攻击。那只自己怪兽在下次的自己回合可以直接攻击。（注：e1缺少SetCategory(CATEGORY_DAMAGE)且cbtg缺少SetOperationInfo，详见第25行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(79997591,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c79997591.cbcon)
	e1:SetTarget(c79997591.cbtg)
	e1:SetOperation(c79997591.cbop)
	c:RegisterEffect(e1)
end
-- ①效果的发动条件：取得本次攻击的对象怪兽，确认其位于自己怪兽区且为表侧攻击表示。
function c79997591.cbcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前攻击宣言中的被攻击怪兽。
	local bt=Duel.GetAttackTarget()
	return bt and bt:IsLocation(LOCATION_MZONE) and bt:IsPosition(POS_FACEUP_ATTACK) and bt:IsControler(tp)
end
-- ①效果的Target函数：确认发起攻击的对方怪兽没有受到“不能直接攻击”效果的影响。（注：未设置CATEGORY_DAMAGE对应的Duel.SetOperationInfo）
function c79997591.cbtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认攻击怪兽不受EFFECT_CANNOT_DIRECT_ATTACK限制，从而能够将攻击改为直接攻击。
	if chk==0 then return not Duel.GetAttacker():IsHasEffect(EFFECT_CANNOT_DIRECT_ATTACK) end
end
-- ①效果的Operation处理：确认被攻击怪兽仍在本次战斗中且由自己控制；若攻击怪兽仍可攻击且未被中止攻击，则先给与对方等于被攻击怪兽攻击力数值的效果伤害，若伤害>0则将攻击转为直接攻击；随后为被攻击怪兽赋予下次自己回合可直接攻击的效果。（注：e1漏写SetCategory(CATEGORY_DAMAGE)）
function c79997591.cbop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前发起攻击的对方怪兽。
	local at=Duel.GetAttacker()
	-- 获取当前成为攻击对象的自己怪兽。
	local bt=Duel.GetAttackTarget()
	if not (bt:IsRelateToBattle() and bt:IsControler(tp)) then return end
	-- 【缺陷/YGO402】效果e1在此处确定会调用Duel.Damage给与对方等于攻击对象怪兽攻击力数值的效果伤害，但initial_effect中未设置e1:SetCategory(CATEGORY_DAMAGE)，且cbtg中也缺少Duel.SetOperationInfo(0,CATEGORY_DAMAGE,...)。这会导致依赖CATEGORY_DAMAGE判定或应对伤害效果的卡牌无法正确识别本卡。应在e1注册时补充SetCategory(CATEGORY_DAMAGE)并在cbtg补充SetOperationInfo。本行逻辑为：若攻击怪兽仍可攻击且攻击未中止，则先造成伤害并在实际造成伤害大于0时进入转移攻击分支。
	if at:IsAttackable() and not at:IsStatus(STATUS_ATTACK_CANCELED) and Duel.Damage(1-tp,bt:GetAttack(),REASON_EFFECT)>0 then
		-- 将对方怪兽的本次攻击对象变更为nil，即改为向自己的直接攻击。
		Duel.ChangeAttackTarget(nil)
	end
	-- 那只自己怪兽在下次的自己回合可以直接攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DIRECT_ATTACK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN)
	bt:RegisterEffect(e1)
end
