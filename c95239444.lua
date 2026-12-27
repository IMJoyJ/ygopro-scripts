--森羅の鎮神 オレイア
-- 效果：
-- 7星怪兽×2
-- 1回合1次，把自己的手卡·场上1只植物族怪兽送去墓地才能发动。把那个等级数量的卡从卡组上面确认，用喜欢的顺序回到卡组上面。此外，1回合1次，把这张卡1个超量素材取除才能发动。从自己卡组上面把最多3张卡翻开。那之中有植物族怪兽的场合，那些怪兽全部送去墓地，选最多有那个数量的这张卡以外的场上的卡回到手卡。剩下的卡用喜欢的顺序回到卡组下面。
function c95239444.initial_effect(c)
	-- 7星怪兽×2（注册超量召唤手续）。
	aux.AddXyzProcedure(c,nil,7,2)
	c:EnableReviveLimit()
	-- 1回合1次，把自己的手卡·场上1只植物族怪兽送去墓地才能发动。把那个等级数量的卡从卡组上面确认，用喜欢的顺序回到卡组上面。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(95239444,0))  --"确认卡组"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c95239444.stcost)
	e1:SetOperation(c95239444.stop)
	c:RegisterEffect(e1)
	-- 此外，1回合1次，把这张卡1个超量素材取除才能发动。从自己卡组上面把最多3张卡翻开。那之中有植物族怪兽的场合，那些怪兽全部送去墓地，选最多有那个数量的这张卡以外的场上的卡回到手卡。剩下的卡用喜欢的顺序回到卡组下面。【真实缺陷·YGO402】e2的SetCategory仅声明了CATEGORY_DECKDES，漏掉了实际执行的CATEGORY_TOHAND。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(95239444,1))  --"翻开卡组"
	e2:SetCategory(CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(c95239444.cost)
	e2:SetTarget(c95239444.target)
	e2:SetOperation(c95239444.operation)
	c:RegisterEffect(e2)
end
-- 定义①效果的代价过滤函数：筛选等级不大于当前卡组剩余张数、位于手卡或场上表侧表示、可作为代价送去墓地的植物族怪兽。
function c95239444.cfilter(c,lv)
	return c:IsRace(RACE_PLANT) and c:IsLevelBelow(lv) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToGraveAsCost()
end
-- ①效果的代价函数：确认存在满足条件的植物族怪兽后，提示选择1只送去墓地，并将该怪兽的等级记录到Label中供效果处理时使用。
function c95239444.stcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取发动玩家当前卡组中的卡片数量。
	local ct=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
	-- 发动前检查（chk==0）：检查自己手卡·怪兽区是否存在等级不超过卡组剩余数量的植物族怪兽可作为代价送去墓地。
	if chk==0 then return Duel.IsExistingMatchingCard(c95239444.cfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,nil,ct) end
	-- 向发动玩家发送选择提示信息：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡·怪兽区选择1只满足cfilter条件的植物族怪兽。
	local g=Duel.SelectMatchingCard(tp,c95239444.cfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,1,nil,ct)
	-- 将选中的植物族怪兽作为代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
	-- 获取实际被送去墓地的那只怪兽的等级，并存入效果的Label中。
	e:SetLabel(Duel.GetOperatedGroup():GetFirst():GetLevel())
end
-- ①效果的处理函数：按照Label记录的等级数量确认自己卡组最上方的卡并按喜欢的顺序放回卡组上面。
function c95239444.stop(e,tp,eg,ep,ev,re,r,rp)
	-- 让发动玩家确认自己卡组最上方e:GetLabel()张卡，并按喜欢的顺序排回卡组顶端。
	Duel.SortDecktop(tp,tp,e:GetLabel())
end
-- ②效果的代价函数：检查并取除这张卡的1个超量素材。
function c95239444.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ②效果的发动条件检查函数：确认发动者可以从卡组顶端将1张卡送去墓地，且场上存在除这张卡以外可返回手卡的卡。
function c95239444.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：判断自己是否可以将卡组顶端的1张卡送去墓地。
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1)
		-- 同时检查双方场上是否存在至少1张除这张卡以外能够返回手卡的卡。
		and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
end
-- ②效果的处理函数：确认卡组剩余数量（上限3张），构建可选数字列表供玩家宣言翻开数量。
function c95239444.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次确认玩家仍能将卡组顶端卡送去墓地，否则终止处理。
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 获取自己当前卡组中的卡片数量，最多取3张。
	local ct=Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)
	if ct==0 then return end
	if ct>3 then ct=3 end
	local t={}
	for i=1,ct do t[i]=i end
	-- 让玩家从1到ct之间宣言要翻开的卡片数量。
	local ac=Duel.AnnounceNumber(tp,table.unpack(t))
	-- 翻开并确认自己卡组最上方ac张卡。
	Duel.ConfirmDecktop(tp,ac)
	-- 获取自己卡组最上方刚被确认的ac张卡组成的卡片组。
	local g=Duel.GetDecktopGroup(tp,ac)
	local sg=g:Filter(Card.IsRace,nil,RACE_PLANT)
	-- 关闭下一次操作的洗卡检测，防止后续翻开送墓/移动顺序时误洗切卡组。
	Duel.DisableShuffleCheck()
	-- 将翻开卡片中的植物族怪兽全部以效果翻开送去墓地，若成功送墓至少1只则进入弹手处理。
	if Duel.SendtoGrave(sg,REASON_EFFECT+REASON_REVEAL)~=0 then
		-- 向发动玩家发送选择提示信息：“请选择要返回手牌的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
		-- 让玩家从双方场上（除这张卡自身外）选择1至送墓植物族怪兽数量的能够返回手卡的卡。
		local tg=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,sg:GetCount(),c)
		if tg:GetCount()>0 then
			-- 重新开启洗卡检测，以便后续处理恢复正常。
			Duel.DisableShuffleCheck(false)
			-- 将选中的场上的卡以效果返回手卡。【真实缺陷·YGO402】e2在第18行仅调用e2:SetCategory(CATEGORY_DECKDES)，未包含CATEGORY_TOHAND，会导致应对弹手/离场效果的相关判定无法正确识别本效果；正确做法是改为e2:SetCategory(CATEGORY_DECKDES+CATEGORY_TOHAND)。
			Duel.SendtoHand(tg,nil,REASON_EFFECT)
		end
	end
	ac=ac-sg:GetCount()
	if ac>0 then
		-- 对剩余未送墓的翻开卡（ac张）在卡组顶端按喜欢的顺序排序。
		Duel.SortDecktop(tp,tp,ac)
		for i=1,ac do
			-- 取出卡组最上端的1张卡。
			local mg=Duel.GetDecktopGroup(tp,1)
			-- 将该卡移动到卡组最底端，循环执行以将剩余卡按喜欢的顺序放回卡组下面。
			Duel.MoveSequence(mg:GetFirst(),SEQ_DECKBOTTOM)
		end
	end
end
