--イリュージョン・オブ・カオス
-- 效果：
-- 「混沌形态」降临
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动。除仪式怪兽外的1只「黑魔术师」或者有那个卡名记述的怪兽从卡组加入手卡。那之后，选自己1张手卡回到卡组最上面。
-- ②：对方把怪兽的效果发动时才能发动。场上的这张卡回到手卡，从自己墓地把1只「黑魔术师」特殊召唤，那个发动的效果无效。
function c12266229.initial_effect(c)
	-- 登记卡片记述的关联卡名：46986414（黑魔术师）、21082832（混沌形态）
	aux.AddCodeList(c,46986414,21082832)
	c:EnableReviveLimit()
	-- 「混沌形态」降临；这个卡名的①②的效果1回合各能使用1次。①：把手卡的这张卡给对方观看才能发动。除仪式怪兽外的1只「黑魔术师」或者有那个卡名记述的怪兽从卡组加入手卡。那之后，选自己1张手卡回到卡组最上面。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12266229,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,12266229)
	e1:SetCost(c12266229.thcost)
	e1:SetTarget(c12266229.thtg)
	e1:SetOperation(c12266229.thop)
	c:RegisterEffect(e1)
	-- ②：对方把怪兽的效果发动时才能发动。场上的这张卡回到手卡，从自己墓地把1只「黑魔术师」特殊召唤，那个发动的效果无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12266229,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,12266230)
	e2:SetCondition(c12266229.discon)
	e2:SetTarget(c12266229.distg)
	e2:SetOperation(c12266229.disop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动代价检查：要求手卡中的这张卡当前尚未处于持续公开状态（not IsPublic()）；手卡发动时 ocgcore 的 field::add_chain 会通过 MSG_CHAINING 自动公开卡名，因此未额外调用 ConfirmCards
function c12266229.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 定义①效果的检索筛选函数：卡名是「黑魔术师」或效果文本记述了「黑魔术师」的非仪式怪兽，且可加入手卡
function c12266229.thfilter(c)
	-- 检查候选卡是否为「黑魔术师」或记述了「黑魔术师」（aux.IsCodeOrListed）且能够加入手卡
	return aux.IsCodeOrListed(c,46986414) and c:IsAbleToHand()
		and c:IsType(TYPE_MONSTER) and not c:IsType(TYPE_RITUAL)
end
-- 定义①效果的目标函数：确认卡组存在可检索怪兽并登记检索与回卡组操作信息
function c12266229.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己卡组存在至少1只符合条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c12266229.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 设置连锁操作信息：预计将自己1张手卡返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
end
-- 定义①效果的处理函数：检索并展示加入手卡，洗切卡组与手卡后中断效果（BreakEffect），再选1张手卡放回卡组最上面
function c12266229.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向发动玩家发送提示信息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己卡组选择1只满足条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c12266229.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 确认选择成功并以效果原因将所选怪兽加入手卡且成功移动后继续处理
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,g)
		-- 手动洗切自己的卡组
		Duel.ShuffleDeck(tp)
		-- 手动洗切自己的手卡
		Duel.ShuffleHand(tp)
		-- 向发动玩家发送提示信息：请选择要返回卡组的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让发动玩家从自己手卡中选择1张可返回卡组的卡
		local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
		if sg:GetCount()>0 then
			-- 中断当前效果（BreakEffect），使「加入手卡」与「回到卡组最上面」视为非同时处理
			Duel.BreakEffect()
			-- 以效果原因将所选的1张手卡放回卡组最上面（SEQ_DECKTOP）
			Duel.SendtoDeck(sg,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
	end
end
-- 定义②效果的苏生筛选函数：卡号为「黑魔术师」（46986414）且可被此效果特殊召唤
function c12266229.spfilter(c,e,tp)
	return c:IsCode(46986414) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的发动条件函数：对方发动可被无效的怪兽效果时
function c12266229.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动玩家为对方、连锁 ev 可被无效且发动的是怪兽效果（[防御性建议 / 实际非缺陷 / YGO104] 此处处于 EVENT_CHAINING 回调，据 ocgcore processor.cpp:4286，rp 恒为触发玩家 clit.triggering_player，取值必为 0 或 1 而不会是 PLAYER_NONE，故 rp~=tp 在实际对局中与 rp==1-tp 等价；改写为 rp==1-tp 属防御性规范建议）
	return rp~=tp and Duel.IsChainDisablable(ev) and re:IsActiveType(TYPE_MONSTER)
end
-- 定义②效果的目标函数：确认自身回手后自己怪兽区有空位、自身可回手且墓地存在可苏生的「黑魔术师」
function c12266229.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动前检查（chk==0）：确认自身离开后仍有可用怪兽区（GetMZoneCount）且这张卡可回到手卡
	if chk==0 then return Duel.GetMZoneCount(tp,c)>0 and c:IsAbleToHand()
		-- 继续检查自己墓地是否存在至少1只满足条件的「黑魔术师」
		and Duel.IsExistingMatchingCard(c12266229.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计使触发连锁的卡片效果（eg）无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	-- 设置连锁操作信息：预计从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
	-- 设置连锁操作信息：预计将场上的这张卡回到手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end
-- 定义②效果的处理函数：将自身回手，若回到手卡且有怪兽区空位，则从墓地特召「黑魔术师」并无效对方发动的效果
function c12266229.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与效果关联、成功以效果原因回手且当前位于手卡
	if c:IsRelateToEffect(e) and Duel.SendtoHand(c,nil,REASON_EFFECT)~=0 and c:IsLocation(LOCATION_HAND)
		-- 检查自己怪兽区是否存在可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向发动玩家发送提示信息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动玩家从自己墓地选择1只不受王家长眠之谷影响的「黑魔术师」（aux.NecroValleyFilter）
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c12266229.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		-- 若成功以表侧表示特殊召唤了「黑魔术师」，则继续执行无效效果处理
		if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0 then
			-- 使对方连锁 ev 的效果无效
			Duel.NegateEffect(ev)
		end
	end
end
