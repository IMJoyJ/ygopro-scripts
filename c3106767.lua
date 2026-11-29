--お返し鶴秘姫
local s,id,o=GetID()
-- 初始化卡片效果：注册对方结束阶段回卡组顶(e1)、主要阶段回手并双方抽卡(e2)及公开时除外炸对方表侧卡(e3)的效果
function s.initial_effect(c)
	-- 这个卡名的①②③的效果1回合各能使用1次。①：对方结束阶段才能发动。墓地的这张卡回到卡组最上面。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.tdcon)
	e1:SetTarget(s.tdtg)
	e1:SetOperation(s.tdop)
	c:RegisterEffect(e1)
	-- ②：自己·对方的主要阶段才能发动。场上的这张卡回到手卡，双方各自从卡组抽1张。那之后，对方可以再抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.drcon)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	-- ③：手卡的这张卡公开中的场合，自己·对方回合把这张卡除外才能发动。对方场上的表侧表示卡全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_HAND)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.descon)
	-- 设置③效果的发动代价为将手卡的这张卡除外
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件：检查当前回合玩家是否为对方
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是否为对方的回合
	return Duel.GetTurnPlayer()==1-tp
end
-- ①效果的发动检查与信息设置：确认自身可回卡组并设置返回卡组的操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToDeck() end
	-- 设置当前连锁包含将这张卡放回卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end
-- ①效果的处理：确认自身仍在连锁中且不受王家长眠之谷影响后，将其放回卡组最上面
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否仍与当前连锁保持联系且不受王家长眠之谷效果影响
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将这张卡以效果放回持有者卡组最顶端
		Duel.SendtoDeck(c,nil,SEQ_DECKTOP,REASON_EFFECT)
	end
end
-- ②效果的发动条件：检查当前是否处于主要阶段
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前阶段是否为主要阶段1或主要阶段2
	return Duel.IsMainPhase()
end
-- ②效果的发动检查：确认这张卡可回手卡且双方玩家均可以抽1张卡
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToHand()
		-- 检查自己玩家是否可以抽1张卡
		and Duel.IsPlayerCanDraw(tp,1)
		-- 检查对方玩家是否可以抽1张卡
		and Duel.IsPlayerCanDraw(1-tp,1) end
	-- 设置当前连锁包含将这张卡放回手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
	-- 设置当前连锁包含双方各抽1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,1)
end
-- ②效果的处理：自身回手后双方各抽1张，对方可选择再抽1张并使自己手卡在本主要阶段公开
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身与连锁有联系、成功放回手卡且当前位于手卡
	if c:IsRelateToChain() and Duel.SendtoHand(c,nil,REASON_EFFECT)~=0 and c:IsLocation(LOCATION_HAND) then
		-- 自己玩家以效果抽1张卡并记录实际抽卡数
		local ct1=Duel.Draw(tp,1,REASON_EFFECT)
		-- 对方玩家以效果抽1张卡并记录实际抽卡数
		local ct2=Duel.Draw(1-tp,1,REASON_EFFECT)
		-- 检查双方均成功抽卡、对方可再抽1张卡且对方选择执行额外抽卡
		if ct1>0 and ct2>0 and Duel.IsPlayerCanDraw(1-tp,1) and Duel.SelectYesNo(1-tp,aux.Stringid(id,3)) then
			-- 插入处理断点，使之后的抽卡视为不同时处理
			Duel.BreakEffect()
			-- 对方玩家以效果再抽1张卡
			Duel.Draw(1-tp,1,REASON_EFFECT)
			-- 对方用这个效果再抽1张卡的场合，直到这个主要阶段结束时，自己的手卡全部公开。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_PUBLIC)
			e1:SetTargetRange(LOCATION_HAND,0)
			-- 判断当前是否处于主要阶段1，以决定手卡公开效果的重置时点
			if Duel.GetCurrentPhase()==PHASE_MAIN1 then
				e1:SetReset(RESET_PHASE+PHASE_MAIN1)
			else
				e1:SetReset(RESET_PHASE+PHASE_MAIN2)
			end
			-- 为自己注册持续至当前主要阶段结束的手卡公开效果
			Duel.RegisterEffect(e1,tp)
		end
	end
end
-- ③效果的发动条件：检查手卡的这张卡是否处于公开状态
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPublic()
end
-- ③效果的发动检查与信息设置：确认对方场上有表侧表示的卡并设置破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上是否存在至少1张表侧表示的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上全部表侧表示的卡组成的卡片组
	local sg=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
	-- 设置当前连锁包含破坏对方场上全部表侧表示卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ③效果的处理：破坏对方场上全部表侧表示的卡
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上全部表侧表示的卡组成的卡片组
	local sg=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果破坏获取到的对方场上全部表侧表示的卡
	Duel.Destroy(sg,REASON_EFFECT)
end
