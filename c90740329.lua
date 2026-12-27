--挑発
-- 效果：
-- 对方回合的主要阶段一，选择自己场上的1只怪兽才能发动。只要选择怪兽在场上存在，对方这个回合攻击的场合，必须以选择的怪兽为攻击对象。
function c90740329.initial_effect(c)
	-- 对方回合的主要阶段一，选择自己场上的1只怪兽才能发动。只要选择怪兽在场上存在，对方这个回合攻击的场合，必须以选择的怪兽为攻击对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetCondition(c90740329.condition)
	e1:SetTarget(c90740329.target)
	e1:SetOperation(c90740329.activate)
	-- 【真实缺陷 / YGO400】注册效果e1时其发动条件condition仅校验了对方回合与主要阶段一，未调用Duel.IsAbleToEnterBP()；当对手先攻第1回合或受EFFECT_CANNOT_BP影响无法进入战斗阶段时仍可非法发动，因卡文限定仅主要阶段一，应在condition中补充and Duel.IsAbleToEnterBP()（不可直接改为会放宽到战斗阶段的aux.bpcon）
	c:RegisterEffect(e1)
end
-- 定义效果e1的发动条件函数，判断当前是否处于允许发动的对方主要阶段一
function c90740329.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / YGO400】仅检查当前为对方回合且处于主要阶段1，漏查Duel.IsAbleToEnterBP()，导致对手先攻第1回合（turn_id==1）或无法进战阶回合（EFFECT_CANNOT_BP）仍可空发，应补充and Duel.IsAbleToEnterBP()
	return Duel.GetTurnPlayer()~=tp and Duel.GetCurrentPhase()==PHASE_MAIN1
end
-- 定义效果e1的对象选择与合法性检查函数，处理发动时的取对象与连锁复核
function c90740329.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) end
	-- 检查发动条件chk==0时，判断自己怪兽区域是否存在至少1只可作为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家tp发送选择提示信息：“请选择攻击的对象”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTACKTARGET)  --"请选择攻击的对象"
	-- 让发动玩家tp选择自己怪兽区域的1只怪兽作为本次连锁的对象
	Duel.SelectTarget(tp,nil,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 定义效果e1的效果处理函数，若对象怪兽仍与效果有关联则施加本回合强制攻击对象限制
function c90740329.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		local fid=tc:GetRealFieldID()
		-- 只要选择怪兽在场上存在，对方这个回合攻击的场合，必须以选择的怪兽为攻击对象。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_MUST_ATTACK_MONSTER)
		e2:SetTargetRange(0,LOCATION_MZONE)
		e2:SetValue(c90740329.atklimit)
		e2:SetLabel(fid)
		e2:SetReset(RESET_PHASE+PHASE_END)
		-- 将本回合生效的强制攻击对象限制效果e2注册给当前决斗的玩家tp
		Duel.RegisterEffect(e2,tp)
	end
end
-- 定义攻击对象限制校验函数，通过比对怪兽的RealFieldID确保仅绑定原本选定的那只怪兽
function c90740329.atklimit(e,c)
	return c:GetRealFieldID()==e:GetLabel()
end
