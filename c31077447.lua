--びっくり箱
-- 效果：
-- ①：对方场上有怪兽2只以上存在的场合，对方怪兽的攻击宣言时以那1只怪兽为对象才能发动。那次攻击无效，选那只怪兽以外的对方场上1只怪兽送去墓地。那之后，作为对象的怪兽的攻击力下降送去墓地的怪兽的攻击力和守备力之内较高方的数值。
function c31077447.initial_effect(c)
	-- ①：对方场上有怪兽2只以上存在的场合，对方怪兽的攻击宣言时以那1只怪兽为对象才能发动。那次攻击无效，选那只怪兽以外的对方场上1只怪兽送去墓地。那之后，作为对象的怪兽的攻击力下降送去墓地的怪兽的攻击力和守备力之内较高方的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(c31077447.condition)
	e1:SetTarget(c31077447.target)
	e1:SetOperation(c31077447.activate)
	c:RegisterEffect(e1)
end
-- 定义①效果的发动条件函数。
function c31077447.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查攻击怪兽的控制者是否为对方，且对方怪兽区是否有至少2只怪兽。
	return Duel.GetAttacker():IsControler(1-tp) and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>1
end
-- 定义①效果的对象校验与目标设置函数。
function c31077447.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取此次攻击宣言的攻击怪兽。
	local tc=Duel.GetAttacker()
	if chkc then return chkc==tc end
	if chk==0 then return tc:IsOnField() and tc:IsCanBeEffectTarget(e) end
	-- 将攻击怪兽设为此次发动的取对象目标。
	Duel.SetTargetCard(tc)
end
-- 定义①效果的结算处理函数。
function c31077447.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的攻击怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 尝试无效此次攻击，若无效失败则终止后续处理。
	if not Duel.NegateAttack() then return end
	-- 向发动玩家发送选择要送去墓地的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让发动玩家从对方怪兽区选择1只除对象怪兽外的怪兽。
	local g=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_MZONE,1,1,tc)
	local sc=g:GetFirst()
	-- 【真实脚本缺陷/YGO402】将该怪兽以效果送去墓地，确认操作成功且确实进入墓地后再继续处理。但e1在initial_effect中未设置SetCategory(CATEGORY_TOGRAVE)，且target中缺少SetOperationInfo(0,CATEGORY_TOGRAVE,...)，会导致依赖效果分类检测的卡片无法识别本卡包含送墓效果。
	if sc and Duel.SendtoGrave(sc,REASON_EFFECT)~=0 and sc:IsLocation(LOCATION_GRAVE) then
		-- 中断当前效果处理，使之后的攻击力下降与前段送墓视为不同时处理（会造成错时点）。
		Duel.BreakEffect()
		local val=math.max(0,sc:GetAttack(),sc:GetDefense())
		-- 那之后，作为对象的怪兽的攻击力下降送去墓地的怪兽的攻击力和守备力之内较高方的数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-val)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		-- 【真实脚本缺陷/YGO351】将降低攻击力的单卡效果注册给对象怪兽tc，但结算中在注册前缺少tc:IsRelateToEffect(e)及tc:IsFaceup()关联与表侧表示检查；若对象在结算途中失去关联或变为里侧表示，脚本仍会直接调用RegisterEffect。正确写法应在注册前加上关联及表侧表示校验。
		tc:RegisterEffect(e1)
	end
end
