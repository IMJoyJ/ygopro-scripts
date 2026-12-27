--鈍重
-- 效果：
-- ①：以场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时下降那只怪兽的守备力数值。
function c69319869.initial_effect(c)
	-- ①：以场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时下降那只怪兽的守备力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 限制发动时机：仅在非伤害步骤或伤害计算前可发动（伤害步骤内可配合EFFECT_FLAG_DAMAGE_STEP使用）
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c69319869.target)
	e1:SetOperation(c69319869.activate)
	c:RegisterEffect(e1)
end
-- 定义发动的目标函数：校验并选择场上1只守备力大于0的表侧表示怪兽（aux.nzdef）作为对象
function c69319869.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：检查chkc是否为场上守备力大于0的表侧表示怪兽
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and aux.nzdef(chkc) end
	-- 发动条件检查：双方怪兽区须存在至少1只守备力大于0的表侧表示怪兽可供取对象
	if chk==0 then return Duel.IsExistingTarget(aux.nzdef,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择表侧表示卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方怪兽区选择1只守备力大于0的表侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,aux.nzdef,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 定义效果处理函数：获取对象怪兽并在其表侧表示时使其攻击力直到回合结束时下降其当前守备力数值（注：缺少tc:IsRelateToEffect(e)关联检查，存在YGO351缺陷）
function c69319869.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() then
		-- 那只怪兽的攻击力直到回合结束时下降那只怪兽的守备力数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(tc:GetDefense()*-1)
		-- 真实脚本缺陷YGO351：取对象效果结算前仅判断 if tc and tc:IsFaceup()，缺少 tc:IsRelateToEffect(e) 关联性检查；若对象怪兽在连锁处理期间离场、里侧覆盖后翻开或送墓后苏生导致失去效果关联，仍会错误地对不再关联的 tc 施加下降攻击力的效果，正确写法应为 if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		tc:RegisterEffect(e1)
	end
end
