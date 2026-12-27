--リチュア・キラー
-- 效果：
-- 这张卡召唤·反转召唤成功时，自己场上有这张卡以外的名字带有「遗式」的怪兽表侧表示存在的场合，可以选择这张卡以外的自己场上存在的1只怪兽回到手卡。
function c37557626.initial_effect(c)
	-- 这张卡召唤·反转召唤成功时，自己场上有这张卡以外的名字带有「遗式」的怪兽表侧表示存在的场合，可以选择这张卡以外的自己场上存在的1只怪兽回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(37557626,0))  --"返回手卡"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCondition(c37557626.condition)
	e1:SetTarget(c37557626.target)
	e1:SetOperation(c37557626.operation)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e2)
end
-- 过滤条件函数：判断怪兽是否为表侧表示且卡名带有「遗式」（0x3a）。
function c37557626.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x3a)
end
-- 效果发动条件函数：检查自己场上是否存在这张卡以外的表侧表示「遗式」怪兽。
function c37557626.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在除效果持有者自身外至少1只满足cfilter条件的卡（表侧表示「遗式」怪兽）。
	return Duel.IsExistingMatchingCard(c37557626.cfilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- 效果目标函数：处理对象转移校验、发动可用性检查、取对象选择并登记回手卡操作信息。
function c37557626.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数Duel.IsExistingTarget/SelectTarget排除自身不一致；实战中遇到暗迁士等转移对象效果时，可能错误地允许将对象转移至这张卡自身，违反卡文「这张卡以外的自己场上存在的1只怪兽」的要求。正确写法应补充and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsAbleToHand() end
	-- 发动可用性检查：判断自己怪兽区是否存在除本卡外至少1只可作为效果对象并返回手卡的怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动者tp发送选卡提示信息：请选择要返回手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让tp选择自己怪兽区中除本卡外的1只可返回手卡的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记当前连锁的操作信息：将选中的对象卡组g（1只）返回手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 效果处理函数：再次确认场上存在其他表侧表示「遗式」怪兽后，将仍与效果关联的对象怪兽返回手卡。
function c37557626.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时的条件再确认：若自己怪兽区已不存在除本卡外的表侧表示「遗式」怪兽，则直接终止处理（不回手）。
	if not Duel.IsExistingMatchingCard(c37557626.cfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) then return end
	-- 获取当前连锁的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因（REASON_EFFECT）将对象怪兽返回其持有者的手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
