--S－Force オリフィス
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：只要这张卡在怪兽区域存在，自己的「治安战警队」怪兽的正对面的对方怪兽不会成为对方的效果的对象。
-- ②：对方场上的怪兽把效果发动时，从手卡把1张「治安战警队」卡除外才能发动。那只怪兽破坏。
function c95974848.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，自己的「治安战警队」怪兽的正对面的对方怪兽不会成为对方的效果的对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 【缺陷 YGO317】e1 缺少 EFFECT_FLAG_IGNORE_IMMUNE 标志，当前仅设置了 EFFECT_FLAG_SET_AVAILABLE。根据官方 Konami FAQ（cid=15704），「治安战警队 孔口测量员」①是对对方玩家适用的永续效果，即使是不受怪兽效果影响的对方全抗怪兽也不能成为对方的效果的对象；缺少该标志会导致受 EFFECT_IMMUNE_EFFECT 保护的怪兽无法正常适用此取对象抗性。
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,LOCATION_MZONE)
	e1:SetTarget(c95974848.ettg)
	-- 设置取对象抗性的过滤值 aux.tgoval（即 rp==e:GetHandlerPlayer()），使自己「治安战警队」怪兽正对面的对方怪兽不能成为自己（对方怪兽视角的对方）的效果对象。
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：对方场上的怪兽把效果发动时，从手卡把1张「治安战警队」卡除外才能发动。那只怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95974848,0))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,95974848)
	e2:SetCondition(c95974848.descon)
	e2:SetCost(c95974848.descost)
	e2:SetTarget(c95974848.destg)
	e2:SetOperation(c95974848.desop)
	c:RegisterEffect(e2)
end
-- e1 的同纵列关联卡过滤函数：检查同纵列的卡是否为自己场上表侧表示的「治安战警队」怪兽（0x156）。
function c95974848.etfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x156) and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
end
-- e1 的适用范围判断函数：获取对方怪兽 c 所在纵列的其他卡组，若其中存在己方表侧表示的「治安战警队」怪兽，则该对方怪兽适用取对象抗性。
function c95974848.ettg(e,c)
	local cg=c:GetColumnGroup()
	return cg:IsExists(c95974848.etfilter,1,nil,e:GetHandlerPlayer())
end
-- ②效果的发动条件：当对方（rp==1-tp）在怪兽区域发动怪兽效果（re:IsActiveType(TYPE_MONSTER)），且发动该效果的怪兽仍与该效果保持联系时才满足发动条件。
function c95974848.descon(e,tp,eg,ep,ev,re,r,rp)
	return re:GetHandler():IsRelateToEffect(re) and re:GetHandler():IsLocation(LOCATION_MZONE) and re:IsActiveType(TYPE_MONSTER) and rp==1-tp
end
-- ②效果的代价卡过滤函数：支持「治安战警队」手卡除外代价的替代效果（55049722 与 11642993「治安战警队多世界排序」），否则要求手卡中可作为代价除外的「治安战警队」卡。
function c95974848.costfilter(c,e,tp)
	if c:IsHasEffect(55049722,tp) then
		return e:GetHandler():IsSetCard(0x156) and c:IsAbleToRemoveAsCost()
	elseif c:IsHasEffect(11642993,tp) then
		return e:GetHandler():IsSetCard(0x156) and not c:IsCode(11642993)
			and c:IsSetCard(0x156) and c:IsAbleToGraveAsCost()
	elseif c:IsLocation(LOCATION_HAND) then
		return c:IsSetCard(0x156) and c:IsAbleToRemoveAsCost()
	end
end
-- ②效果的代价支付函数：检查手卡/墓地/卡组中是否存在可支付代价（含替代效果）的卡，提示并选择1张；若使用「治安战警队多世界排序」（11642993）则改从卡组送墓，若使用 55049722 则按替代方式除外，否则从手卡表侧除外。
function c95974848.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡、墓地、卡组中是否存在至少1张满足 c95974848.costfilter 条件的代价卡（含可替代除外的卡）。
	if chk==0 then return Duel.IsExistingMatchingCard(c95974848.costfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,nil,e,tp) end
	-- 获取自己手卡、墓地、卡组中所有满足代价过滤条件的卡组 cg，用于判断后续显示哪种选择提示信息。
	local cg=Duel.GetMatchingGroup(c95974848.costfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,nil,e,tp)
	if cg:IsExists(Card.IsHasEffect,1,nil,11642993,tp) then
		-- 若存在受「治安战警队多世界排序」（11642993）影响的替代代价卡，则向玩家发送“请选择要操作的卡”的提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	else
		-- 否则仅需通常除外代价，向玩家发送“请选择要除外的卡”的提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	end
	-- 让玩家从手卡、墓地或卡组中选择1张满足代价过滤条件的卡 tg 作为②效果的发动代价。
	local tg=Duel.SelectMatchingCard(tp,c95974848.costfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil,e,tp)
	local te=tg:GetFirst():IsHasEffect(11642993,tp)
	if te then
		-- 向双方弹出「治安战警队多世界排序」（11642993）的卡片动画提示，表示使用了其替代效果（不入连锁）。
		Duel.Hint(HINT_CARD,0,11642993)
		te:UseCountLimit(tp)
		-- 将选中的「治安战警队」卡以代价兼替代原因（REASON_COST+REASON_REPLACE）送去墓地。
		Duel.SendtoGrave(tg,REASON_COST+REASON_REPLACE)
	else
		local te2=tg:GetFirst():IsHasEffect(55049722,tp)
		if te2 then
			te2:UseCountLimit(tp)
			-- 若使用的是 55049722 的替代效果，则将选中的卡以代价兼替代原因表侧除外。
			Duel.Remove(tg,POS_FACEUP,REASON_COST+REASON_REPLACE)
		else
			-- 若未使用任何替代效果，则按常规方式将手卡的「治安战警队」卡以代价原因表侧除外。
			Duel.Remove(tg,POS_FACEUP,REASON_COST)
		end
	end
end
-- ②效果的发动检查与信息登记函数：直接允许发动（无额外对象选择），并登记破坏对方发动效果怪兽 eg 的操作信息。
function c95974848.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁的破坏操作信息（CATEGORY_DESTROY），目标为发动效果的对方怪兽 eg（数量1）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
end
-- ②效果的处理函数：检查对方发动效果的怪兽是否仍与那个连锁效果 re 有联系，若是则将其破坏。
function c95974848.desop(e,tp,eg,ep,ev,re,r,rp)
	if re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因破坏发动效果的对方怪兽 eg。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
