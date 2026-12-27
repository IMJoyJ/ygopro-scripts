--苦渋の選択
-- 效果：
-- 从卡组选择5张卡给对方看。对方从这些卡中选择1张。对方选择的卡加入自己手卡，其他的卡丢弃去墓地。
function c74191942.initial_effect(c)
	-- 从卡组选择5张卡给对方看。对方从这些卡中选择1张。对方选择的卡加入自己手卡，其他的卡丢弃去墓地。[真实脚本缺陷/YGO402] e1的SetCategory仅设了CATEGORY_TOHAND+CATEGORY_SEARCH，漏写了CATEGORY_TOGRAVE（且target未设对应的CATEGORY_TOGRAVE操作信息），而activate第29行明确执行Duel.SendtoGrave送其余卡去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c74191942.target)
	e1:SetOperation(c74191942.activate)
	c:RegisterEffect(e1)
end
-- 定义发动时的target函数：检查能否从卡组丢弃1张卡且卡组至少有5张可加入手卡的卡，并设置检索操作信息。
function c74191942.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否可以从卡组把1张卡送去墓地。
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1)
		-- 检查自己卡组中是否存在至少5张可以加入手卡的卡。
		and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_DECK,0,5,nil) end
	-- 设置操作信息：预计从自己卡组把1张卡加入手卡（注：此处未同时设置其余4张卡的CATEGORY_TOGRAVE操作信息）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义发动后的处理函数：从卡组选5张给对方确认，由对方选1张加入自己手卡（不再次确认），其余4张送去墓地。
function c74191942.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己是否可以从卡组将卡送去墓地，不行则不处理。
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 向自己发送选择提示：请选择5张卡。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(74191942,0))  --"请选择５张卡"
	-- 从自己卡组选择5张可以加入手卡的卡放入卡片组g。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_DECK,0,5,5,nil)
	if g:GetCount()<5 then return end
	-- 将选出的5张卡展示给对方确认。
	Duel.ConfirmCards(1-tp,g)
	-- 向对方发送选择提示：请选择要加入对方手卡的卡。
	Duel.Hint(HINT_SELECTMSG,1-tp,aux.Stringid(74191942,1))  --"请选择要加入对方手牌的卡"
	local sg=g:Select(1-tp,1,1,nil)
	sg:GetFirst():SetStatus(STATUS_TO_HAND_WITHOUT_CONFIRM,true)
	-- 将对方选出的那1张卡sg以效果原因加入持有者（自己）手卡。
	Duel.SendtoHand(sg,nil,REASON_EFFECT)
	g:Sub(sg)
	-- [真实脚本缺陷/YGO402] 本行以效果原因将剩余的4张卡从卡组送去墓地，但e1的SetCategory（第6行）仅包含CATEGORY_TOHAND+CATEGORY_SEARCH，漏写了CATEGORY_TOGRAVE（影响依赖CATEGORY_TOGRAVE分类检测的效果判定，如灰流丽类或王家之谷类/AI逻辑）。应补为CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE并补齐SetOperationInfo(0,CATEGORY_TOGRAVE,nil,4,tp,LOCATION_DECK)。
	Duel.SendtoGrave(g,REASON_EFFECT)
end
