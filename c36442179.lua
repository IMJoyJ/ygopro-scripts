--BF－竜巻のハリケーン
-- 效果：
-- ①：1回合1次，以场上1只同调怪兽为对象才能发动。这张卡的攻击力直到回合结束时变成和作为对象的怪兽的攻击力相同。
function c36442179.initial_effect(c)
	-- ①：1回合1次，以场上1只同调怪兽为对象才能发动。这张卡的攻击力直到回合结束时变成和作为对象的怪兽的攻击力相同。注：子函数存在两处真实缺陷，详见 target 中 chkc 误限对方场（第20行）与 operation 中 SetReset 缺 RESET_DISABLE（第33行）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(36442179,0))  --"攻击变化"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c36442179.target)
	e1:SetOperation(c36442179.operation)
	c:RegisterEffect(e1)
end
-- 过滤条件：场上表侧表示的同调怪兽
function c36442179.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO)
end
-- 检查并选择效果①的对象（场上1只表侧表示同调怪兽）。【真实缺陷】第20行 chkc 分支多写了 chkc:IsControler(1-tp)，而卡文及官方裁定为双方场上任意同调怪兽（下方 IsExistingTarget/SelectTarget 也是 LOCATION_MZONE,LOCATION_MZONE）；若对象转移到自己场上的其他同调怪兽时会被误判为不合法，应删去 chkc:IsControler(1-tp) and。
function c36442179.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c36442179.filter(chkc) end
	-- 检查双方怪兽区是否存在至少1只满足过滤条件且可成为效果对象的卡
	if chk==0 then return Duel.IsExistingTarget(c36442179.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送选择表侧表示卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家从双方怪兽区选择1只满足过滤条件的同调怪兽作为效果对象
	Duel.SelectTarget(tp,c36442179.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 效果①的处理函数：若自身和对象均表侧在场且仍与本效果有联系，则将自身攻击力直到回合结束时变为与对象当前攻击力相同（注：第33行 SetReset 缺少 RESET_DISABLE，见诊断行说明）
function c36442179.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁中指定的对象同调怪兽
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) and tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 这张卡的攻击力直到回合结束时变成和作为对象的怪兽的攻击力相同。（注：第33行缺少 RESET_DISABLE，详见诊断行注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(tc:GetAttack())
		-- 【真实缺陷 / YGO401 / 官方FAQ 18191】仅作用于自身的怪兽攻守变化效果（EFFECT_TYPE_SINGLE 且 owner==handler）在 SetReset 中缺少 RESET_DISABLE；按 ocgcore card.cpp:1767 及官方 FAQ 18191，被无限泡影/效果遮蒙者等临时无效时本应永久解除该攻击力变化，缺少 RESET_DISABLE 会导致无效时未重置（临时无效结束后攻击力错误回弹）。应改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
