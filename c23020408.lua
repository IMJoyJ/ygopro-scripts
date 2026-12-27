--魂のしもべ
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：从自己的手卡·卡组·墓地选除「魂之仆人」外的1只「黑魔术师」或「黑魔术少女」或者1张有那其中任意种的卡名记述的卡在卡组最上面放置。
-- ②：自己主要阶段把墓地的这张卡除外才能发动。自己抽出双方的场上·墓地的「守护神官」怪兽、「黑魔术师」、「黑魔术少女」种类的数量。
function c23020408.initial_effect(c)
	-- 在卡上登记记述卡名：46986414（黑魔术师）与38033121（黑魔术少女）
	aux.AddCodeList(c,46986414,38033121)
	-- ①：从自己的手卡·卡组·墓地选除「魂之仆人」外的1只「黑魔术师」或「黑魔术少女」或者1张有那其中任意种的卡名记述的卡在卡组最上面放置。【缺陷提示】e1 的 target 登记了 CATEGORY_TODECK 且 activate 调用了 Duel.SendtoDeck，但 e1 注册时漏写了 e1:SetCategory(CATEGORY_TODECK)。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(23020408,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(c23020408.target)
	e1:SetOperation(c23020408.activate)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段把墓地的这张卡除外才能发动。自己抽出双方的场上·墓地的「守护神官」怪兽、「黑魔术师」、「黑魔术少女」种类的数量。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(23020408,1))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,23020408)
	-- ②的发动代价：把墓地的这张卡作为代价除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c23020408.drtg)
	e2:SetOperation(c23020408.drop)
	c:RegisterEffect(e2)
end
-- ①效果过滤函数：筛选「黑魔术师」/「黑魔术少女」或记述了其中任意卡名且不是「魂之仆人」的卡，并须可回卡组或已在卡组中
function c23020408.filter(c)
	-- 判定是否为「黑魔术师」/「黑魔术少女」或其卡名记述卡，且排除同名卡「魂之仆人」（23020408）
	return (aux.IsCodeOrListed(c,46986414) or aux.IsCodeOrListed(c,38033121)) and not c:IsCode(23020408)
		and (c:IsAbleToDeck() or c:IsLocation(LOCATION_DECK))
end
-- ①效果发动检查与信息设置：确认手卡·卡组·墓地存在符合条件的卡，并登记手卡·墓地回卡组的操作信息
function c23020408.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡·卡组·墓地是否存在至少1张符合条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c23020408.filter,tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	-- 设置当前连锁的操作信息：可能将1张来自自己手卡·墓地的卡放回卡组（注意 e1 注册时漏设 SetCategory(CATEGORY_TODECK)）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- ①效果处理：考虑王家长眠之谷限制后从手卡·卡组·墓地选1张卡，先洗切卡组再将其置于卡组顶并确认
function c23020408.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要放置在卡组最上面的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(23020408,2))  --"请选择要放置在卡组最上面的卡"
	-- 结合王家长眠之谷过滤（aux.NecroValleyFilter），让自己在手卡·卡组·墓地选择1张符合条件的卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c23020408.filter),tp,LOCATION_HAND+LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 洗切自己的卡组（按规则先洗切卡组再把选中的卡置于最上面）
		Duel.ShuffleDeck(tp)
		-- 显示所选卡片被选中的提示动画
		Duel.HintSelection(g)
		if tc:IsLocation(LOCATION_DECK) then
			-- 若所选卡原本就在卡组中，则将其移动到卡组最上面
			Duel.MoveSequence(tc,SEQ_DECKTOP)
		else
			-- 【真实漏写 / YGO402】若所选卡来自手卡或墓地，则以效果原因将其放置到卡组最上面。e1 的 target（第33行）已登记 SetOperationInfo(0,CATEGORY_TODECK,...)，此处也实际调用了 Duel.SendtoDeck，但 e1 注册块（第8-15行）漏写了 e1:SetCategory(CATEGORY_TODECK)，会导致仅检查 Effect.IsHasCategory(CATEGORY_TODECK) 的效果或 AI 判定漏判，应补写 e1:SetCategory(CATEGORY_TODECK)。
			Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
		if tc:IsLocation(LOCATION_DECK) then
			-- 若所选卡最终位于卡组，则向双方确认自己卡组最上面的1张卡
			Duel.ConfirmDecktop(tp,1)
		end
	end
end
-- ②效果统计过滤函数：筛选表侧表示的场上卡或墓地中的「黑魔术师」「黑魔术少女」或「守护神官」怪兽
function c23020408.cfilter(c)
	return (c:IsCode(46986414,38033121) or (c:IsSetCard(0x139) and c:IsType(TYPE_MONSTER))) and (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE))
end
-- ②效果发动检查与信息设置：统计双方场上·墓地符合条件卡片的种类数，确认大于0且自己可以抽对应数量
function c23020408.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方场上（含魔陷区表侧）及墓地中符合条件的卡片组
	local g=Duel.GetMatchingGroup(c23020408.cfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
	local ct=g:GetClassCount(Card.GetCode)
	-- 检查种类数是否大于0且自己可以效果抽该数量的卡
	if chk==0 then return ct>0 and Duel.IsPlayerCanDraw(tp,ct) end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为当前计算的抽卡数
	Duel.SetTargetParam(ct)
	-- 设置当前连锁的操作信息：自己抽 ct 张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
end
-- ②效果处理：重新统计处理时双方场上·墓地符合条件卡片的种类数并让对象玩家抽对应数量的卡
function c23020408.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁记录的对象玩家
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 重新获取效果处理时双方场上及墓地中符合条件的卡片组
	local g=Duel.GetMatchingGroup(c23020408.cfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
	local ct=g:GetClassCount(Card.GetCode)
	-- 让对象玩家按重新统计的种类数抽卡
	Duel.Draw(p,ct,REASON_EFFECT)
end
