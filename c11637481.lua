--U.A.リベロスパイカー
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。
-- ①：这张卡可以让「超级运动员 自由人攻手」以外的自己场上1只「超级运动员」怪兽回到手卡，从手卡特殊召唤。
-- ②：对方主要阶段才能发动。手卡1只5星以上的「超级运动员」怪兽回到卡组，和那只怪兽卡名不同的1只「超级运动员」怪兽从卡组特殊召唤。那之后，场上的这张卡回到持有者手卡。
function c11637481.initial_effect(c)
	-- 这个卡名的①的方法的特殊召唤1回合只能有1次。①：这张卡可以让「超级运动员 自由人攻手」以外的自己场上1只「超级运动员」怪兽回到手卡，从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(11637481,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,11637481+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c11637481.spcon)
	e1:SetTarget(c11637481.sptg)
	e1:SetOperation(c11637481.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：对方主要阶段才能发动。手卡1只5星以上的「超级运动员」怪兽回到卡组，和那只怪兽卡名不同的1只「超级运动员」怪兽从卡组特殊召唤。那之后，场上的这张卡回到持有者手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(11637481,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,11637482)
	e2:SetCondition(c11637481.spcon2)
	e2:SetTarget(c11637481.sptg2)
	e2:SetOperation(c11637481.spop2)
	c:RegisterEffect(e2)
end
-- 定义①效果的回手筛选条件：表侧表示、属于「超级运动员」（0xb2）字段、不是「超级运动员 自由人攻手」自身、能作为代价返回手卡，且该怪兽离场后自己仍有可用怪兽区
function c11637481.spfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xb2) and not c:IsCode(11637481) and c:IsAbleToHandAsCost()
		-- 检查若将该怪兽作为代价返回手卡，自己场上是否仍有至少1个可用的主要怪兽区
		and Duel.GetMZoneCount(tp,c)>0
end
-- 判断这张卡是否满足①的特殊召唤手续发动条件
function c11637481.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己怪兽区是否存在至少1只满足spfilter条件的其他「超级运动员」怪兽
	return Duel.IsExistingMatchingCard(c11637481.spfilter,tp,LOCATION_MZONE,0,1,nil,tp)
end
-- 选择要作为①特殊召唤手续返回手卡的1只「超级运动员」怪兽，并存入LabelObject供spop使用
function c11637481.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区中所有满足spfilter条件的可返回手卡怪兽组
	local g=Duel.GetMatchingGroup(c11637481.spfilter,tp,LOCATION_MZONE,0,nil,tp)
	-- 向自己发送选择要返回手卡的卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 执行①特殊召唤手续的代价操作，将选定的怪兽返回手卡
function c11637481.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将选定怪兽以特殊召唤为原因（REASON_SPSUMMON）返回持有者手卡
	Duel.SendtoHand(g,nil,REASON_SPSUMMON)
end
-- 判断②效果的发动条件：是否为对方主要阶段
function c11637481.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否为对方回合，且处于主要阶段1或主要阶段2
	return Duel.GetTurnPlayer()~=tp and (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
end
-- 定义②效果中手卡怪兽的筛选条件：属于「超级运动员」（0xb2）字段、5星以上、可返回卡组，且卡组中存在可特殊召唤的卡名不同的「超级运动员」怪兽
function c11637481.spfilter1(c,e,tp)
	return c:IsSetCard(0xb2) and c:IsLevelAbove(5) and c:IsAbleToDeck()
		-- 检查卡组中是否存在至少1只满足spfilter2条件、与当前候选怪兽卡名不同的「超级运动员」怪兽
		and Duel.IsExistingMatchingCard(c11637481.spfilter2,tp,LOCATION_DECK,0,1,nil,e,tp,c)
end
-- 定义②效果中卡组怪兽的筛选条件：属于「超级运动员」（0xb2）字段、与返回卡组的怪兽卡名不同，且能从卡组特殊召唤
function c11637481.spfilter2(c,e,tp,tc)
	return c:IsSetCard(0xb2) and not c:IsCode(tc:GetCode()) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的对象与发动条件检查：确认发动时满足空位、自身可回手、手卡存在满足条件的怪兽，并设置相关OperationInfo
function c11637481.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己怪兽区是否有空位，且这张卡本身可以返回手卡
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsAbleToHand()
		-- 检查自己手卡中是否存在至少1只满足spfilter1条件的怪兽
		and Duel.IsExistingMatchingCard(c11637481.spfilter1,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡将1张卡返回卡组（CATEGORY_TODECK）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
	-- 设置操作信息：预计从自己卡组将1只怪兽特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	-- 设置操作信息：预计将场上的这张卡返回手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 执行②效果处理：选1只手卡5星以上「超级运动员」返回卡组洗切，再从卡组特召1只卡名不同的「超级运动员」，那之后将这张卡返回手卡
function c11637481.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次检查自己怪兽区是否有空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择要返回卡组的卡片的提示信息（注：第75行重复发送了同一提示，属无害冗余）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 获取自己手卡中所有满足spfilter1条件的怪兽组
	local g1=Duel.GetMatchingGroup(c11637481.spfilter1,tp,LOCATION_HAND,0,nil,e,tp)
	if g1:GetCount()<=0 then return end
	-- 向自己发送选择要返回卡组的卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local tg1=g1:Select(tp,1,1,nil)
	-- 将选定要返回卡组的手卡怪兽给对方确认
	Duel.ConfirmCards(1-tp,tg1)
	-- 将选定的手卡怪兽洗回持有者卡组并检查是否成功（【脚本缺陷/YGO402】e2:SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND，漏写了 CATEGORY_TODECK；虽然 sptg2 已设置 CATEGORY_TODECK 的 OperationInfo，但缺少该分类可能导致依赖 Effect.IsHasCategory(CATEGORY_TODECK) 的判定与连锁检测失效，应补充 CATEGORY_TODECK）
	if Duel.SendtoDeck(tg1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		-- 向自己发送选择要特殊召唤的卡片的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组选择1只满足spfilter2条件（与回卡组怪兽卡名不同）的「超级运动员」怪兽
		local g2=Duel.SelectMatchingCard(tp,c11637481.spfilter2,tp,LOCATION_DECK,0,1,1,nil,e,tp,tg1:GetFirst())
		-- 以表侧表示特殊召唤选定的怪兽，并检查特殊召唤是否成功且这张卡仍与效果保持联系
		if Duel.SpecialSummon(g2,0,tp,tp,false,false,POS_FACEUP)>0 and e:GetHandler():IsRelateToEffect(e) then
			-- 中断效果处理，使后续将自身返回手卡视为不同时处理
			Duel.BreakEffect()
			-- 将场上的这张卡以效果为原因返回持有者手卡
			Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
		end
	end
end
