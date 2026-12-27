--REINFORCE！
-- 效果：
-- 这个卡名在规则上也当作「救援ACE队」卡使用。这个卡名的②的效果1回合只能使用1次。
-- ①：以自己场上1只「救援ACE队」怪兽为对象才能发动。那只自己怪兽在这个回合攻击力·守备力上升1500，不受对方怪兽的效果影响，只有1次不会被战斗破坏。
-- ②：把墓地的这张卡除外，以自己墓地1张「救援ACE队」魔法卡为对象才能发动。那张卡在自己场上盖放。
function c71948047.initial_effect(c)
	-- ①：以自己场上1只「救援ACE队」怪兽为对象才能发动。那只自己怪兽在这个回合攻击力·守备力上升1500，不受对方怪兽的效果影响，只有1次不会被战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 伤害步骤条件限制：确保只能在伤害计算前（非伤害计算后）发动该攻守变更速攻魔法。
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c71948047.target)
	e1:SetOperation(c71948047.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把墓地的这张卡除外，以自己墓地1张「救援ACE队」魔法卡为对象才能发动。那张卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,71948047)
	-- 支付②的发动代价：把墓地的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c71948047.settg)
	e2:SetOperation(c71948047.setop)
	c:RegisterEffect(e2)
end
-- ①的对象过滤函数：检查怪兽是否为表侧表示且属于「救援ACE队」字段。
function c71948047.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x18b)
end
-- ①的目标函数：检查并选择自己场上1只表侧表示的「救援ACE队」怪兽作为对象。
function c71948047.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c71948047.filter(chkc) end
	-- 发动条件检查：确认自己怪兽区域存在至少1只表侧表示的「救援ACE队」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c71948047.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向操作玩家发送选择表侧表示的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让操作玩家选择自己场上1只表侧表示的「救援ACE队」怪兽作为对象。
	Duel.SelectTarget(tp,c71948047.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ①的效果处理函数：赋予对象怪兽本回合攻守上升1500、不受对方怪兽效果影响及1次不会被战斗破坏的效果。
function c71948047.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次发动时选择的「救援ACE队」怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsControler(tp) then
		-- 那只自己怪兽在这个回合攻击力上升1500。（注：后续第50行因误写 e1:SetCode 导致此已注册的 e1 被改为守备力上升，见第13条）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1500)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		-- 【确认真实脚本缺陷 / YGO324】典型的复制粘贴漏改变量名错误：第49行已克隆出 e2，此处却对已完成注册的 e1 调用 SetCode(EFFECT_UPDATE_DEFENSE)。影响：因 Effect 为引用对象，已注册的 e1 被就地改为守备力上升1500，而随后注册的 e2 保留为攻击力上升1500；虽偶然凑齐攻守各+1500，但颠倒了预期效果语义与注册顺序，属于真实变量名笔误隐患。正确思路：应改为 e2:SetCode(EFFECT_UPDATE_DEFENSE)。
		e1:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
		-- 不受对方怪兽的效果影响。（通过 EFFECT_IMMUNE_EFFECT 配合 efilter 过滤对方怪兽发动/适用的效果）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_IMMUNE_EFFECT)
		e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e3:SetRange(LOCATION_MZONE)
		e3:SetValue(c71948047.efilter)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e3:SetOwnerPlayer(tp)
		tc:RegisterEffect(e3)
		-- 只有1次不会被战斗破坏。（通过 EFFECT_INDESTRUCTABLE_COUNT 设置次数1并配合 valcon 限定战斗破坏）
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE+EFFECT_FLAG_CANNOT_DISABLE)
		e4:SetRange(LOCATION_MZONE)
		e4:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e4:SetCountLimit(1)
		e4:SetValue(c71948047.valcon)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e4)
	end
end
-- 免疫效果过滤函数：判定对方（与当前控制者不同）的怪兽效果。
function c71948047.efilter(e,te)
	return te:IsActiveType(TYPE_MONSTER) and te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end
-- 代破次数判定函数：仅对包含战斗破坏原因（REASON_BATTLE）的破坏生效。
function c71948047.valcon(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- ②的对象过滤函数：检查卡片是否为「救援ACE队」魔法卡且可以盖放。
function c71948047.setfilter(c)
	return c:IsSetCard(0x18b) and c:IsType(TYPE_SPELL) and c:IsSSetable()
end
-- ②的目标函数：检查并选择自己墓地1张可盖放的「救援ACE队」魔法卡作为对象，并登记离开墓地的操作信息。
function c71948047.settg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c71948047.setfilter(chkc) end
	-- 发动条件检查：确认自己墓地存在至少1张可盖放的「救援ACE队」魔法卡。
	if chk==0 then return Duel.IsExistingTarget(c71948047.setfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向操作玩家发送选择要盖放的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让操作玩家选择自己墓地1张可盖放的「救援ACE队」魔法卡作为对象。
	local g=Duel.SelectTarget(tp,c71948047.setfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记操作信息：预计操作墓地中选定的1张卡（用于王谷等检测）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ②的效果处理函数：若对象卡仍与效果保持联系，则将其盖放到自己场上。
function c71948047.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次发动时选择的墓地魔法卡对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 执行盖放操作，将对象「救援ACE队」魔法卡盖放到自己场上。
		Duel.SSet(tp,tc)
	end
end
