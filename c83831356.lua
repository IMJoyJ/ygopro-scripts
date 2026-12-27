--カラクリ大暴走
-- 效果：
-- 选择场上表侧表示存在的1只名字带有「机巧」的怪兽发动。直到结束阶段时，选择的怪兽的攻击力上升1000，效果无效化。
function c83831356.initial_effect(c)
	-- 选择场上表侧表示存在的1只名字带有「机巧」的怪兽发动。直到结束阶段时，选择的怪兽的攻击力上升1000，效果无效化。（注意脚本缺陷：e3 缺少 SetValue(RESET_TURN_SET)，详见第 43 行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_DAMAGE_STEP+TIMINGS_CHECK_MONSTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	-- 伤害步骤条件限制：使用 aux.dscon 确保在伤害步骤只能在伤害计算前发动。
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c83831356.target)
	e1:SetOperation(c83831356.activate)
	c:RegisterEffect(e1)
end
-- 对象过滤条件：筛选表侧表示且卡名含有「机巧」（0x11）的怪兽。
function c83831356.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x11)
end
-- 目标检查与取对象：确认场上存在合法的「机巧」怪兽，选择1只作为对象并登记无效化操作信息。
function c83831356.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c83831356.filter(chkc) end
	-- 检查双方怪兽区是否存在至少1只表侧表示的「机巧」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c83831356.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示自己玩家选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方怪兽区选择1只表侧表示的「机巧」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c83831356.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置本次连锁的操作信息：预计使对象怪兽的效果无效（用于相关连锁响应判定）。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 卡片发动处理：若对象怪兽仍表侧表示且与本效果关联，则直到结束阶段使其攻击力上升1000并无效其效果。（注意：e3 缺少 SetValue(RESET_TURN_SET)）
function c83831356.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的目标怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 直到结束阶段时，选择的怪兽的攻击力上升1000。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1000)
		tc:RegisterEffect(e1)
		-- 直到结束阶段时，选择的怪兽的场上效果无效化（EFFECT_DISABLE，离场或翻里时重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 直到结束阶段时，选择的怪兽的效果无效化（EFFECT_DISABLE_EFFECT，注意缺少 SetValue(RESET_TURN_SET)，详见第 43 行注释）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		-- 设置效果无效代码 EFFECT_DISABLE_EFFECT。【脚本缺陷 YGO307】缺少 e3:SetValue(RESET_TURN_SET)。根据 ocgcore 的 processor.cpp，EFFECT_DISABLE_EFFECT 在怪兽发动效果并生成派生 EFFECT_DISABLE_CHAIN 时，读取的是 deffect->get_value() 作为 reset_flag（而非 e3 自身的 SetReset）；缺少 SetValue(RESET_TURN_SET) 会导致该怪兽之后变为里侧表示时，其已生成的无效化状态可能无法正确随翻里重置。正确写法：补加 e3:SetValue(RESET_TURN_SET)。
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
	end
end
