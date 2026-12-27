--原初のスープ
-- 效果：
-- 1回合1次，自己的主要阶段时才能发动。让手卡最多2只名字带有「进化龙」的怪兽回到卡组洗切，并从卡组抽出回去数量的卡。「原初之液」在自己场上只能有1张表侧表示存在。
function c78933589.initial_effect(c)
	c:SetUniqueOnField(1,0,78933589)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 【缺陷提示】对应效果原文：1回合1次，自己的主要阶段时才能发动。让手卡最多2只名字带有「进化龙」的怪兽回到卡组洗切，并从卡组抽出回去数量的卡。注意第12行误将e2的描述设到了已注册的e1上。
	local e2=Effect.CreateEffect(c)
	-- 【真实缺陷/YGO324】复制粘贴漏改变量名：e1已于第10行注册完成，此处应为e2:SetDescription(aux.Stringid(78933589,0))。误设导致起动效果e2缺少“手牌交换”描述提示，而卡片发动效果e1被错误加上该描述。
	e1:SetDescription(aux.Stringid(78933589,0))  --"手牌交换"
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c78933589.target)
	e2:SetOperation(c78933589.activate)
	c:RegisterEffect(e2)
end
-- 过滤条件：字段为0x604e（进化龙）且可以返回卡组的卡（注：卡文限定「怪兽」，此处未额外检查IsType(TYPE_MONSTER)）。
function c78933589.filter(c)
	return c:IsSetCard(0x604e) and c:IsAbleToDeck()
end
-- 起动效果target函数：检查发动条件并设置操作信息。
function c78933589.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家当前是否至少能用效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 并且检查发动玩家手卡是否存在至少1张满足filter的卡。
		and Duel.IsExistingMatchingCard(c78933589.filter,tp,LOCATION_HAND,0,1,nil) end
	-- 设置操作信息：预计从自己手卡把至少1张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
	-- 设置操作信息：预计自己从卡组抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理函数（activate）：确认本卡仍与效果有联系且自己能抽卡，按卡组剩余数量限制上限后从手卡选择1~2张「进化龙」回卡组洗切，中断效果后抽出相同数量的卡。
function c78933589.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若本卡已不再与效果有联系，或自己当前不能抽卡，则直接结束处理。
	if not e:GetHandler():IsRelateToEffect(e) or not Duel.IsPlayerCanDraw(tp) then return end
	-- 获取自己卡组剩余卡片数量ct，用于限制最多能回卡组并抽卡的数量。
	local ct=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
	if ct==0 then return end
	if ct>2 then ct=2 end
	-- 向发动玩家提示选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从自己手卡选择1~ct张（ct不超过2）满足filter的卡。
	local g=Duel.SelectMatchingCard(tp,c78933589.filter,tp,LOCATION_HAND,0,1,ct,nil)
	if g:GetCount()>0 then
		-- 将选中的手卡g给对方确认。
		Duel.ConfirmCards(1-tp,g)
		-- 将g返回持有者卡组并标记洗切。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		-- 手动洗切自己的卡组。
		Duel.ShuffleDeck(tp)
		-- 中断当前效果，使之后的抽卡视为与回卡组不同时处理。
		Duel.BreakEffect()
		-- 按返回卡组的卡片数量g:GetCount()让发动玩家抽卡。
		Duel.Draw(tp,g:GetCount(),REASON_EFFECT)
	end
end
