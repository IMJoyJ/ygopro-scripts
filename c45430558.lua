--太陽神の殺戮機－ギル・ガース
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：这张卡在手卡存在，自己场上有「太阳神」卡存在的场合才能发动。这张卡特殊召唤。
-- ②：把这张卡解放，以这张卡以外的自己或对方的墓地1张卡为对象才能发动。从卡组把1张「太阳神」卡送去墓地，作为对象的卡回到卡组最下面。
-- ③：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡牌效果：记述「不死的太阳神」，注册①从手卡特殊召唤、②解放自身堆墓「太阳神」卡并使墓地1张卡回卡组底、③结束阶段墓地回手的效果，并注册全局送墓监听效果。
function s.initial_effect(c)
	-- 将「不死的太阳神」记录为这张卡效果文本中所记述的卡名。
	aux.AddCodeList(c,58406693)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡在手卡存在，自己场上有「太阳神」卡存在的场合才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：把这张卡解放，以这张卡以外的自己或对方的墓地1张卡为对象才能发动。从卡组把1张「太阳神」卡送去墓地，作为对象的卡回到卡组最下面。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回到卡组"
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.tdcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"回到手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg)
	e3:SetOperation(s.thop)
	c:RegisterEffect(e3)
	if not s.global_check then
		s.global_check=true
		-- 这个回合有「不死的太阳神」被送去自己墓地的场合
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_GRAVE)
		ge1:SetOperation(s.checkop)
		-- 向双方玩家注册全局持续监听效果，用于整场决斗追踪「不死的太阳神」被送去墓地的事件。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 过滤被送去墓地的卡：检查该卡是否为「不死的太阳神」且控制者（当前所在墓地的玩家）为指定玩家。
function s.checkfilter(c,tp)
	return c:IsCode(58406693) and c:IsControler(tp)
end
-- 全局送墓监听的处理函数：每当有卡送去墓地时，分别检查双方墓地是否有「不死的太阳神」送入，若有则为对应玩家注册持续至结束阶段的标识。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		-- 若本次送墓的卡片组中存在玩家p的「不死的太阳神」，则为玩家p注册持续到结束阶段重置的本卡标识效果。
		if eg:IsExists(s.checkfilter,1,nil,p) then Duel.RegisterFlagEffect(p,id,RESET_PHASE+PHASE_END,0,1) end
	end
end
-- 过滤条件：检查是否为表侧表示的「太阳神」卡。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1ef)
end
-- ①效果的发动条件函数：检查自己场上是否存在表侧表示的「太阳神」卡。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在至少1张表侧表示的「太阳神」卡。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- ①效果的目标检查函数：检查己方怪兽区域有空位且手卡的这张卡可以特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 在确认是否可发动时，检查己方怪兽区域是否至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记①效果的操作信息：将自身1只怪兽特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：若自身仍与当前连锁关联，则从手卡特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将自身以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的发动代价函数：检查这张卡是否可以解放，并将自身作为发动代价解放。
function s.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将怪兽区域的这张卡作为发动代价解放。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 过滤②效果要送去墓地的卡：必须是「太阳神」卡且可以送去墓地。
function s.tgfilter(c)
	return c:IsSetCard(0x1ef) and c:IsAbleToGrave()
end
-- ②效果的取对象及发动检查函数：检查双方墓地存在这张卡以外可回卡组的卡且己方卡组存在可送墓的「太阳神」卡，选择墓地1张卡为对象并登记操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc~=e:GetHandler() and chkc:IsLocation(LOCATION_GRAVE) and chkc:IsAbleToDeck() end
	-- 在确认是否可发动时，检查双方墓地存在至少1张这张卡以外可返回卡组的卡，且己方卡组存在至少1张可送去墓地的「太阳神」卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToDeck,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,e:GetHandler()) and Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向自己发送选择提示，指示玩家选择墓地中要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己或对方的墓地选择这张卡以外的1张可返回卡组的卡作为此连锁的对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,e:GetHandler())
	-- 登记②效果的操作信息：将选中的对象卡1张返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	-- 登记②效果的操作信息：预计从自己卡组把1张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：先从己方卡组选1张「太阳神」卡送去墓地，确认其实际送入墓地且对象卡仍与连锁关联并受王家长眠之谷允许后，将对象卡放回卡组最下面。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的那1张墓地对象卡。
	local tc=Duel.GetFirstTarget()
	-- 向自己发送选择提示，指示玩家选择要从卡组送去墓地的「太阳神」卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己在己方卡组中选择1张可送去墓地的「太阳神」卡。
	local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选中的「太阳神」卡以效果送去墓地，并判断是否成功送墓。
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)~=0
		and g:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE)
		-- 确认对象卡仍与连锁关联，且不受王家长眠之谷影响而允许被移出墓地。
		and tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 以效果将对象卡返回持有者卡组的最下面。
		Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
end
-- ③效果的发动条件函数：检查本回合自己是否曾有「不死的太阳神」被送去自己墓地的标识。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查己方玩家的本卡标识效果数量是否不为0（即本回合有「不死的太阳神」被送去自己墓地）。
	return Duel.GetFlagEffect(tp,id)~=0
end
-- ③效果的目标检查函数：检查墓地的这张卡能否加入手卡，并登记加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记③效果的操作信息：将自身的1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ③效果的处理函数：确认自身仍与连锁关联且不受王家长眠之谷限制后，将墓地的自身加入持有者手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍在墓地与当前连锁关联，且不受王家长眠之谷影响而允许离开墓地。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 以效果将墓地的自身加入持有者手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
