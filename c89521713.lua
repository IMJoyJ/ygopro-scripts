--マドルチェ・クロワンサン
-- 效果：
-- 这张卡被对方破坏送去墓地时，这张卡回到卡组。此外，1回合1次，选择这张卡以外的自己场上1张名字带有「魔偶甜点」的卡才能发动。选择的卡回到手卡，这张卡的等级上升1星，攻击力上升300。
function c89521713.initial_effect(c)
	-- 这张卡被对方破坏送去墓地时，这张卡回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(89521713,0))  --"返回卡组"
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c89521713.retcon)
	e1:SetTarget(c89521713.rettg)
	e1:SetOperation(c89521713.retop)
	c:RegisterEffect(e1)
	-- 此外，1回合1次，选择这张卡以外的自己场上1张名字带有「魔偶甜点」的卡才能发动。选择的卡回到手卡，这张卡的等级上升1星，攻击力上升300。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(89521713,1))  --"返回手牌"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c89521713.thtg)
	e2:SetOperation(c89521713.thop)
	c:RegisterEffect(e2)
end
-- ①效果发动条件：这张卡因破坏原因送去墓地、造成破坏的玩家是对方且原控制者为自己
function c89521713.retcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_DESTROY) and e:GetHandler():GetReasonPlayer()==1-tp
		and e:GetHandler():IsPreviousControler(tp)
end
-- ①效果发动目标设定（必发）：直接返回 true 并登记本卡回到卡组的操作信息
function c89521713.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记本次发动将把本卡返回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end
-- ①效果结算函数：若本卡仍与效果有联系，则将其返回卡组并洗牌
function c89521713.retop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 以效果原因将这张卡返回持有者卡组并洗牌
		Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ②效果对象过滤函数：检查卡片是否为表侧表示、属于「魔偶甜点」字段且可返回手卡
function c89521713.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x71) and c:IsAbleToHand()
end
-- ②效果取对象与校验函数：检查并选择自己场上除本卡外的1张表侧表示「魔偶甜点」卡作为对象，并登记回手操作信息
function c89521713.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】对象转移校验 `if chkc then` 漏写了排除本卡自身的条件 `chkc~=e:GetHandler()`，与卡文「选择这张卡以外的自己场上1张名字带有「魔偶甜点」的卡」以及同函数 IsExistingTarget/SelectTarget 排除自身不一致。实际影响：被「暗迁士·霸王」等转移对象效果处理时，可能将对象错误转移到本卡自身并弹回手卡。正确写法应补上 `chkc~=e:GetHandler()`。
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and c89521713.filter(chkc) end
	-- 发动条件检查：确认自己场上是否存在除这张卡以外的至少1张符合条件的「魔偶甜点」卡
	if chk==0 then return Duel.IsExistingTarget(c89521713.filter,tp,LOCATION_ONFIELD,0,1,e:GetHandler()) end
	-- 向发动玩家提示选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让发动玩家选择自己场上除这张卡以外的1张表侧表示「魔偶甜点」卡作为效果对象
	local g=Duel.SelectTarget(tp,c89521713.filter,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler())
	-- 登记本次发动将所选对象卡返回手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果结算函数：将对象卡返回手卡；若成功回手且本卡仍在场表侧表示，则使其等级上升1星、攻击力上升300
function c89521713.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象卡
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡仍与效果有联系且为表侧表示，并将其成功返回持有者手卡
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
		if c:IsRelateToEffect(e) and c:IsFaceup() then
			-- 这张卡的等级上升1星，攻击力上升300。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_LEVEL)
			e1:SetValue(1)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetValue(300)
			c:RegisterEffect(e2)
		end
	end
end
