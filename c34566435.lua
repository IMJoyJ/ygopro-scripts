--エッジインプ・DTモドキ
-- 效果：
-- 这张卡在规则上也当作「魔玩具」卡使用。「锋利小鬼·仿DT」的效果1回合只能使用1次。
-- ①：以自己的场上·墓地1只「魔玩具」融合怪兽为对象才能发动。这张卡的攻击力·守备力直到回合结束时变成和那只怪兽的原本数值相同。
function c34566435.initial_effect(c)
	-- ①：以自己的场上·墓地1只「魔玩具」融合怪兽为对象才能发动。这张卡的攻击力·守备力直到回合结束时变成和那只怪兽的原本数值相同。（另注：卡文首句「这张卡在规则上也当作「魔玩具」卡使用」由卡片数据库setcode实现；e1的SetCategory只标了CATEGORY_ATKCHANGE未含CATEGORY_DEFCHANGE，且SetReset缺少RESET_DISABLE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(34566435,0))  --"攻守变化"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,34566435)
	e1:SetTarget(c34566435.target)
	e1:SetOperation(c34566435.operation)
	c:RegisterEffect(e1)
end
-- 定义对象过滤条件filter：在墓地或场上表侧表示、属于融合怪兽且卡名含有「魔玩具」（0xad）
function c34566435.filter(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsType(TYPE_FUSION) and c:IsSetCard(0xad)
end
-- 定义e1的对象检查与选择函数target：检查并选取自己场上·墓地1只符合条件的「魔玩具」融合怪兽为对象
function c34566435.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and c34566435.filter(chkc) end
	-- 检查自己场上·墓地是否存在至少1只可成为对象的「魔玩具」融合怪兽
	if chk==0 then return Duel.IsExistingTarget(c34566435.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送选择提示「请选择表侧表示的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己场上·墓地选择1只符合条件的「魔玩具」融合怪兽作为效果对象
	Duel.SelectTarget(tp,c34566435.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
end
-- 定义e1的效果处理函数operation：若自身与对象仍与效果有联系且状态有效，则将自身的攻击力·守备力直到回合结束时变为对象的原本数值
function c34566435.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的目标怪兽tc
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e) and (tc:IsLocation(LOCATION_GRAVE) or tc:IsFaceup()) then
		-- 这张卡的攻击力·守备力直到回合结束时变成和那只怪兽的原本数值相同。（注：真实脚本缺陷——第34行SetReset缺少+RESET_DISABLE，且e2通过Clone继承同样受影响）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(tc:GetBaseAttack())
		-- [真实缺陷/YGO401] 仅作用于自身的发动型攻守变化效果未包含RESET_DISABLE；按官方OCG FAQ 18191，若被无限泡影/效果遮蒙者等临时无效，无效结束后攻守会错误回弹到复制的数值，应改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END（后续e2=e1:Clone()也会一并修复）
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
		e2:SetValue(tc:GetBaseDefense())
		c:RegisterEffect(e2)
	end
end
