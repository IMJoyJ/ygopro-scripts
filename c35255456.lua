--ミラクル・コンタクト
-- 效果：
-- ①：从自己的手卡·场上·墓地让融合怪兽卡决定的融合素材怪兽回到持有者卡组，把以「元素英雄 新宇侠」为融合素材的那1只「元素英雄」融合怪兽无视召唤条件从额外卡组特殊召唤。
function c35255456.initial_effect(c)
	-- 记录这张卡的卡文记载了「元素英雄 新宇侠」（89943723）的卡名。
	aux.AddCodeList(c,89943723)
	-- 记录这张卡的卡文提及了「元素英雄」（0x3008）系列怪兽。
	aux.AddSetNameMonsterList(c,0x3008)
	-- ①：从自己的手卡·场上·墓地让融合怪兽卡决定的融合素材怪兽回到持有者卡组，把以「元素英雄 新宇侠」为融合素材的那1只「元素英雄」融合怪兽无视召唤条件从额外卡组特殊召唤。（注意脚本缺陷[YGO402]：e1仅设置了SetCategory(CATEGORY_SPECIAL_SUMMON)，未包含CATEGORY_TODECK）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c35255456.target)
	e1:SetOperation(c35255456.activate)
	c:RegisterEffect(e1)
end
-- 素材筛选条件：可回到卡组且不受这张卡效果影响的卡。
function c35255456.filter1(c,e)
	return c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
-- 融合怪兽筛选条件：属于「元素英雄」系列、融合怪兽、素材列表包含「元素英雄 新宇侠」、可无视召唤条件特殊召唤且存在可用融合素材组合。
function c35255456.filter2(c,e,tp,m,chkf)
	-- 检查目标卡是否为以「元素英雄 新宇侠」为融合素材的「元素英雄」融合怪兽。
	return c:IsSetCard(0x3008) and c:IsType(TYPE_FUSION) and aux.IsMaterialListCode(c,89943723)
		and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and c:CheckFusionMaterial(m,nil,chkf,true)
end
-- ①效果的发动检查与操作信息设置（Target）函数。
function c35255456.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp|0x200
		-- 获取自己手卡·墓地·怪兽区域中所有可作为融合素材回卡组的卡。
		local mg=Duel.GetMatchingGroup(c35255456.filter1,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE,0,nil,e)
		-- 检查额外卡组是否存在可用当前素材无视召唤条件特殊召唤的对应「元素英雄」融合怪兽。
		return Duel.IsExistingMatchingCard(c35255456.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,chkf)
	end
	-- 设置连锁操作信息：预期从额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 需要给对方确认的素材筛选条件：位于手卡或场上里侧表示的卡。
function c35255456.cffilter(c)
	return c:IsLocation(LOCATION_HAND) or (c:IsLocation(LOCATION_MZONE) and c:IsFacedown())
end
-- ①效果的处理（Operation）函数。
function c35255456.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp|0x200
	-- 重新获取自己手卡·墓地·怪兽区域的可用素材，并对墓地卡附加王家长眠之谷（NecroValley）过滤。
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c35255456.filter1),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_MZONE,0,nil,e)
	-- 获取额外卡组中满足当前素材组合与特殊召唤条件的「元素英雄」融合怪兽集合。
	local sg=Duel.GetMatchingGroup(c35255456.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg,chkf)
	if sg:GetCount()>0 then
		-- 向自己发送提示信息：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 让玩家按照所选融合怪兽的素材要求从可用素材组中选择融合素材。
		local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf,true)
		local cf=mat:Filter(c35255456.cffilter,nil)
		if cf:GetCount()>0 then
			-- 若有来自手卡或场上里侧表示的素材，先展示给对方确认。
			Duel.ConfirmCards(1-tp,cf)
		end
		-- 将选中的融合素材回到持有者卡组并洗牌。（真实缺陷[YGO402]：e1的SetCategory仅设置了CATEGORY_SPECIAL_SUMMON而缺少CATEGORY_TODECK，且target也未声明CATEGORY_TODECK的OperationInfo；直接检查effect->category的效果或AI无法识别其含回卡组分类，应在SetCategory中补上CATEGORY_TODECK）
		Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		-- 将所选的「元素英雄」融合怪兽无视召唤条件以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)
	end
end
