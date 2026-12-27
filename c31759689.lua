--ティンダングル・ハウンド
-- 效果：
-- ①：这张卡反转的场合，以这张卡以外的场上1只表侧表示怪兽为对象才能发动。这张卡的攻击力上升作为对象的怪兽的原本攻击力数值。那之后，作为对象的怪兽变成里侧守备表示。
-- ②：对方场上的怪兽的攻击力下降和那怪兽成为连接状态的怪兽数量×1000。
-- ③：这张卡被战斗·效果破坏送去墓地的场合，以场上1只里侧表示怪兽为对象才能发动。那只怪兽变成表侧守备表示。
function c31759689.initial_effect(c)
	-- ①：这张卡反转的场合，以这张卡以外的场上1只表侧表示怪兽为对象才能发动。这张卡的攻击力上升作为对象的怪兽的原本攻击力数值。那之后，作为对象的怪兽变成里侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(31759689,0))
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_ATKCHANGE+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c31759689.target)
	e1:SetOperation(c31759689.operation)
	c:RegisterEffect(e1)
	-- ②：对方场上的怪兽的攻击力下降和那怪兽成为连接状态的怪兽数量×1000。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetValue(c31759689.val)
	c:RegisterEffect(e2)
	-- ③：这张卡被战斗·效果破坏送去墓地的场合，以场上1只里侧表示怪兽为对象才能发动。那只怪兽变成表侧守备表示。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(31759689,1))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCategory(CATEGORY_POSITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c31759689.poscon)
	e3:SetTarget(c31759689.postg)
	e3:SetOperation(c31759689.posop)
	c:RegisterEffect(e3)
end
-- ①效果目标过滤：筛选表侧表示、可变成里侧表示且原本攻击力大于0的怪兽（注：脚本额外限定GetBaseAttack()>0）
function c31759689.filter(c)
	return c:IsFaceup() and c:IsCanTurnSet() and c:GetBaseAttack()>0
end
-- ①效果发动检查与对象选择：支持对象转移校验chkc，排除这张卡自身并在双方怪兽区选择1只满足filter条件的怪兽
function c31759689.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验chkc时缺少排除自身条件（and chkc~=e:GetHandler()），与卡文“这张卡以外”及同函数chk==0/SelectTarget中排除e:GetHandler()不一致。在暗迁士等转移效果对象的场合，若将对象转移至猎犬自身会误通过校验并导致其把自己变成里侧守备表示（加攻也会被重置）；应补全为 chkc:IsLocation(LOCATION_MZONE) and c31759689.filter(chkc) and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c31759689.filter(chkc) end
	-- 发动前检查：确认双方怪兽区存在至少1只除这张卡自身（e:GetHandler()）以外且满足filter条件的怪兽
	if chk==0 then return Duel.IsExistingTarget(c31759689.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向发动玩家tp提示“请选择效果的对象”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让tp从双方怪兽区选择1只除这张卡自身以外的满足filter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,c31759689.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
end
-- ①效果处理：读取对象怪兽的原本攻击力使自身攻击力永久上升（重置前），那之后把对象怪兽变成里侧守备表示
function c31759689.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc and c:IsRelateToEffect(e) and c:IsFaceup() then
		local atk=tc:GetBaseAttack()
		-- 创建并给这张卡自身注册攻击力上升atk的单一效果（在离场/里侧/效果无效时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
		-- 中断当前效果处理（那之后），使前后的加攻与改变表示形式视为不同时处理
		Duel.BreakEffect()
		-- 将对象怪兽tc变成里侧守备表示（POS_FACEDOWN_DEFENSE）
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
	end
end
-- 连接状态过滤条件：判断c的连接区包含ec，或ec的连接区包含c（即两只怪兽处于相互连接状态）
function c31759689.atkfilter(c,ec)
	return (c:GetLinkedGroup() and c:GetLinkedGroup():IsContains(ec)) or (ec:GetLinkedGroup() and ec:GetLinkedGroup():IsContains(c))
end
-- ②效果数值计算函数：统计双方怪兽区中与目标对方怪兽c处于连接状态的怪兽数量并乘以-1000
function c31759689.val(e,c)
	-- 返回与怪兽c（排除c自身）处于连接状态的双方场上怪兽数量×(-1000)作为攻击力变化值
	return Duel.GetMatchingGroupCount(c31759689.atkfilter,0,LOCATION_MZONE,LOCATION_MZONE,c,c)*-1000
end
-- ③效果发动条件：这张卡因破坏（REASON_DESTROY）且原因是战斗或效果（REASON_BATTLE+REASON_EFFECT）送去墓地
function c31759689.poscon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_BATTLE+REASON_EFFECT)
end
-- ③效果目标过滤：筛选里侧表示且可以改变表示形式的怪兽
function c31759689.posfilter(c)
	return c:IsFacedown() and c:IsCanChangePosition()
end
-- ③效果对象检查与选择：支持对象转移校验chkc，并在双方怪兽区选择1只里侧表示怪兽为对象
function c31759689.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c31759689.posfilter(chkc) end
	-- 发动前检查：确认双方怪兽区存在至少1只满足posfilter条件的里侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(c31759689.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家tp提示“请选择要改变表示形式的怪兽”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让tp从双方怪兽区选择1只里侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,c31759689.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- ③效果处理：若对象怪兽仍与效果有联系且当前不是表侧守备表示，则将其变成表侧守备表示
function c31759689.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and not tc:IsPosition(POS_FACEUP_DEFENSE) then
		-- 将对象怪兽tc变成表侧守备表示（POS_FACEUP_DEFENSE）
		Duel.ChangePosition(tc,POS_FACEUP_DEFENSE)
	end
end
