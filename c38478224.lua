--リインゼルム・ギガロヴェンドラ
-- 效果：
-- 「龙之骸歌」降临
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：自己·对方回合，把包含这张卡的2张手卡送去墓地才能发动。从卡组把1只炎属性以外的「轮回虫龙」怪兽加入手卡。
-- ②：这张卡仪式召唤的场合或者对方把怪兽特殊召唤的场合才能发动。场上最多2只怪兽回到卡组。
-- ③：自己墓地有这张卡和水属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：登记「龙之骸歌」的卡名记述与仪式召唤苏生限制，并注册①②③效果。
function s.initial_effect(c)
	-- 记录这张卡的文本中记载有卡号84788710（「龙之骸歌」）。
	aux.AddCodeList(c,84788710)
	c:EnableReviveLimit()
	-- ①：自己·对方回合，把包含这张卡的2张手卡送去墓地才能发动。从卡组把1只炎属性以外的「轮回虫龙」怪兽加入手卡。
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
	-- ②：这张卡仪式召唤的场合或者对方把怪兽特殊召唤的场合才能发动。场上最多2只怪兽回到卡组。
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
	-- ③：自己墓地有这张卡和水属性「轮回虫龙」怪兽存在的场合才能发动。这张卡加入手卡。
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
-- e1的代价过滤函数：筛选可以作为代价送去墓地的卡。
function s.costfilter(c)
	return c:IsAbleToGraveAsCost()
end
-- e1的发动代价：确认并从手卡选择除这张卡外的1张卡，连同这张卡一起送去墓地。
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动检查：确认手卡中除这张卡外至少有1张可送墓的卡，且这张卡本身也可作为代价送去墓地。
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,c) and c:IsAbleToGraveAsCost() end
	-- 向自己发送选择送去墓地卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己从手卡选择除这张卡外的1张可作为代价送去墓地的卡。
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,c)
	g:AddCard(c)
	-- 将选中的手卡与这张卡共2张送去墓地作为代价。
	Duel.SendtoGrave(g,REASON_COST)
end
-- e1的检索过滤函数：筛选炎属性以外的「轮回虫龙」怪兽且能加入手卡（注：第63行属性判定存在YGO392缺陷）。
function s.thfilter(c)
	-- 筛选非炎属性的「轮回虫龙」卡。【脚本缺陷/YGO392】卡文为「炎属性以外」，但此处使用了not c:IsAttribute(ATTRIBUTE_FIRE)。根据官方FAQ fid=23509，同时持有炎属性与其他属性的多属性怪兽也视作「炎属性以外」；该写法会漏判多属性怪兽（例如被追加了其他属性的炎属性怪兽），应改用c:IsNonAttribute(ATTRIBUTE_FIRE)或c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_FIRE)。
	return not c:IsAttribute(ATTRIBUTE_FIRE) and c:IsSetCard(0x1f3)
		and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- e1的目标函数：确认卡组存在可检索的目标并登记操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己卡组存在至少1只符合条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁将要从自己卡组把1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- e1的处理函数：从卡组选择1只符合条件的怪兽加入手卡并向对方展示。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择加入手卡卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己从卡组选择1只符合条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的怪兽加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- e2的发动条件：确认这张卡是通过仪式召唤出场的。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- e3的发动条件：确认这次特殊召唤的怪兽中包含对方特殊召唤且不为这张卡自身的怪兽。
function s.tdcon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsSummonPlayer,1,e:GetHandler(),1-tp)
end
-- e2/e3的目标函数：确认场上存在可回卡组的怪兽并登记操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认双方怪兽区域存在至少1只可以返回卡组的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 登记当前连锁将要从双方怪兽区域让至少1只怪兽回到卡组的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,PLAYER_ALL,LOCATION_MZONE)
end
-- e2/e3的处理函数：从双方场上选择1~2只怪兽洗回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择返回卡组卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让自己从双方怪兽区域选择1到2只可以返回卡组的怪兽。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_MZONE,LOCATION_MZONE,1,2,nil)
	if g:GetCount()>0 then
		-- 对选中的怪兽播放广义选定提示动画。
		Duel.HintSelection(g)
		-- 以效果原因将选中的怪兽送回卡组并洗牌。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- e4的条件过滤函数：筛选水属性的「轮回虫龙」卡。
function s.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsSetCard(0x1f3)
end
-- e4的发动条件：确认自己墓地存在除这张卡以外的水属性「轮回虫龙」怪兽。
function s.thcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地（除外这张卡本身）是否存在至少1只水属性「轮回虫龙」怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler())
end
-- e4的目标函数：确认这张卡能加入手卡并登记操作信息。
function s.thtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记当前连锁将要把这张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- e4的处理函数：若这张卡仍在连锁关联且不受王家长眠之谷影响，则加入手卡并展示。
function s.thop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与当前连锁关联且能通过王家长眠之谷的墓地效果校验。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 以效果原因将这张卡加入手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的这张卡。
		Duel.ConfirmCards(1-tp,c)
	end
end
