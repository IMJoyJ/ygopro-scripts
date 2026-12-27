--カードガード
-- 效果：
-- 这张卡召唤·特殊召唤成功时，给这张卡放置1个守卫指示物。这张卡放置的守卫指示物每有1个，这张卡的攻击力上升300。此外，1回合1次，可以把这张卡放置的1个守卫指示物取除，并给这张卡以外的自己场上表侧表示存在的1张卡放置1个守卫指示物。选择的卡被破坏的场合，作为代替把1个守卫指示物取除。
function c4694209.initial_effect(c)
	-- 这张卡召唤·特殊召唤成功时，给这张卡放置1个守卫指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(4694209,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c4694209.addct)
	e1:SetOperation(c4694209.addc)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这张卡放置的守卫指示物每有1个，这张卡的攻击力上升300。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(c4694209.attackup)
	c:RegisterEffect(e3)
	-- 此外，1回合1次，可以把这张卡放置的1个守卫指示物取除，并给这张卡以外的自己场上表侧表示存在的1张卡放置1个守卫指示物。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(4694209,1))  --"转移指示物"
	e4:SetCategory(CATEGORY_COUNTER)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetCountLimit(1)
	e4:SetRange(LOCATION_MZONE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCost(c4694209.addccost2)
	e4:SetTarget(c4694209.addct2)
	e4:SetOperation(c4694209.addc2)
	c:RegisterEffect(e4)
end
c4694209.mentioned_counter={
	[0x1021]=true,
}
-- ①效果的发动目标检查及操作信息函数：必发效果始终返回true，并设置放置1个守卫指示物(0x1021)的操作信息
function c4694209.addct(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的指示物操作信息（预计放置1个守卫指示物0x1021）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x1021)
end
-- ①效果处理函数：若本卡仍与效果有关联，则在本卡上放置1个守卫指示物(0x1021)
function c4694209.addc(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		e:GetHandler():AddCounter(0x1021,1)
	end
end
-- 攻击力增益计算函数：按本卡当前守卫指示物(0x1021)数量×300返回上升数值
function c4694209.attackup(e,c)
	return c:GetCounter(0x1021)*300
end
-- ③效果代价函数：检查并从本卡取除1个守卫指示物(0x1021)作为发动代价
function c4694209.addccost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x1021,1,REASON_COST) end
	e:GetHandler():RemoveCounter(tp,0x1021,1,REASON_COST)
end
-- ③效果取对象函数：检查并选择本卡以外的自己场上1张可放置守卫指示物的卡作为对象；【注意】if chkc分支存在YGO304缺陷，未排除自身
function c4694209.addct2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真缺陷-YGO304】对象转移校验缺少chkc~=e:GetHandler()自身排除条件，与下方Duel.IsExistingTarget/SelectTarget排除e:GetHandler()不一致；遭遇暗迁士等转移对象效果时可能非法把对象转移到本卡自身，违背卡文“这张卡以外的自己场上表侧表示存在的1张卡”，应补充and chkc~=e:GetHandler()
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and chkc:IsCanAddCounter(0x1021,1) end
	-- 发动前检查自己场上（排除本卡自身）是否存在至少1张可放置守卫指示物的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,LOCATION_ONFIELD,0,1,e:GetHandler(),0x1021,1) end
	-- 向玩家tp发送选择指示物转移目标的提示信息（"转移指示物"）
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(4694209,1))  --"转移指示物"
	-- 让玩家tp从自己场上（排除本卡自身）选择1张可放置守卫指示物的卡作为效果对象
	Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler(),0x1021,1)
end
-- ③效果处理函数：若对象仍表侧表示且与效果关联，则给其放置1个守卫指示物，并在其尚未持有标记时赋予取除指示物代破的永续效果
function c4694209.addc2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		tc:AddCounter(0x1021,1)
		if tc:GetFlagEffect(4694209)~=0 then return end
		-- 选择的卡被破坏的场合，作为代替把1个守卫指示物取除。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EFFECT_DESTROY_REPLACE)
		e1:SetTarget(c4694209.reptg)
		e1:SetOperation(c4694209.repop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		tc:RegisterFlagEffect(4694209,RESET_EVENT+RESETS_STANDARD,0,0)
	end
end
-- 代破检查函数：非规则破坏且该卡仍持有至少1个守卫指示物(0x1021)时可适用代替破坏
function c4694209.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsReason(REASON_RULE) and e:GetHandler():GetCounter(0x1021)>0 end
	return true
end
-- 代破处理函数：从该卡取除1个守卫指示物(0x1021)作为破坏代替
function c4694209.repop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RemoveCounter(tp,0x1021,1,REASON_EFFECT)
end
