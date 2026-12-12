--リインゼルム・ギガロヴェンドラ
-- 效果：
-- 「龙之骸歌」降临
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：自己·对方回合，把包含这张卡的2张手卡送去墓地才能发动。从卡组把1只炎属性以外的「轮回虫龙」怪兽加入手卡。
-- ②：这张卡仪式召唤的场合或者对方把怪兽特殊召唤的场合才能发动。场上最多2只怪兽回到卡组。
-- ③：自己墓地有这张卡和水属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 注册卡片「轮回虫龙·极巨百足龙」的初始效果：声明卡名记述「龙之骸歌」(84788710)、启用仪式召唤苏生限制，并注册①手卡二速丢弃2张手卡检索1只炎属性以外的「轮回虫龙」怪兽效果、②自身仪式召唤或对方特殊召唤怪兽时场上最多2只怪兽回卡组效果，以及③墓地存在水属性「轮回虫龙」怪兽时回收自身的效果。
function s.initial_effect(c)
	-- 在卡片上记录「龙之骸歌」(84788710) 的卡名记述信息。
	aux.AddCodeList(c,84788710)
	c:EnableReviveLimit()
	-- 「龙之骸歌」降临 这个卡名的①②③的效果1回合各能使用1次。①：自己·对方回合，把包含这张卡的2张手卡送去墓地才能发动。从卡组把1只炎属性以外的「轮回虫龙」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(TIMING_DRAW_PHASE,TIMING_DRAW_PHASE+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.tgcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②③的效果1回合各能使用1次。②：这张卡仪式召唤的场合或者对方把怪兽特殊召唤的场合才能发动。场上最多2只怪兽回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回到卡组"
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.tdcon2)
	c:RegisterEffect(e3)
	-- 这个卡名的①②③的效果1回合各能使用1次。③：自己墓地有这张卡和水属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"加入手卡"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetCondition(s.thcon2)
	e4:SetTarget(s.thtg2)
	e4:SetOperation(s.thop2)
	c:RegisterEffect(e4)
end
-- ①效果的代价过滤函数：检查手卡中的卡片是否可以作为代价送去墓地。
function s.costfilter(c)
	return c:IsAbleToGraveAsCost()
end
-- ①效果的发动代价函数：确认手卡中存在自身以外至少1张可送墓的卡且自身也可作为代价送墓，选择另1张手卡后与自身一同送去墓地。
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动代价检查：确认自己手卡存在至少1张自身以外可作为代价送去墓地的卡，且自身也可以作为代价送去墓地。
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,c) and c:IsAbleToGraveAsCost() end
	-- 向自己发送选择提示，提示选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡选择1张自身以外的可送墓卡片。
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,c)
	g:AddCard(c)
	-- 将选中的手卡与自身一同作为发动代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①效果的检索过滤函数：筛选炎属性以外、卡名含有「轮回虫龙」且可以加入手卡的怪兽。
function s.thfilter(c)
	return not c:IsAttribute(ATTRIBUTE_FIRE) and c:IsSetCard(0x1f3)
		and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的目标检测与信息设置函数：确认自己卡组存在至少1只炎属性以外且可加入手卡的「轮回虫龙」怪兽，并登记将卡组1张卡加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己卡组是否存在至少1只炎属性以外且可加入手卡的「轮回虫龙」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息：将自己卡组1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从自己卡组选择1只炎属性以外的「轮回虫龙」怪兽加入手卡并向对方展示确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示，提示选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只炎属性以外且可加入手卡的「轮回虫龙」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽作为效果加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚才加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果的第一种发动条件函数（自身触发）：检查这张卡是否为仪式召唤出场。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- ②效果的第二种发动条件函数（全场触发）：检查同时特殊召唤的怪兽中是否存在由对方特殊召唤的怪兽（排除自身）。
function s.tdcon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonPlayer,1,e:GetHandler(),1-tp)
end
-- ②效果的目标检测与信息设置函数：确认双方怪兽区域存在至少1只可返回卡组的怪兽，并登记将场上怪兽返回卡组的操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认双方怪兽区域是否存在至少1只可以返回卡组的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 登记操作信息：将双方怪兽区域至少1张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,PLAYER_ALL,LOCATION_MZONE)
end
-- ②效果的处理函数：从双方场上选择1至2只可返回卡组的怪兽，高亮提示后洗回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示，提示选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从双方怪兽区域选择1至2只可以返回卡组的怪兽。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_MZONE,LOCATION_MZONE,1,2,nil)
	if g:GetCount()>0 then
		-- 向双方高亮展示被选定返回卡组的怪兽。
		Duel.HintSelection(g)
		-- 将选中的怪兽洗回持有者的卡组。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ③效果的条件过滤函数：筛选水属性且卡名含有「轮回虫龙」的卡。
function s.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsSetCard(0x1f3)
end
-- ③效果的发动条件函数：检查自己墓地是否存在自身以外的水属性「轮回虫龙」怪兽。
function s.thcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己墓地是否存在至少1张自身以外的水属性「轮回虫龙」卡。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler())
end
-- ③效果的目标检测与信息设置函数：确认这张卡可以加入手卡，并登记将这张卡加入手卡的操作信息。
function s.thtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记操作信息：将这张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ③效果的处理函数：若这张卡仍在当前连锁中保持联系且不受「王家长眠之谷」限制，则将这张卡加入手卡并向对方展示确认。
function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 效果处理时检查这张卡是否仍与当前连锁保持联系，且不受「王家长眠之谷」影响。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将这张卡作为效果加入自己手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家展示确认回到手卡的这张卡。
		Duel.ConfirmCards(1-tp,c)
	end
end
