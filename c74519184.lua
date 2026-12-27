--手札断殺
-- 效果：
-- ①：双方玩家把2张手卡送去墓地。那之后，各自从卡组抽2张。
function c74519184.initial_effect(c)
	-- ①：双方玩家把2张手卡送去墓地。那之后，各自从卡组抽2张。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c74519184.target)
	e1:SetOperation(c74519184.activate)
	c:RegisterEffect(e1)
end
-- ①效果的对象/信息函数：检查双方各有至少2张手卡（扣除发动时在手卡的这张卡）且各自可以抽2张卡，并设置抽卡操作信息
function c74519184.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己当前的手卡数量
		local h1=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
		if e:GetHandler():IsLocation(LOCATION_HAND) then h1=h1-1 end
		-- 获取对方当前的手卡数量
		local h2=Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)
		-- 检查双方手卡均不少于2张，且双方玩家都能以效果抽2张卡
		return h1>1 and h2>1 and Duel.IsPlayerCanDraw(tp,2) and Duel.IsPlayerCanDraw(1-tp,2)
	end
	-- 设置本次连锁双方各抽2张卡的操作信息（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,2)
end
-- ①效果处理函数：若双方手卡仍各有至少2张，则按回合玩家先选并展示、对方后选的顺序各自把2张手卡送墓，若至少有1张进入墓地则各自从卡组抽2张
function c74519184.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 再次获取自己当前的手卡数量
	local h1=Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)
	-- 再次获取对方当前的手卡数量
	local h2=Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)
	if h1<2 or h2<2 then return end
	-- 获取当前的回合玩家作为先选择手卡送墓的一方
	local turnp=Duel.GetTurnPlayer()
	-- 提示回合玩家选择要送去墓地的手卡
	Duel.Hint(HINT_SELECTMSG,turnp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让回合玩家从自己手卡中选择2张卡
	local g1=Duel.SelectMatchingCard(turnp,aux.TRUE,turnp,LOCATION_HAND,0,2,2,nil)
	-- 向非回合玩家展示回合玩家所选的2张卡以供确认
	Duel.ConfirmCards(1-turnp,g1)
	-- 提示非回合玩家选择要送去墓地的手卡
	Duel.Hint(HINT_SELECTMSG,1-turnp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让非回合玩家从自己手卡中选择2张卡
	local g2=Duel.SelectMatchingCard(1-turnp,aux.TRUE,1-turnp,LOCATION_HAND,0,2,2,nil)
	g1:Merge(g2)
	-- 将双方选中的手卡合并后以效果送去墓地【静态诊断YGO402真实缺陷：卡文必处理双方把2张手卡送去墓地，但e1注册时仅设置了SetCategory(CATEGORY_DRAW)，漏写了CATEGORY_TOGRAVE（且target中也未设对应的送墓操作信息），会导致依赖GetCategory检测送墓效果的卡片或AI无法识别本卡包含送墓效果，应在e1补上CATEGORY_TOGRAVE+CATEGORY_DRAW】
	Duel.SendtoGrave(g1,REASON_EFFECT)
	-- 获取刚刚送墓操作实际处理的卡片组
	local og=Duel.GetOperatedGroup()
	if og:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE) then
		-- 中断当前效果处理（使送墓与之后的抽卡视为不同时处理）
		Duel.BreakEffect()
		-- 让回合玩家以效果从卡组抽2张卡
		Duel.Draw(turnp,2,REASON_EFFECT)
		-- 让非回合玩家以效果从卡组抽2张卡
		Duel.Draw(1-turnp,2,REASON_EFFECT)
	end
end
