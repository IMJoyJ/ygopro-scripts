--ディアバウンド・カーネル
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡的攻击宣言时发动。这张卡的攻击力上升600。
-- ②：以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时下降这张卡的攻击力数值。那之后，这张卡直到下个回合的准备阶段除外。这个效果在对方回合也能发动。
function c51644030.initial_effect(c)
	-- ①：这张卡的攻击宣言时发动。这张卡的攻击力上升600。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51644030,0))  --"这张卡的攻击力上升600"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetOperation(c51644030.atkop1)
	c:RegisterEffect(e1)
	-- ②：以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时下降这张卡的攻击力数值。那之后，这张卡直到下个回合的准备阶段除外。这个效果在对方回合也能发动。【缺陷/YGO334】内部注册的全局效果e2的SetReset误含无效的RESET_EVENT+RESETS_STANDARD。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(51644030,1))  --"对方怪兽攻击力下降"
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,51644030)
	-- 设置发动条件为aux.dscon：限制在伤害步骤中只能在伤害计算前发动。
	e2:SetCondition(aux.dscon)
	e2:SetTarget(c51644030.atktg)
	e2:SetOperation(c51644030.atkop2)
	c:RegisterEffect(e2)
end
-- ①效果处理函数atkop1：若这张卡表侧表示且与效果有联系，则赋予自身永久（离场或效果无效时重置）攻击力上升600的单一效果。
function c51644030.atkop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力上升600。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(600)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- ②效果目标函数atktg：校验对象转移chkc，检查自身是否可被除外、攻击力大于0且对方场上存在可作为对象的表侧表示怪兽。
function c51644030.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	if chk==0 then return e:GetHandler():IsAbleToRemove() and e:GetHandler():GetAttack()>0
		-- 发动可行性检查：判断对方怪兽区是否存在至少1只表侧表示且可成为对象的怪兽。
		and Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 向控制者发送选择提示信息「请选择表侧表示的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从对方怪兽区选择1只表侧表示怪兽作为对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的CATEGORY_REMOVE操作信息，目标为自身，数量1。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
end
-- ②效果处理函数atkop2：若双方怪兽均表侧且对象与效果有联系，则让对方怪兽直到回合结束时攻击力下降自身当前攻击力；若自身仍与效果有联系且对方怪兽未受天邪鬼等倒置影响，则中断处理并将自身暂时除外，同时注册全局效果在下个回合准备阶段返回场上。【缺陷/YGO334】注册全局效果e2时SetReset错误包含了无效的RESET_EVENT+RESETS_STANDARD。
function c51644030.atkop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对方表侧表示怪兽对象tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and c:IsFaceup() then
		local atk=c:GetAttack()
		-- 那只怪兽的攻击力直到回合结束时下降这张卡的攻击力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		if c:IsRelateToEffect(e) and not tc:IsHasEffect(EFFECT_REVERSE_UPDATE) then
			-- 中断效果处理(Duel.BreakEffect)，使降低攻击力与后续自身除外视为不同时处理。
			Duel.BreakEffect()
			-- 将这张卡以暂时除外(REASON_EFFECT+REASON_TEMPORARY)方式除外并判断是否成功。
			if Duel.Remove(c,0,REASON_EFFECT+REASON_TEMPORARY)~=0 then
				-- 那之后，这张卡直到下个回合的准备阶段除外（注册全局连续效果监听准备阶段并返回场上）。【缺陷/YGO334】e2:SetReset误含RESET_EVENT+RESETS_STANDARD。
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
				e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
				e2:SetCountLimit(1)
				-- 将当前回合数记录到e2的Label中，用于在retcon里判断是否为「下个回合」。
				e2:SetLabel(Duel.GetTurnCount())
				e2:SetLabelObject(c)
				e2:SetCondition(c51644030.retcon)
				e2:SetOperation(c51644030.retop)
				-- 设置全局效果e2的重置条件。【缺陷/YGO334】e2通过Duel.RegisterEffect注册为全局效果，而ocgcore全局效果仅响应RESET_PHASE / RESET_CHAIN等重置标志，此处的RESET_EVENT+RESETS_STANDARD会被引擎直接忽略，属于无效标志位（虽RESET_PHASE+PHASE_END,2仍可正常在2个结束阶段后重置，但应移除RESET_EVENT+RESETS_STANDARD，仅保留RESET_PHASE+PHASE_END,2）。
				e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
				-- 向控制者tp注册全局延迟连续效果e2，以在下个回合的准备阶段将这张卡返回场上。
				Duel.RegisterEffect(e2,tp)
			end
		end
	end
end
-- 返回场上的条件函数retcon：判断当前回合数是否大于记录的除外回合数(e:GetLabel())。
function c51644030.retcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认已经进入除外回合之后的回合。
	return Duel.GetTurnCount()>e:GetLabel()
end
-- 返回场上的处理函数retop：将LabelObject中保存的暂时除外卡片返回场上。
function c51644030.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用Duel.ReturnToField将这张卡以离场前的表示形式返回场上。
	Duel.ReturnToField(e:GetLabelObject())
end
