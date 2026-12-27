--霞の谷の雷神鬼
-- 效果：
-- 调整＋调整以外的名字带有「霞之谷」的怪兽1只以上
-- 1回合1次，选择这张卡以外的自己场上1张卡才能发动。选择的自己的卡回到持有者手卡，这张卡的攻击力直到结束阶段时上升500。这个效果在对方回合也能发动。
function c89310929.initial_effect(c)
	-- 定义同调召唤素材要求：任意调整1只＋调整以外的名字带有「霞之谷」的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsSetCard,0x37),1)
	c:EnableReviveLimit()
	-- 1回合1次，选择这张卡以外的自己场上1张卡才能发动。选择的自己的卡回到持有者手卡，这张卡的攻击力直到结束阶段时上升500。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(89310929,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	e1:SetCountLimit(1)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetRange(LOCATION_MZONE)
	-- 限定伤害步骤中仅可在伤害计算前发动（aux.dscon）
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c89310929.target)
	e1:SetOperation(c89310929.operation)
	c:RegisterEffect(e1)
end
-- 取对象校验与目标选择函数：检查并选择自己场上除本卡外的1张可回手卡的卡作为对象，并登记返回手卡的操作信息
function c89310929.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】对象转移校验 `if chkc then` 漏写了排除本卡自身的条件 `chkc~=e:GetHandler()`，与卡文「选择这张卡以外的自己场上1张卡」以及同函数 IsExistingTarget/SelectTarget 排除自身不一致。实际影响：被「暗迁士·霸王」等转移对象效果处理时，可能将对象错误转移到本卡自身并弹回手卡。正确写法应补上 `chkc~=e:GetHandler()`。
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and chkc:IsAbleToHand() end
	-- 发动条件检查：确认自己场上是否存在除这张卡以外的至少1张可返回手卡的对象卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,e:GetHandler()) end
	-- 向发动玩家提示选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让发动玩家选择自己场上除这张卡以外的1张可返回手卡的卡作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler())
	-- 登记本次发动将选中的对象卡返回手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 效果结算函数：将对象卡返回持有者手卡；若成功回到手卡且本卡仍在场表侧表示，则使其攻击力直到结束阶段上升500
function c89310929.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象卡
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 按效果原因将对象卡返回持有者的手卡
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) or not tc:IsLocation(LOCATION_HAND) then return end
	-- 这张卡的攻击力直到结束阶段时上升500。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(500)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
