--ナチュル・マロン
-- 效果：
-- 这张卡召唤成功时，可以从自己卡组把1只名字带有「自然」的怪兽送去墓地。此外，1回合1次，可以选择自己墓地存在的2只名字带有「自然」的怪兽回到卡组，从自己卡组抽1张卡。
function c24694698.initial_effect(c)
	-- 这张卡召唤成功时，可以从自己卡组把1只名字带有「自然」的怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(24694698,0))  --"送去墓地"
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c24694698.target)
	e1:SetOperation(c24694698.operation)
	c:RegisterEffect(e1)
	-- 此外，1回合1次，可以选择自己墓地存在的2只名字带有「自然」的怪兽回到卡组，从自己卡组抽1张卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(24694698,1))  --"抽卡"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c24694698.drtg)
	e2:SetOperation(c24694698.drop)
	c:RegisterEffect(e2)
end
-- ①效果的过滤函数：筛选卡名含「自然」且可送去墓地的怪兽
function c24694698.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x2a) and c:IsAbleToGrave()
end
-- ①效果的发动条件与操作信息设置函数
function c24694698.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己卡组是否存在可送去墓地的「自然」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c24694698.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息：从自己卡组把1只怪兽送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ①效果的结算函数：从卡组选1只「自然」怪兽送去墓地
function c24694698.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家提示选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组选择1只满足条件的「自然」怪兽
	local g=Duel.SelectMatchingCard(tp,c24694698.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果理由送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- ②效果的过滤函数：筛选卡名含「自然」且可返回卡组的怪兽
function c24694698.filter(c)
	return c:IsSetCard(0x2a) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- ②效果的取对象与操作信息设置函数
function c24694698.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c24694698.filter(chkc) end
	-- 发动前检查自己墓地是否存在至少2只可返回卡组的「自然」怪兽，且发动玩家能抽1张卡
	if chk==0 then return Duel.IsExistingTarget(c24694698.filter,tp,LOCATION_GRAVE,0,2,nil) and Duel.IsPlayerCanDraw(tp,1) end
	-- 向发动玩家提示选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己墓地选择2只满足条件的「自然」怪兽作为对象
	local g=Duel.SelectTarget(tp,c24694698.filter,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 登记操作信息：将选中的2只对象怪兽返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,2,0,0)
	-- 登记操作信息：发动玩家抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的结算函数：将2只对象怪兽洗回卡组后抽1张卡（存在YGO402缺陷）
function c24694698.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁选择的全部对象卡片组
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not tg or tg:FilterCount(Card.IsRelateToEffect,nil,e)~=2 then return end
	-- 【脚本缺陷/YGO402】e2的Operation调用Duel.SendtoDeck将2只怪兽返回卡组（drtg也已SetOperationInfo登记CATEGORY_TODECK），但e2:SetCategory仅设置了CATEGORY_DRAW，遗漏了CATEGORY_TODECK，可能导致依赖IsHasCategory(CATEGORY_TODECK)的效果判定异常
	Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 获取刚才实际被操作移动的卡片组
	local g=Duel.GetOperatedGroup()
	-- 若实际有卡片返回了主卡组，则手动洗切发动玩家的卡组
	if g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then Duel.ShuffleDeck(tp) end
	local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_EXTRA)
	if ct==2 then
		-- 中断效果处理，使返回卡组与后续抽卡视为不同时处理
		Duel.BreakEffect()
		-- 让发动玩家以效果理由从卡组抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
