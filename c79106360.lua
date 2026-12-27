--カオスポッド
-- 效果：
-- 反转：场上的怪兽全部加入持有者卡组洗切。那之后，双方玩家直到和加入各自卡组的数量相同数量的怪兽出现为止把卡组翻开，从那之中把4星以下的怪兽全部里侧守备表示特殊召唤。那以外的翻开的卡全部丢弃去墓地。
function c79106360.initial_effect(c)
	-- 对应效果原文：反转：场上的怪兽全部加入持有者卡组洗切。那之后，双方玩家直到和加入各自卡组的数量相同数量的怪兽出现为止把卡组翻开，从那之中把4星以下的怪兽全部里侧守备表示特殊召唤。那以外的翻开的卡全部丢弃去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e1:SetTarget(c79106360.target)
	e1:SetOperation(c79106360.operation)
	c:RegisterEffect(e1)
end
-- 反转效果target函数：chk==0时直接返回true，确保强制反转效果可以发动。
function c79106360.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 回卡组过滤条件：不是已被战斗破坏确定尚未离开场上的卡，且可以返回卡组。
function c79106360.filter(c)
	return not c:IsStatus(STATUS_BATTLE_DESTROYED) and c:IsAbleToDeck()
end
-- 效果处理函数（operation）：把场上符合条件的怪兽全部回卡组洗切，统计双方各自实际回卡组的怪兽数量，然后各自翻开卡组直到出现同数量的怪兽并处理特召与送墓。
function c79106360.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区所有满足filter的怪兽组rg。
	local rg=Duel.GetMatchingGroup(c79106360.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 将rg全部返回持有者卡组并标记需要洗切。
	Duel.SendtoDeck(rg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	local ct1=0
	local ct2=0
	-- 获取实际被SendtoDeck操作的卡片组，用于统计双方各自实际返回卡组的怪兽数ct1与ct2。
	rg=Duel.GetOperatedGroup()
	local tc=rg:GetFirst()
	while tc do
		if tc:IsLocation(LOCATION_DECK) and tc:IsType(TYPE_MONSTER) then
			if tc:IsControler(tp) then ct1=ct1+1
			else ct2=ct2+1 end
		end
		tc=rg:GetNext()
	end
	-- 若己方有怪兽返回卡组，则手动洗切己方卡组。
	if ct1>0 then Duel.ShuffleDeck(tp) end
	-- 若对方有怪兽返回卡组，则手动洗切对方卡组。
	if ct2>0 then Duel.ShuffleDeck(1-tp) end
	-- 中断当前效果，使之后的翻卡、特殊召唤与丢弃去墓地视为与回卡组不同时处理。
	Duel.BreakEffect()
	local g1=nil
	local g2=nil
	if ct1>0 then g1=c79106360.sp(e,tp,ct1) end
	if ct2>0 then g2=c79106360.sp(e,1-tp,ct2) end
	-- 完成前面所有Duel.SpecialSummonStep登记的特殊召唤流程。
	Duel.SpecialSummonComplete()
	-- 若己方特殊召唤了里侧守备怪兽g1，则将其位置洗切打乱使对方无法得知具体位置。
	if g1 then Duel.ShuffleSetCard(g1) end
	-- 若对方特殊召唤了里侧守备怪兽g2，则将其位置洗切打乱使对方无法得知具体位置。
	if g2 then Duel.ShuffleSetCard(g2) end
end
-- 特召过滤条件：等级为4星以下且可以里侧守备表示特殊召唤的怪兽。
function c79106360.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 单侧玩家翻卡与特召子函数（sp）：从卡组顶翻开直到出现ct只怪兽（或翻空卡组），把其中4星以下怪兽里侧守备表示特召，其余翻开的卡全部送去墓地。
function c79106360.sp(e,tp,ct)
	-- 获取玩家tp卡组中的所有卡片组g。
	local g=Duel.GetFieldGroup(tp,LOCATION_DECK,0)
	local dt=g:GetCount()
	if dt==0 then return false end
	local dlist={}
	local tc=g:GetFirst()
	while tc do
		if tc:IsType(TYPE_MONSTER) then dlist[tc:GetSequence()]=tc end
		tc=g:GetNext()
	end
	local i=dt-1
	local a=0
	local last=nil
	g=Group.CreateGroup()
	while a<ct and i>=0 do
		tc=dlist[i]
		if tc then
			g:AddCard(tc)
			last=tc
			a=a+1
		end
		i=i-1
	end
	local conf=dt-last:GetSequence()
	-- 向双方确认玩家tp卡组最上方conf张卡。
	Duel.ConfirmDecktop(tp,conf)
	-- 获取玩家tp当前可用的主要怪兽区空格数ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	g=g:Filter(c79106360.spfilter,nil,e,tp)
	if g:GetCount()>ft then
		-- 当可特召怪兽数量超过怪兽区空格数ft时，提示玩家选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		g=g:Select(tp,ft,ft,nil)
	end
	tc=g:GetFirst()
	-- 【真实缺陷/YGO383】循环调用SpecialSummonStep同时里侧特召多只怪兽，但未检查青眼精灵龙效果Duel.IsPlayerAffectedByEffect(tp,59822133)。青眼精灵龙在场时禁止同一玩家同时特殊召唤2只以上怪兽，此处漏检会违反该限制裁定。
	while tc do
		-- 禁止紧接着的SpecialSummonStep操作自动触发卡组洗切检测，保持翻开区其余卡片的顺序以便随后送墓。
		Duel.DisableShuffleCheck()
		-- 以里侧守备表示分步特殊召唤该4星以下怪兽到玩家tp场上。
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
		tc=g:GetNext()
	end
	if conf-g:GetCount()>0 then
		-- 将翻开的卡中未被特殊召唤的其余conf-g:GetCount()张卡作为翻开效果送去墓地。
		Duel.DiscardDeck(tp,conf-g:GetCount(),REASON_EFFECT+REASON_REVEAL)
	end
	return g
end
