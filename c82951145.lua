--太陽神の詩詠者－ヘルポエマー
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：从手卡丢弃1张其他卡才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡特殊召唤的场合才能发动。从卡组把「太阳神的诗咏者-地狱诗人」以外的1张「太阳神」卡加入手卡。自己基本分比对方少2000以上的场合，可以再把对方手卡随机1张丢弃。
-- ③：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：登记关联卡「不死的太阳神」，注册①的手卡特殊召唤起动效果、②的特召成功检索并可丢弃对方手卡的诱发效果、③的结束阶段墓地回收效果，以及记录「不死的太阳神」送去墓地的全局监听效果。
function s.initial_effect(c)
	-- 为这张卡登记关联卡片密码，标明效果文本中记述了「不死的太阳神」。
	aux.AddCodeList(c,58406693)
	-- 这个卡名的①②③的效果1回合各能使用1次。①：从手卡丢弃1张其他卡才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②③的效果1回合各能使用1次。②：这张卡特殊召唤的场合才能发动。从卡组把「太阳神的诗咏者-地狱诗人」以外的1张「太阳神」卡加入手卡。自己基本分比对方少2000以上的场合，可以再把对方手卡随机1张丢弃。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索效果"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_HANDES_OPPO)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- 这个卡名的①②③的效果1回合各能使用1次。③：这个回合有「不死的太阳神」被送去自己墓地的场合，结束阶段才能发动。墓地的这张卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"回到手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.thcon)
	e3:SetTarget(s.thtg2)
	e3:SetOperation(s.thop2)
	c:RegisterEffect(e3)
	if not s.global_check then
		s.global_check=true
		-- ③：这个回合有「不死的太阳神」被送去自己墓地的场合
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_TO_GRAVE)
		ge1:SetOperation(s.checkop)
		-- 将全局监听效果注册到决斗中，全程监测双方卡片送去墓地的事件。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 过滤条件函数：判断被送去墓地的卡片c是否为玩家tp控制的「不死的太阳神」。
function s.checkfilter(c,tp)
	return c:IsCode(58406693) and c:IsControler(tp)
end
-- 全局监听处理函数：检查送去墓地的卡片组，若某位玩家的「不死的太阳神」被送去其墓地，则为该玩家记录本回合有效标识。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		-- 检查送去墓地的卡片组中是否存在玩家p的「不死的太阳神」，若有则为其注册持续至本回合结束阶段的标识效果。
		if eg:IsExists(s.checkfilter,1,nil,p) then Duel.RegisterFlagEffect(p,id,RESET_PHASE+PHASE_END,0,1) end
	end
end
-- ①效果的发动代价函数：确认己方手卡存在自身以外可丢弃的卡，并丢弃其中1张作为代价。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方手卡存在至少1张自身以外可以丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让己方玩家选择手卡中自身以外的1张卡作为发动代价丢弃。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
-- ①效果的目标检查前半部分：检查己方主要怪兽区有空位且自身可以从手卡特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方主要怪兽区域至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置连锁操作信息：预计将手卡中的自身特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：确认自身仍与当前连锁相关联后，将其从手卡表侧表示特殊召唤到己方场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将手卡中的自身以表侧表示特殊召唤到己方场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤条件函数：判断卡组中的卡是否为「太阳神的诗咏者-地狱诗人」以外且可加入手卡的「太阳神」卡。
function s.thfilter(c)
	return not c:IsCode(id) and c:IsSetCard(0x1ef) and c:IsAbleToHand()
end
-- ②效果的目标函数：检查卡组是否存在可检索的其他「太阳神」卡，并设置从卡组加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方卡组存在至少1张「太阳神的诗咏者-地狱诗人」以外的可检索「太阳神」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从己方卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从卡组把1张其他「太阳神」卡加入手卡并展示，若己方LP比对方少2000以上且对方有可丢弃的手卡，可选择随机丢弃对方1张手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择提示信息，提示选择要加入手卡的「太阳神」卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让己方玩家从卡组选择1张「太阳神的诗咏者-地狱诗人」以外且可加入手卡的「太阳神」卡。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选出的「太阳神」卡以效果加入己方手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示通过效果检索加入手卡的卡片。
		Duel.ConfirmCards(1-tp,g)
		if g:IsExists(Card.IsLocation,1,nil,LOCATION_HAND)
			-- 判断己方当前基本分是否比对方玩家少2000点以上。
			and (Duel.GetLP(tp)+2000)<=Duel.GetLP(1-tp)
			-- 检查对方手卡中是否存在至少1张可因效果被丢弃的卡。
			and Duel.GetMatchingGroupCount(Card.IsDiscardable,tp,0,LOCATION_HAND,nil,REASON_EFFECT)>0
			-- 询问己方玩家是否适用后续效果把对方手卡随机1张丢弃。
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否丢弃对方手卡？"
			-- 中断当前效果处理，使检索加入手卡与之后的丢弃对方手卡视为不同时处理。
			Duel.BreakEffect()
			-- 获取对方手卡中所有可因效果被丢弃的卡片组。
			local dg=Duel.GetMatchingGroup(Card.IsDiscardable,tp,0,LOCATION_HAND,nil,REASON_EFFECT)
			local sg=dg:RandomSelect(1-tp,1)
			-- 将随机选出的1张对方手卡作为效果丢弃送去墓地。
			Duel.SendtoGrave(sg,REASON_DISCARD+REASON_EFFECT)
		end
	end
end
-- ③效果的发动条件函数：检查己方本回合是否存在「不死的太阳神」被送去自己墓地的标识。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查己方是否拥有本卡的回合标识效果，以确认本回合曾有「不死的太阳神」送去己方墓地。
	return Duel.GetFlagEffect(tp,id)~=0
end
-- ③效果的目标函数：检查墓地的自身能否加入手卡，并设置返回手卡的操作信息。
function s.thtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置连锁操作信息：预计将墓地中的自身加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ③效果的处理函数：确认墓地的自身仍与连锁相关联且不受「王家长眠之谷」无效影响后，将其加入手卡。
function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与当前连锁相关联，且通过了墓地防「王家长眠之谷」影响的校验。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将墓地中的自身以效果加入原本持有者的手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
