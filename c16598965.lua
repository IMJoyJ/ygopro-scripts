--聖邪のステンドグラス
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上的效果怪兽的种族的以下效果各能适用。
-- ●天使族：自己抽3张。那之后，选2张手卡用喜欢的顺序回到卡组下面。
-- ●恶魔族：对方抽1张。那之后，对方把手卡随机1张丢弃。并且对方在有手卡的场合再选1张丢弃。
function c16598965.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上的效果怪兽的种族的以下效果各能适用。●天使族：自己抽3张。那之后，选2张手卡用喜欢的顺序回到卡组下面。●恶魔族：对方抽1张。那之后，对方把手卡随机1张丢弃。并且对方在有手卡的场合再选1张丢弃。[脚本缺陷 YGO263] 第13行SetCountLimit缺少+EFFECT_COUNT_CODE_OATH
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(16598965,0))  --"选择效果适用"
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK+CATEGORY_HANDES_OPPO)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	-- [真实脚本缺陷 YGO263] 卡文明文「这个卡名的卡在1回合只能发动1张」（卡片发动次数限制），但此处仅写e1:SetCountLimit(1,16598965)而缺少+EFFECT_COUNT_CODE_OATH；实际影响：若这张卡的发动被《神之宣告》等无效，仍会错误计入本回合已发动次数，导致无法发动第2张同名卡；正确思路：改为e1:SetCountLimit(1,16598965+EFFECT_COUNT_CODE_OATH)
	e1:SetCountLimit(1,16598965)
	e1:SetTarget(c16598965.target)
	e1:SetOperation(c16598965.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选场上表侧表示、属于指定种族（天使族或恶魔族）的效果怪兽
function c16598965.filter(c,race)
	return c:IsRace(race) and c:IsType(TYPE_EFFECT) and c:IsFaceup()
end
-- 发动目标函数：判定自己场上是否存在可适用天使族或恶魔族分支效果的条件，至少满足其一即可发动
function c16598965.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 判定自己场上是否有表侧表示天使族效果怪兽且自己能够抽3张卡
	local f1=Duel.IsExistingMatchingCard(c16598965.filter,tp,LOCATION_MZONE,0,1,nil,RACE_FAIRY) and Duel.IsPlayerCanDraw(tp,3)
	-- 判定自己场上是否有表侧表示恶魔族效果怪兽且对方能够抽1张卡
	local f2=Duel.IsExistingMatchingCard(c16598965.filter,tp,LOCATION_MZONE,0,1,nil,RACE_FIEND) and Duel.IsPlayerCanDraw(1-tp,1)
	if chk==0 then return f1 or f2 end
end
-- 效果处理函数：根据自己场上存在的种族效果怪兽，依次询问/适用天使族抽3回2与恶魔族让对方抽1随机弃1再选1弃置的效果
function c16598965.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新判定是否满足天使族分支条件（场上有天使族效果怪兽且自己可抽3张）
	local f1=Duel.IsExistingMatchingCard(c16598965.filter,tp,LOCATION_MZONE,0,1,nil,RACE_FAIRY) and Duel.IsPlayerCanDraw(tp,3)
	-- 处理时重新判定是否满足恶魔族分支条件（场上有恶魔族效果怪兽且对方可抽1张）
	local f2=Duel.IsExistingMatchingCard(c16598965.filter,tp,LOCATION_MZONE,0,1,nil,RACE_FIEND) and Duel.IsPlayerCanDraw(1-tp,1)
	local res=false
	-- 若满足天使族条件（且不满足恶魔族条件或玩家选择适用天使族效果），则让自己抽3张卡并判断是否成功抽到3张
	if f1 and (not f2 or Duel.SelectYesNo(tp,aux.Stringid(16598965,1))) and Duel.Draw(tp,3,REASON_EFFECT)==3 then  --"是否让自己抽卡？"
		res=true
		-- 获取自己手卡中所有能够返回卡组的卡
		local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_HAND,0,nil)
		if g:GetCount()<2 then return end
		-- 洗切自己的手卡（重置手卡顺序及洗卡状态）
		Duel.ShuffleHand(tp)
		-- 中断当前效果处理（使抽卡与回卡组视为不同时处理）
		Duel.BreakEffect()
		-- 向自己发送“请选择要返回卡组的卡”的选择提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=g:Select(tp,2,2,nil)
		-- 将选出的2张手卡按自己喜欢的顺序放到自己卡组最下面
		aux.PlaceCardsOnDeckBottom(tp,sg)
	end
	-- 若满足恶魔族条件（且未适用天使族效果或玩家选择继续适用恶魔族效果），则让对方抽1张卡并判断是否成功抽到1张
	if f2 and (not res or Duel.SelectYesNo(tp,aux.Stringid(16598965,2))) and Duel.Draw(1-tp,1,REASON_EFFECT)==1 then  --"是否让对方丢弃手卡？"
		-- 洗切对方的手卡
		Duel.ShuffleHand(1-tp)
		-- 中断当前效果处理（使对方抽卡与弃牌视为不同时处理）
		Duel.BreakEffect()
		-- 获取对方当前所有手卡的卡片组
		local g=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
		if #g==0 then return end
		local sg=g:RandomSelect(1-tp,1)
		-- 将随机选出的1张对方手卡因效果丢弃（送去墓地）
		Duel.SendtoGrave(sg,REASON_DISCARD+REASON_EFFECT)
		-- 再次获取对方剩余手卡的卡片组，用于检查是否还有手卡
		local g1=Duel.GetFieldGroup(1-tp,LOCATION_HAND,0)
		if #g1==0 then return end
		-- 中断当前效果处理（使随机丢弃与自选丢弃视为不同时处理）
		Duel.BreakEffect()
		-- 若对方仍有手卡，让对方再自选1张手卡因效果丢弃
		Duel.DiscardHand(1-tp,aux.TRUE,1,1,REASON_EFFECT+REASON_DISCARD)
	end
end
