--光帰の旅－『セネト』
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：选自己的手卡·卡组·场上（表侧表示）·墓地的通常怪兽卡的以下数量，给双方确认。那之后，那个数量的以下效果适用。这个效果把手卡的卡确认的场合，再让自己可以抽1张。
-- ●2张：除效果怪兽外的1只8星以下的融合怪兽从额外卡组当作通常怪兽卡使用特殊召唤。
-- ●3张：卡组1只「塞尼特」怪兽或者自己墓地1只通常怪兽特殊召唤。
local s,id,o=GetID()
-- 注册通常魔法的发动效果，绑定1回合1张的誓约次数限制、发动判定与处理函数。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：选自己的手卡·卡组·场上（表侧表示）·墓地的通常怪兽卡的以下数量，给双方确认。那之后，那个数量的以下效果适用。这个效果把手卡的卡确认的场合，再让自己可以抽1张。●2张：除效果怪兽外的1只8星以下的融合怪兽从额外卡组当作通常怪兽卡使用特殊召唤。●3张：卡组1只「塞尼特」怪兽或者自己墓地1只通常怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON+CATEGORY_GRAVE_SPSUMMON+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 过滤条件：表侧表示（或手卡·卡组·墓地）的通常怪兽卡（同时具备通常与怪兽卡种）。
function s.chkfilter(c)
	return c:IsFaceupEx() and c:IsAllCardTypes(TYPE_NORMAL+TYPE_MONSTER)
end
-- 2张分支的特招过滤条件：额外卡组中除效果怪兽外、8星以下的融合怪兽，且满足特殊召唤条件与额外怪兽区空位限制。
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_FUSION) and not c:IsType(TYPE_EFFECT) and c:IsLevelBelow(8)
		-- 检查该融合怪兽能否被特殊召唤以及自己场上是否有可用的额外怪兽召唤空位。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 3张分支的特招过滤条件：可被特殊召唤的卡组「塞尼特」怪兽，或墓地通常怪兽。
function s.spfilter2(c,e,tp)
	if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return false end
	if c:IsLocation(LOCATION_DECK) then
		return c:IsSetCard(0x1eb)
	else
		return c:IsType(TYPE_NORMAL)
	end
end
-- 发动合法性检查：统计可用通常怪兽卡数量，判断2张分支或3张分支是否至少有一个可以适用。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计自己手卡·卡组·场上表侧表示·墓地中的通常怪兽卡总数。
	local ct=Duel.GetMatchingGroupCount(s.chkfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_DECK,0,nil)
	-- 判定2张分支是否满足条件：通常怪兽卡≥2张且额外卡组存在可特招的符合条件融合怪兽。
	local b1=ct>=2 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	-- 判定3张分支是否满足条件：通常怪兽卡≥3张且自己怪兽区有空位。
	local b2=ct>=3 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续判定3张分支：卡组是否存在「塞尼特」怪兽或墓地是否存在通常怪兽可供特殊召唤。
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
end
-- 效果处理函数：按可用分支让玩家选2或3张通常怪兽卡给双方确认，执行对应分支的特殊召唤效果，若确认了手卡中的卡则可选抽1张。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己手卡·卡组·场上表侧表示·墓地中所有符合条件的通常怪兽卡组。
	local sg=Duel.GetMatchingGroup(s.chkfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_DECK,0,nil)
	-- 重新判定处理时2张分支是否仍然成立。
	local b1=sg:GetCount()>=2 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
	-- 重新判定处理时3张分支的张数与怪兽区空位条件是否成立。
	local b2=sg:GetCount()>=3 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 重新判定3张分支的可特招对象（对墓地部分追加王家长眠之谷限制过滤）。
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp)
	local ct1=2
	if not b1 then ct1=3 end
	local ct2=3
	if not b2 then ct2=2 end
	if ct2<ct1 then return end
	-- 提示玩家选择要给对方确认的通常怪兽卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	local rg=sg:Select(tp,ct1,ct2,nil)
	if rg:GetCount()>0 then
		local hg=rg:Filter(Card.IsLocation,nil,LOCATION_HAND+LOCATION_DECK)
		local og=rg-hg
		-- 向对方展示所选的手卡·卡组中的通常怪兽卡。
		Duel.ConfirmCards(1-tp,hg)
		-- 为所选的场上·墓地中的卡播放确认提示动画。
		Duel.HintSelection(og)
		if hg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)>0 then
			-- 若确认的卡包含手卡，洗切自己的手卡。
			Duel.ShuffleHand(tp)
		end
	end
	if rg:GetCount()==2 then
		local c=e:GetHandler()
		-- 2张分支：提示玩家选择要从额外卡组特殊召唤的融合怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 2张分支：从额外卡组选择1只符合条件的8星以下非效果融合怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
		local tc=g:GetFirst()
		-- 【脚本缺陷(LUA109)】核查 ocgcore（libduel.cpp）可知 Duel.SpecialSummonStep 返回布尔值（true/false）而非数值；Lua 中 false~=0 恒为 true，导致即使特殊召唤失败也会误入分支给 tc 注册「当作通常怪兽卡使用」的效果，应去掉 ~=0 改为 if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then。
		if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- 给特招的融合怪兽附加当作通常怪兽卡使用的效果；3张分支从卡组特殊召唤1只「塞尼特」怪兽或从墓地特殊召唤1只通常怪兽；若这个效果把手卡的卡确认，再让自己可以抽1张。
			local e1=Effect.CreateEffect(c)
			e1:SetDescription(aux.Stringid(id,2))  --"当作通常怪兽卡使用"
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_ADD_CARD_TYPE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_CLIENT_HINT)
			e1:SetValue(TYPE_NORMAL)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1,true)
		end
		-- 完成分解特殊召唤流程，触发召唤成功相关时点与后续处理。
		Duel.SpecialSummonComplete()
	elseif rg:GetCount()==3 then
		-- 3张分支：提示玩家选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 3张分支：从卡组或墓地选择1只符合条件的怪兽（墓地受王家长眠之谷限制）。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 3张分支：将选中的怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 检查之前确认的卡中是否有来自手卡的卡，若自己能够抽卡则询问是否抽1张。
	if rg:IsExists(Card.IsLocation,1,nil,LOCATION_HAND) and Duel.IsPlayerCanDraw(tp) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否抽卡？"
		-- 中断当前效果处理，使随后的抽卡与特殊召唤视为不同时处理。
		Duel.BreakEffect()
		-- 因效果让玩家抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
