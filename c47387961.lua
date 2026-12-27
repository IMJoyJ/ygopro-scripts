--No.8 紋章王ゲノム・ヘリター
-- 效果：
-- 4星「纹章兽」怪兽×2
-- ①：1回合1次，以对方场上1只超量怪兽为对象才能发动。这张卡原本攻击力变成和那只怪兽的攻击力相同，得到和那只怪兽的原本的卡名·效果相同的卡名·效果。那之后，作为对象的怪兽的攻击力变成0，效果无效化。这个效果直到结束阶段适用。
function c47387961.initial_effect(c)
	-- 为这张卡添加超量召唤手续：使用2只4星且卡名含有「纹章兽」（0x76）的怪兽进行超量召唤。
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x76),4,2)
	c:EnableReviveLimit()
	-- ①：1回合1次，以对方场上1只超量怪兽为对象才能发动。这张卡原本攻击力变成和那只怪兽的攻击力相同，得到和那只怪兽的原本的卡名·效果相同的卡名·效果。那之后，作为对象的怪兽的攻击力变成0，效果无效化。这个效果直到结束阶段适用。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetDescription(aux.Stringid(47387961,0))  --"获得效果"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c47387961.target)
	e1:SetOperation(c47387961.operation)
	c:RegisterEffect(e1)
end
-- 记录这张卡的「No.」编号为8。
aux.xyz_number[47387961]=8
-- 对象筛选函数：筛选表侧表示的超量怪兽。
function c47387961.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
end
-- ①效果目标设定函数：校验并选择对方怪兽区1只表侧表示的超量怪兽作为对象。
function c47387961.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c47387961.filter(chkc) end
	-- 发动检查：确认对方怪兽区存在至少1只表侧表示的超量怪兽。
	if chk==0 then return Duel.IsExistingTarget(c47387961.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动者tp发送提示，要求选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动者tp从对方怪兽区选择1只表侧表示的超量怪兽作为效果对象。
	Duel.SelectTarget(tp,c47387961.filter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ①效果处理函数：复制对象怪兽的卡名、攻击力（改为本卡原本攻击力）与原本效果，并将对象攻击力变为0且无效其效果，最后注册结束阶段复位效果e7。[真实缺陷/YGO307] e6(EFFECT_DISABLE_EFFECT)缺少SetValue(RESET_TURN_SET)。
function c47387961.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次发动所指定的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc and c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local atk=tc:GetAttack()
		-- 得到和那只怪兽的原本的卡名相同的卡名，直到结束阶段适用（同时为克隆e2改变原本攻击力提供基础）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(tc:GetOriginalCodeRule())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_BASE_ATTACK_FINAL)
		e2:SetValue(atk)
		c:RegisterEffect(e2)
		local cid=c:CopyEffect(tc:GetOriginalCode(),RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,1)
		-- 那之后，作为对象的怪兽的攻击力变成0，直到结束阶段适用。
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetCode(EFFECT_SET_ATTACK_FINAL)
		e4:SetValue(0)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e4)
		e1:SetLabelObject(e2)
		e2:SetLabelObject(e4)
		-- 检查对象怪兽tc是否为表侧表示且尚未被无效化（可被无效的效果怪兽）。
		if aux.NegateMonsterFilter(tc) then
			-- 将对象怪兽的效果无效化（EFFECT_DISABLE），直到结束阶段适用。
			local e5=Effect.CreateEffect(c)
			e5:SetType(EFFECT_TYPE_SINGLE)
			e5:SetCode(EFFECT_DISABLE)
			e5:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e5)
			-- 将对象怪兽的效果无效化（EFFECT_DISABLE_EFFECT），直到结束阶段适用。[真实缺陷/YGO307] 缺少e6:SetValue(RESET_TURN_SET)，对象怪兽变为里侧表示时可能无法正确重置无效状态。
			local e6=Effect.CreateEffect(c)
			e6:SetType(EFFECT_TYPE_SINGLE)
			-- 设置效果类型为单卡效果无效（EFFECT_DISABLE_EFFECT）。[真实缺陷/YGO307] 缺少e6:SetValue(RESET_TURN_SET)，导致对象怪兽被盖放为里侧表示时，其效果无效化状态可能无法按常规正确重置，应补充e6:SetValue(RESET_TURN_SET)。
			e6:SetCode(EFFECT_DISABLE_EFFECT)
			e6:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e6)
			e4:SetLabelObject(e5)
			e5:SetLabelObject(e6)
		end
		-- 这个效果直到结束阶段适用：注册结束阶段的持续型复位效果e7，到时解除复制的效果并手动重置e1、e2、e4及e5、e6，同时提示对方。
		local e7=Effect.CreateEffect(c)
		e7:SetDescription(aux.Stringid(47387961,1))  --"结束复制效果"
		e7:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e7:SetCode(EVENT_PHASE+PHASE_END)
		e7:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e7:SetCountLimit(1)
		e7:SetRange(LOCATION_MZONE)
		e7:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e7:SetLabel(cid)
		e7:SetLabelObject(e1)
		e7:SetOperation(c47387961.rstop)
		c:RegisterEffect(e7)
	end
end
-- e7结束阶段复位处理函数：清除CopyEffect产生的效果与RESET_DISABLE相关效果，逐一Reset保存于LabelObject链中的e1/e2/e4（及存在的e5/e6），并播放提示动画。
function c47387961.rstop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local cid=e:GetLabel()
	c:ResetEffect(cid,RESET_COPY)
	c:ResetEffect(RESET_DISABLE,RESET_EVENT)
	local e1=e:GetLabelObject()
	local e2=e1:GetLabelObject()
	local e4=e2:GetLabelObject()
	local e5=e4:GetLabelObject()
	e1:Reset()
	e2:Reset()
	e4:Reset()
	if e5 then
		local e6=e5:GetLabelObject()
		e5:Reset()
		e6:Reset()
	end
	-- 对本卡执行HintSelection动画，提示玩家正在处理复位效果的卡片。
	Duel.HintSelection(Group.FromCards(c))
	-- 向对方玩家提示本卡执行了“结束复制效果”。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
