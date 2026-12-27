--ドレミコード・スケール
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上的「七音服」灵摆怪兽卡种类的以下效果各能适用。
-- ●3种类以上：选自己的灵摆区域1张卡回到持有者手卡，从自己的额外卡组选1只表侧表示的「七音服」灵摆怪兽在自己的灵摆区域放置。
-- ●5种类以上：从手卡把1只「七音服」灵摆怪兽特殊召唤。
-- ●7种类以上：对方场上的表侧表示的卡全部破坏。
function c53265336.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上的「七音服」灵摆怪兽卡种类的以下效果各能适用。●3种类以上：选自己的灵摆区域1张卡回到持有者手卡，从自己的额外卡组选1只表侧表示的「七音服」灵摆怪兽在自己的灵摆区域放置。●5种类以上：从手卡把1只「七音服」灵摆怪兽特殊召唤。●7种类以上：对方场上的表侧表示的卡全部破坏。（缺陷[YGO402]：e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了3种类以上的CATEGORY_TOHAND与7种类以上的CATEGORY_DESTROY，影响连锁效果判定与AI识别）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,53265336+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c53265336.target)
	e1:SetOperation(c53265336.operation)
	c:RegisterEffect(e1)
end
-- 判断是否为自己场上表侧表示的「七音服」灵摆怪兽（以原本类型含灵摆为准，包含灵摆区域的卡）
function c53265336.cfilter(c)
	return c:IsSetCard(0x162) and c:GetOriginalType()&TYPE_PENDULUM>0 and c:IsFaceup()
end
-- 判断是否为额外卡组表侧表示、未被禁止令宣言且属于「七音服」的灵摆怪兽
function c53265336.tpfilter(c)
	return c:IsSetCard(0x162) and c:IsType(TYPE_PENDULUM) and c:IsFaceup() and not c:IsForbidden()
end
-- 判断是否为手卡中可以特殊召唤的「七音服」灵摆怪兽
function c53265336.spfilter(c,e,tp)
	return c:IsType(TYPE_PENDULUM) and c:IsSetCard(0x162) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动时机与合法性校验：统计自己场上不同卡名的表侧表示「七音服」灵摆怪兽种类数，只要3/5/7种类以上对应的任一分支满足条件即可发动
