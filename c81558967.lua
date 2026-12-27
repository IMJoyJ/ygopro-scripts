--ワルキューレ・フィアット
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。把这张卡以外的自己场上的「女武神」怪兽数量的卡从自己卡组上面翻开。那之中有通常魔法·通常陷阱卡的场合，选那之内的1张加入手卡，剩下的卡全部送去墓地。没有的场合，翻开的卡全部回到卡组。
-- ②：这张卡被战斗破坏送去墓地时才能发动。从卡组把1只「女武神」怪兽特殊召唤。
function c81558967.initial_effect(c)
	-- ①：自己主要阶段才能发动。把这张卡以外的自己场上的「女武神」怪兽数量的卡从自己卡组上面翻开。那之中有通常魔法·通常陷阱卡的场合，选那之内的1张加入手卡，剩下的卡全部送去墓地。没有的场合，翻开的卡全部回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(81558967,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,81558967)
	e1:SetTarget(c81558967.target)
	e1:SetOperation(c81558967.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡被战斗破坏送去墓地时才能发动。从卡组把1只「女武神」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(81558967,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetCountLimit(1,81558968)
	e2:SetCondition(c81558967.spcon)
	e2:SetTarget(c81558967.sptg)
	e2:SetOperation(c81558967.spop)
	c:RegisterEffect(e2)
end
-- 计数筛选：自己场上表侧表示的「女武神」（0x122）怪兽。
function c81558967.ctfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x122)
end
-- ①效果发动条件检查：统计除自身外己方场上表侧「女武神」数量ct，确认ct>0、己方卡组张数不少于ct且最上方ct张卡中至少有1张能加入手卡，并登记加入手卡的操作信息。
function c81558967.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 统计自己主要怪兽区中除本卡自身外表侧表示的「女武神」怪兽数量ct（发动前chk==0阶段直接排除e:GetHandler()）。
		local ct=Duel.GetMatchingGroupCount(c81558967.ctfilter,tp,LOCATION_MZONE,0,e:GetHandler())
		-- 若其他「女武神」怪兽数量为0，或己方卡组剩余张数少于ct，则不能发动。
		if ct==0 or Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<ct then return false end
		-- 获取己方卡组最上方的ct张卡。
		local g=Duel.GetDecktopGroup(tp,ct)
		return g:FilterCount(Card.IsAbleToHand,nil)>0
	end
	-- 设置当前连锁的操作信息：类型为加入手卡（CATEGORY_TOHAND），数量为1，位置为己方卡组。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_DECK)
end
-- 加手卡筛选：卡类型为纯通常魔法（TYPE_SPELL）或纯通常陷阱（TYPE_TRAP）。
function c81558967.thfilter(c)
	return c:GetType()==TYPE_SPELL or c:GetType()==TYPE_TRAP
end
-- ①效果处理：按除本卡外己方场上表侧「女武神」数量翻开卡组上方卡片；有通常魔法/陷阱则选1张加入手卡（不能加手则规则送墓），其余以翻开效果送墓；没有则洗切卡组。注：第43行排除自身未用aux.ExceptThisCard(e)存在缺陷。
function c81558967.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO345】在效果处理阶段调用Duel.GetMatchingGroupCount统计己方场上「女武神」怪兽时直接传入e:GetHandler()排除自身，未校验IsRelateToEffect(e)。若本卡在连锁中被离场又被重新特殊召唤回场，按OCG规则应视为另一张卡并被计入“这张卡以外的「女武神」怪兽”数量；此处却会错误地仍排除自身导致翻开数量少1。应改为 aux.ExceptThisCard(e)。
	local ct=Duel.GetMatchingGroupCount(c81558967.ctfilter,tp,LOCATION_MZONE,0,e:GetHandler())
	if ct==0 then return end
	-- 获取己方卡组最上方的ct张卡。
	local g=Duel.GetDecktopGroup(tp,ct)
	-- 向双方确认（翻开）己方卡组最上方的ct张卡。
	Duel.ConfirmDecktop(tp,ct)
	local tg=g:Filter(c81558967.thfilter,nil)
	if tg:GetCount()>0 then
		-- 临时禁用洗卡检测，防止后续将卡片加入手卡后自动提前洗切卡组影响剩余翻开卡送墓。
		Duel.DisableShuffleCheck()
		-- 向己方玩家发送选择提示信息：“请选择要加入手牌的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local tc=tg:Select(tp,1,1,nil):GetFirst()
		if tc:IsAbleToHand() then
			-- 将选中的通常魔法或通常陷阱卡以效果加入手卡。
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方玩家展示加入手卡的那张卡。
			Duel.ConfirmCards(1-tp,tc)
			-- 洗切己方手卡并重置手卡洗卡检测状态。
			Duel.ShuffleHand(tp)
		else
			-- 若选中的卡因效果等无法加入手卡，则按规则（REASON_RULE）送去墓地。
			Duel.SendtoGrave(tc,REASON_RULE)
		end
		g:RemoveCard(tc)
		-- 将翻开卡片中除选中的那张以外的其余卡片以效果+翻开（REASON_EFFECT+REASON_REVEAL）送去墓地。
		Duel.SendtoGrave(g,REASON_EFFECT+REASON_REVEAL)
	else
		-- 若翻开的卡中没有通常魔法或通常陷阱卡，则将翻开的卡全部返回并洗切己方卡组。
		Duel.ShuffleDeck(tp)
	end
end
-- ②效果特殊召唤怪兽筛选：「女武神」（0x122）怪兽且可以被本效果正常特殊召唤。
function c81558967.spfilter(c,e,tp)
	return c:IsSetCard(0x122) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动条件：被战斗破坏后本卡当前位于墓地。
function c81558967.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE)
end
-- ②效果发动检查：确认自己主要怪兽区有空位且卡组至少存在1只可特殊召唤的「女武神」怪兽。
function c81558967.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方卡组中是否存在至少1只满足spfilter条件的「女武神」怪兽。
		and Duel.IsExistingMatchingCard(c81558967.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：类型为特殊召唤（CATEGORY_SPECIAL_SUMMON），数量为1，持有者为自己，位置为己方卡组。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：若主要怪兽区仍有空位，从己方卡组选择1只「女武神」怪兽表侧特殊召唤到自己场上。
function c81558967.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时复检自己主要怪兽区是否仍有空位，没有则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方玩家发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方从卡组选择1只满足spfilter条件的「女武神」怪兽。
	local g=Duel.SelectMatchingCard(tp,c81558967.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「女武神」怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
