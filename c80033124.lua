--サイバーダーク・インパクト！
-- 效果：
-- ①：从自己的手卡·场上·墓地让「电子暗黑魔角」「电子暗黑刃翼」「电子暗黑龙骨」各1张回到持有者卡组，把1只「铠黑龙-电子暗黑龙」从额外卡组融合召唤。
function c80033124.initial_effect(c)
	-- 注册本卡卡面记载的关联卡名：「电子暗黑魔角」(41230939)、「电子暗黑刃翼」(77625948)、「电子暗黑龙骨」(3019642)。
	aux.AddCodeList(c,41230939,77625948,3019642)
	-- ①：从自己的手卡·场上·墓地让「电子暗黑魔角」「电子暗黑刃翼」「电子暗黑龙骨」各1张回到持有者卡组，把1只「铠黑龙-电子暗黑龙」从额外卡组融合召唤。（注：SpecialSummon前缺少SetMaterial(sg)记录素材，详见第62行缺陷说明）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c80033124.target)
	e1:SetOperation(c80033124.activate)
	c:RegisterEffect(e1)
end
-- 生成3个融合卡名检查函数组成的数组，用于分别校验所选素材中对应「电子暗黑魔角」「电子暗黑刃翼」「电子暗黑龙骨」各1张。
c80033124.fchecks=aux.CreateChecks(Card.IsFusionCode,{41230939,77625948,3019642})
-- 定义发动检查阶段的融合素材过滤函数：须在融合处理中可视为三只指定卡名之一、可作为融合素材且可返回卡组。
function c80033124.ffilter0(c)
	return c:IsFusionCode(41230939,77625948,3019642) and c:IsCanBeFusionMaterial() and c:IsAbleToDeck()
end
-- 定义效果处理阶段的融合素材过滤函数：除ffilter0条件外，还需不受本效果免疫（not c:IsImmuneToEffect(e)）。
function c80033124.ffilter(c,e)
	return c:IsFusionCode(41230939,77625948,3019642) and c:IsCanBeFusionMaterial() and c:IsAbleToDeck()
		and not c:IsImmuneToEffect(e)
end
-- 定义额外卡组融合怪兽过滤函数：须为「铠黑龙-电子暗黑龙」(40418351)、能以融合召唤方式正常特殊召唤，且（若已传入拟回卡组的素材组sg）在sg离场后额外怪兽区/主要怪兽区仍有可用空位。
function c80033124.spfilter(c,e,tp,sg)
	return c:IsCode(40418351) and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)
		-- 在已选定待返回卡组的素材组sg时，调用Duel.GetLocationCountFromEx计算假设sg离场后能否从额外卡组特殊召唤目标怪兽c。
		and (not sg or Duel.GetLocationCountFromEx(tp,tp,sg,c)>0)
end
-- 定义子集目标校验函数：确认选出的3张素材组sg离场后，额外卡组仍存在可合法融合召唤的「铠黑龙-电子暗黑龙」。
function c80033124.fgoal(g,e,tp)
	-- 检查额外卡组是否存在满足spfilter条件的「铠黑龙-电子暗黑龙」可在素材组g离场后特殊召唤。
	return Duel.IsExistingMatchingCard(c80033124.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,g)
end
-- ①效果的Target函数：检查融合素材强制使用限制、额外卡组是否存在可召唤目标，以及手卡·场上·墓地是否存在能凑齐3种指定素材且满足出格条件的组合，并设置特殊召唤操作信息。
function c80033124.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 检查是否存在“必须作为融合素材”的效果限制（EFFECT_MUST_BE_FMATERIAL），若有且无法满足则返回false。
		if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL) then return false end
		-- 先不考虑具体素材离场，初步检查额外卡组是否存在「铠黑龙-电子暗黑龙」可被本效果融合召唤。
		if not Duel.IsExistingMatchingCard(c80033124.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,nil) then return false end
		-- 从自己的手卡、场上、墓地获取所有满足ffilter0条件的候选融合素材。
		local mg=Duel.GetMatchingGroup(c80033124.ffilter0,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
		return mg:CheckSubGroupEach(c80033124.fchecks,c80033124.fgoal,e,tp)
	end
	-- 设置连锁操作信息：记录本次效果将从额外卡组特殊召唤1只怪兽（不取对象，targets为nil）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 定义需要向对方确认展示的卡过滤函数：位于手卡或场上里侧表示的卡。
function c80033124.cfilter(c)
	return c:IsLocation(LOCATION_HAND) or (c:IsOnField() and c:IsFacedown())
end
-- 定义需要播放选择提示动画的卡过滤函数：位于墓地或场上表侧表示的卡。
function c80033124.cfilter2(c)
	return c:IsLocation(LOCATION_GRAVE) or (c:IsOnField() and c:IsFaceup())
end
-- ①效果的Operation处理：再次校验融合素材限制，获取不受王家长眠之谷和免疫影响的候选素材，按3种卡名各选1张，确认手卡/盖卡或提示墓地/表侧卡后洗回卡组，再从额外卡组选1只「铠黑龙-电子暗黑龙」融合召唤。（注：缺少SetMaterial，详见第62行）
function c80033124.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查“必须作为融合素材”的效果限制，不满足则终止处理。
	if not aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_FMATERIAL) then return end
	-- 从自己的手卡、场上、墓地获取满足ffilter条件且不受王家长眠之谷影响的候选素材。
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c80033124.ffilter),tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,nil,e)
	-- 向自己发送选择提示信息：“请选择要返回卡组的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local sg=mg:SelectSubGroupEach(tp,c80033124.fchecks,false,c80033124.fgoal,e,tp)
	if not sg then return end
	local cg=sg:Filter(c80033124.cfilter,nil)
	if cg:GetCount()>0 then
		-- 向对方确认从手卡或场上里侧表示选中的素材卡。
		Duel.ConfirmCards(1-tp,cg)
		-- 在确认手卡后手动洗切自己的手卡。
		Duel.ShuffleHand(tp)
	end
	local cg2=sg:Filter(c80033124.cfilter2,nil)
	if cg2:GetCount()>0 then
		-- 为墓地或场上表侧表示选中的素材卡播放被选中提示动画。
		Duel.HintSelection(cg2)
	end
	-- 将选中的3张素材卡以效果原因洗回持有者卡组。
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足spfilter条件的「铠黑龙-电子暗黑龙」。
	local g=Duel.SelectMatchingCard(tp,c80033124.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	-- 【缺陷/YGO361 & YGO395】以SUMMON_TYPE_FUSION执行正规融合召唤并调用CompleteProcedure()，但此前未调用tc:SetMaterial(sg)记录本次融合素材。后果：一是依赖GetMaterial()读取融合素材的效果无法获取正确素材；二是若选中的「铠黑龙-电子暗黑龙」曾被正规召唤过并回额外卡组，其GetMaterial()会残留旧素材（参见#1863）。正确写法应在SpecialSummon前取出local tc=g:GetFirst()并调用tc:SetMaterial(sg)（至少需SetMaterial(nil)清理旧素材）。
	Duel.SpecialSummon(g,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
	g:GetFirst():CompleteProcedure()
end
