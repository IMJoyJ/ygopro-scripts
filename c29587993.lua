--霞の谷の巨神鳥
-- 效果：
-- 这张卡的效果在同一连锁上只能发动1次。
-- ①：魔法·陷阱·怪兽的效果发动时，以自己场上1张「霞之谷」卡为对象才能发动。那张自己的「霞之谷」卡回到持有者手卡，那个发动无效并破坏。
function c29587993.initial_effect(c)
	-- 这张卡的效果在同一连锁上只能发动1次。①：魔法·陷阱·怪兽的效果发动时，以自己场上1张「霞之谷」卡为对象才能发动。那张自己的「霞之谷」卡回到持有者手卡，那个发动无效并破坏。存在真实缺陷(YGO402)：e1:SetCategory 只设置了 CATEGORY_NEGATE+CATEGORY_DESTROY，遗漏了 CATEGORY_TOHAND。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(29587993,0))  --"效果发动无效并破坏"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetCondition(c29587993.discon)
	e1:SetTarget(c29587993.distg)
	e1:SetOperation(c29587993.disop)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查本卡未确定战斗破坏，且当前连锁发动的效果可以被发动无效。
function c29587993.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认本卡未处于战斗破坏确定状态(STATUS_BATTLE_DESTROYED)，且连锁 ev 的发动可被无效(Duel.IsChainNegatable)。
	return not c:IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev)
end
-- 对象过滤函数：检查该卡是否为表侧表示、属于「霞之谷」(0x37)字段且能返回手卡。
function c29587993.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x37) and c:IsAbleToHand()
end
-- 发动目标函数：以自己场上 1 张表侧表示的「霞之谷」卡为对象，并依次设置返回手卡、发动无效及（若满足）破坏的操作信息。
function c29587993.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and c29587993.filter(chkc) end
	-- 发动时检查：确认自己场上存在至少 1 张可作为对象的表侧表示「霞之谷」卡。
	if chk==0 then return Duel.IsExistingTarget(c29587993.filter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向玩家 tp 发送选择提示：请选择要返回手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家 tp 从自己场上选择 1 张符合 filter 条件的「霞之谷」卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,c29587993.filter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 设置操作信息：预计将对象卡 g 返回持有者手卡(CATEGORY_TOHAND)。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 设置操作信息：预计使连锁 eg 的发动无效(CATEGORY_NEGATE)。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若发动效果的卡仍与效果关联且可被破坏，则设置操作信息：预计破坏连锁对象 eg(CATEGORY_DESTROY)。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果处理函数：确认对象卡仍表侧且与效果关联，先将其返回手卡，若成功回到手卡再无效对应发动并破坏。
function c29587993.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡（自己场上的「霞之谷」卡）。
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	-- 以效果原因(REASON_EFFECT)将对象卡 tc 返回持有者手卡。真实缺陷(YGO402)：发动型效果 e1 调用了 Duel.SendtoHand 且 distg 已设置 CATEGORY_TOHAND 操作信息，但 e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY) 漏掉了 CATEGORY_TOHAND；这会导致依赖检查效果 Category 的判定误判该效果不包含回手处理，应补充 CATEGORY_TOHAND。
	Duel.SendtoHand(tc,nil,REASON_EFFECT)
	if not tc:IsLocation(LOCATION_HAND) then return end
	-- 若对象卡已成功回到手卡，则尝试使连锁 ev 的发动无效；仅当无效成功且发动该效果的卡仍与效果 re 关联时继续执行破坏。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因(REASON_EFFECT)破坏连锁对象 eg。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