function c53265336.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己场上所有表侧表示且原本为灵摆怪兽的「七音服」卡
	local g=Duel.GetMatchingGroup(c53265336.cfilter,tp,LOCATION_ONFIELD,0,nil)
	local ct=g:GetClassCount(Card.GetCode)
	-- 检查是否满足3种类以上分支条件：种类数达到3且灵摆区域存在可返回手卡的卡
	local b1=ct>=3 and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_PZONE,0,1,nil)
		-- 同时要求自己额外卡组存在至少1只表侧表示、未被禁止的「七音服」灵摆怪兽
		and Duel.IsExistingMatchingCard(c53265336.tpfilter,tp,LOCATION_EXTRA,0,1,nil)
		-- 同时确认自己灵摆区域至少有1张卡
		and Duel.GetFieldGroupCount(tp,LOCATION_PZONE,0)>0
	-- 检查是否满足5种类以上分支条件：种类数达到5且手卡存在可特殊召唤的「七音服」灵摆怪兽
	local b2=ct>=5 and Duel.IsExistingMatchingCard(c53265336.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
		-- 同时要求自己主要怪兽区至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 检查是否满足7种类以上分支条件：种类数达到7且对方场上存在至少1张表侧表示的卡
	local b3=ct>=7 and Duel.GetMatchingGroupCount(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)>0
	if chk==0 then return b1 or b2 or b3 end
end
-- 效果处理函数：按顺序重新计算场上「七音服」灵摆怪兽种类数，并依次询问是否适用3种类以上（弹灵摆区回手并从额外放置灵摆卡）、5种类以上（手卡特招）、7种类以上（炸对方全部表侧卡）效果
function c53265336.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时重新获取自己场上所有表侧表示的「七音服」灵摆怪兽
	local g=Duel.GetMatchingGroup(c53265336.cfilter,tp,LOCATION_ONFIELD,0,nil)
	local ct=g:GetClassCount(Card.GetCode)
	-- 重新判定3种类以上分支是否仍可适用：种类数≥3且灵摆区有可回手的卡
	local b1=ct>=3 and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_PZONE,0,1,nil)
		-- 重新确认额外卡组有符合放置条件的表侧表示「七音服」灵摆怪兽
		and Duel.IsExistingMatchingCard(c53265336.tpfilter,tp,LOCATION_EXTRA,0,1,nil)
		-- 重新确认自己灵摆区域存在至少1张卡
		and Duel.GetFieldGroupCount(tp,LOCATION_PZONE,0)>0
	-- 若满足3种类以上条件，询问玩家是否适用该分支效果
	if b1 and Duel.SelectYesNo(tp,aux.Stringid(53265336,0)) then  --"是否从额外卡组把灵摆卡放置？"
		-- 提示玩家选择要返回手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
		-- 从自己灵摆区域选择1张可以返回手卡的卡
		local g=Duel.SelectMatchingCard(tp,Card.IsAbleToHand,tp,LOCATION_PZONE,0,1,1,nil)
		-- 将选中的灵摆区域卡片返回持有者手卡并确认成功（真缺陷[YGO402]：e1的SetCategory仅含CATEGORY_SPECIAL_SUMMON，未包含CATEGORY_TOHAND，而该分支是e1可直接发动与适用的核心效果之一，会影响依赖Effect.GetCategory的连锁响应判定与AI识别；应补充CATEGORY_TOHAND）
		if Duel.SendtoHand(g,nil,REASON_EFFECT)~=0 then
			-- 提示玩家选择要放置到灵摆区域的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
			-- 从自己额外卡组选择1只表侧表示的「七音服」灵摆怪兽
			local sg=Duel.SelectMatchingCard(tp,c53265336.tpfilter,tp,LOCATION_EXTRA,0,1,1,nil)
			local tc=sg:GetFirst()
			if tc then
				-- 将选中的灵摆怪兽表侧表示放置到自己的灵摆区域并立即适用其灵摆效果
				Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
			end
		end
	end
	-- 重新获取自己场上表侧表示的「七音服」灵摆怪兽以更新种类数（因前述操作可能改变了场上种类）
	g=Duel.GetMatchingGroup(c53265336.cfilter,tp,LOCATION_ONFIELD,0,nil)
	ct=g:GetClassCount(Card.GetCode)
	-- 重新判定5种类以上分支是否仍可适用：种类数≥5且手卡有可特招的「七音服」灵摆怪兽
	local b2=ct>=5 and Duel.IsExistingMatchingCard(c53265336.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
		-- 重新确认自己主要怪兽区仍有空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
	-- 若满足5种类以上条件，询问玩家是否从手卡特殊召唤怪兽
	if b2 and Duel.SelectYesNo(tp,aux.Stringid(53265336,1)) then  --"是否从手卡特殊召唤？"
		-- 插入时点中断，使特殊召唤与前面处理视为不同时进行
		Duel.BreakEffect()
		-- 提示玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从手卡选择1只可特殊召唤的「七音服」灵摆怪兽
		local g=Duel.SelectMatchingCard(tp,c53265336.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 再次获取自己场上表侧表示的「七音服」灵摆怪兽以更新种类数
	g=Duel.GetMatchingGroup(c53265336.cfilter,tp,LOCATION_ONFIELD,0,nil)
	ct=g:GetClassCount(Card.GetCode)
	-- 重新判定7种类以上分支是否仍可适用：种类数≥7且对方场上有表侧表示的卡
	local b3=ct>=7 and Duel.GetMatchingGroupCount(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)>0
	-- 若满足7种类以上条件，询问玩家是否破坏对方场上全部表侧表示的卡
	if b3 and Duel.SelectYesNo(tp,aux.Stringid(53265336,2)) then  --"是否把对方表侧表示的卡全部破坏？"
		-- 插入时点中断，使破坏与前面处理视为不同时进行
		Duel.BreakEffect()
		-- 获取对方场上所有表侧表示的卡
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
		-- 将对方场上表侧表示的卡全部破坏（真缺陷[YGO402]：e1的SetCategory仅含CATEGORY_SPECIAL_SUMMON，未包含CATEGORY_DESTROY，而该分支是e1可直接发动与适用的核心效果之一，会影响依赖Effect.GetCategory的连锁响应判定与AI识别；应补充CATEGORY_DESTROY）
		Duel.Destroy(g,REASON_EFFECT)
	end
end
