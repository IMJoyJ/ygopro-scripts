--神樹獣ハイペリュトン
-- 效果：
-- 9星怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己回合，自己把魔法·陷阱·怪兽的效果发动时，以和那个效果相同种类（怪兽·魔法·陷阱）的自己墓地1张卡为对象才能发动。把作为对象的卡在这张卡下面重叠作为超量素材。
-- ②：对方回合，魔法·陷阱·怪兽的效果发动时才能发动。和那个效果相同种类（怪兽·魔法·陷阱）的1个超量素材从这张卡取除，那个发动无效并破坏。
function c9349094.initial_effect(c)
	-- 设置超量召唤手续：以9星怪兽×2作为超量素材进行叠放召唤。
	aux.AddXyzProcedure(c,nil,9,2)
	c:EnableReviveLimit()
	-- ①：自己回合，自己把魔法·陷阱·怪兽的效果发动时，以和那个效果相同种类（怪兽·魔法·陷阱）的自己墓地1张卡为对象才能发动。把作为对象的卡在这张卡下面重叠作为超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9349094,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,9349094)
	e1:SetCondition(c9349094.ovcon)
	e1:SetTarget(c9349094.ovtg)
	e1:SetOperation(c9349094.ovop)
	c:RegisterEffect(e1)
	-- ②：对方回合，魔法·陷阱·怪兽的效果发动时才能发动。和那个效果相同种类（怪兽·魔法·陷阱）的1个超量素材从这张卡取除，那个发动无效并破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(9349094,1))
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,9349095)
	e2:SetCondition(c9349094.negcon)
	e2:SetTarget(c9349094.negtg)
	e2:SetOperation(c9349094.negop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：必须是自己的回合，且连锁发动方为自己tp。
function c9349094.ovcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为自己tp，且当前触发连锁的发动玩家rp是否为自己tp。
	return Duel.GetTurnPlayer()==tp and rp==tp
end
-- ①效果的墓地对象过滤函数：匹配与发动效果种类typ相同且可以作为超量素材的卡。
function c9349094.ovfilter(c,typ)
	return c:IsType(typ) and c:IsCanOverlay()
end
-- ①效果的目标检查：取发动效果的怪兽/魔法/陷阱种类，确认自身仍是超量怪兽且墓地存在对应种类的合法对象卡。
function c9349094.ovtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local typ=bit.band(re:GetActiveType(),TYPE_MONSTER+TYPE_SPELL+TYPE_TRAP)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c9349094.ovfilter(chkc,typ) end
	if chk==0 then return e:GetHandler():IsType(TYPE_XYZ)
		-- 检查自己墓地是否存在至少1只与发动效果种类相同且可作超量素材的对象卡。
		and Duel.IsExistingTarget(c9349094.ovfilter,tp,LOCATION_GRAVE,0,1,nil,typ) end
	-- 向自己玩家发送“请选择效果的对象”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己墓地选择1张与发动效果种类相同的卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,c9349094.ovfilter,tp,LOCATION_GRAVE,0,1,1,nil,typ)
	-- 向系统声明本次效果处理涉及对象卡g离开墓地（CATEGORY_LEAVE_GRAVE）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- ①效果的处理函数：确认自身与对象卡均仍与效果关联且对象可作为超量素材时，将其叠放到这张卡下面。
function c9349094.ovop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取本次发动时选择的唯一墓地对象卡tc。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsCanOverlay() then
		-- 将对象卡tc叠放到这张卡c下面作为超量素材。
		Duel.Overlay(c,Group.FromCards(tc))
	end
end
-- ②效果的发动条件：必须是对方回合，当前连锁可被无效发动，且自身未处于被战斗破坏状态。
function c9349094.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（1-tp）、连锁ev的发动可被无效，且自身未处于STATUS_BATTLE_DESTROYED状态。
	return Duel.GetTurnPlayer()==1-tp and Duel.IsChainNegatable(ev) and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED)
end
-- ②效果的目标检查：确认自身可按效果原因取除超量素材，且当前素材中存在与发动效果种类相同的卡，并设置无效与破坏的操作信息。
function c9349094.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		local typ=bit.band(re:GetActiveType(),TYPE_MONSTER+TYPE_SPELL+TYPE_TRAP)
		return c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) and c:GetOverlayGroup():IsExists(Card.IsType,1,nil,typ)
	end
	-- 向系统声明本次效果处理将使连锁ev的发动无效（CATEGORY_NEGATE）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若发动效果的卡仍与该效果关联且可被破坏，则声明将破坏eg的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ②效果的处理函数：从这张卡选1个与发动效果种类相同的超量素材送去墓地（取除），成功后再无效该发动并破坏该卡。
function c9349094.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) then return end
	local typ=bit.band(re:GetActiveType(),TYPE_MONSTER+TYPE_SPELL+TYPE_TRAP)
	local og=e:GetHandler():GetOverlayGroup():Filter(Card.IsType,nil,typ)
	if og:GetCount()<=0 then return end
	-- 向自己玩家发送“请选择要取除的超量素材”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)  --"请选择要取除的超量素材"
	local g=og:Select(tp,1,1,nil)
	-- 确认已选到素材且以效果原因送去墓地成功（实际送墓数量大于0）。
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 then
		-- [缺陷/YGO365] 手动用Duel.SendtoGrave取除超量素材后，仅补发了单体事件Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)，漏掉了配套的全局事件Duel.RaiseEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)。对比ocgcore的operations.cpp:4289与4300，引擎在取除素材时会成对触发单体与全局EVENT_DETACH_MATERIAL；缺少RaiseEvent会导致监听全局去除超量素材事件的效果无法触发。应紧随其后补写Duel.RaiseEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)。
		Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)
		-- 使连锁ev的发动无效；若无效成功且发动该效果的卡仍与原连锁关联，则继续执行破坏。
		if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
			-- 以效果原因破坏被无效发动的卡片eg。
			Duel.Destroy(eg,REASON_EFFECT)
		end
	end
end
