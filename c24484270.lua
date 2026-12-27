--ジェムナイト・ファントムルーツ
-- 效果：
-- 「宝石」怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡连接召唤的场合才能发动。从卡组把1张「宝石骑士」卡加入手卡。
-- ②：支付1000基本分才能发动。自己的墓地·除外状态的怪兽作为融合素材回到卡组，把1只「宝石骑士」融合怪兽融合召唤。这个效果特殊召唤的怪兽在这个回合不能直接攻击。
function c24484270.initial_effect(c)
	-- 为这张卡添加连接召唤手续：「宝石」怪兽2只。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0x47),2,2)
	c:EnableReviveLimit()
	-- ①：这张卡连接召唤的场合才能发动。从卡组把1张「宝石骑士」卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(24484270,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,24484270)
	e1:SetCondition(c24484270.thcon)
	e1:SetTarget(c24484270.thtg)
	e1:SetOperation(c24484270.thop)
	c:RegisterEffect(e1)
	-- ②：支付1000基本分才能发动。自己的墓地·除外状态的怪兽作为融合素材回到卡组，把1只「宝石骑士」融合怪兽融合召唤。这个效果特殊召唤的怪兽在这个回合不能直接攻击。【缺陷警告 YGO384】：spop 中混合区域 LOCATION_GRAVE+LOCATION_REMOVED 非取对象结算未用 aux.NecroValleyFilter 过滤，在王家长眠之谷生效时仍会错误地把墓地怪兽洗回卡组作为融合素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(24484270,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,24484271)
	e2:SetCost(c24484270.spcost)
	e2:SetTarget(c24484270.sptg)
	e2:SetOperation(c24484270.spop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：检查这张卡是否是通过连接召唤登场的。
function c24484270.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 过滤函数：判定卡片是否为「宝石骑士」字段（0x1047）且可以加入手卡。
function c24484270.thfilter(c)
	return c:IsSetCard(0x1047) and c:IsAbleToHand()
end
-- ①效果的 Target 函数：检查卡组是否存在可加入手卡的「宝石骑士」卡并设置操作信息。
function c24484270.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1张可加入手卡的「宝石骑士」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c24484270.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组把1张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的 Operation 函数：从卡组选择1张「宝石骑士」卡加入手卡并给对方确认。
function c24484270.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向操作玩家发出提示信息：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组中选择1张可加入手卡的「宝石骑士」卡。
	local g=Duel.SelectMatchingCard(tp,c24484270.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡向对方玩家确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果的 Cost 函数：检查并支付1000基本分。
function c24484270.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否能支付1000基本分。
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让发动玩家支付1000基本分。
	Duel.PayLPCost(tp,1000)
end
-- 发动前素材过滤函数：判定卡片是否为位于墓地或表侧表示除外、可回到卡组的怪兽。
function c24484270.filter0(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- 结算时素材过滤函数：判定卡片是否为位于墓地或表侧表示除外、不受本效果免疫且可回到卡组的怪兽。
function c24484270.filter1(c,e)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsType(TYPE_MONSTER) and not c:IsImmuneToEffect(e) and c:IsAbleToDeck()
end
-- 融合怪兽过滤函数：判定额外卡组中的卡是否为「宝石骑士」融合怪兽、可按融合召唤特殊召唤且能用素材组 m 完成融合。
function c24484270.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x1047) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ②效果的 Target 函数：检查是否存在可利用自己墓地·除外怪兽（或连锁素材效果提供素材）融合召唤的「宝石骑士」融合怪兽，并设置操作信息。
function c24484270.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己墓地和除外区满足 filter0 的融合素材怪兽组。
		local mg1=Duel.GetMatchingGroup(c24484270.filter0,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil)
		-- 检查额外卡组是否存在可用 mg1 融合召唤的「宝石骑士」融合怪兽。
		local res=Duel.IsExistingMatchingCard(c24484270.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取当前玩家受到的「连锁素材」类替代融合素材效果。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 检查额外卡组是否存在可用连锁素材效果提供的 mg2 融合召唤的「宝石骑士」融合怪兽。
				res=Duel.IsExistingMatchingCard(c24484270.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置操作信息：预计从自己额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 设置操作信息：预计从自己墓地·除外区把1张以上卡回到卡组（CATEGORY_TODECK）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- ②效果的 Operation 函数：选取「宝石骑士」融合怪兽并将素材回到卡组（或适用连锁素材）进行融合召唤，并赋予不能直接攻击的限制。
function c24484270.spop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取自己墓地和除外区满足 filter1 的融合素材怪兽组。【真实缺陷 YGO384】：此处为含 LOCATION_GRAVE 的混合区域非取对象结算，但未用 aux.NecroValleyFilter(c24484270.filter1) 包装；王家长眠之谷的 disop 仅在参数严格等于 LOCATION_GRAVE 时自动无效，导致王家长眠之谷生效时玩家仍可将墓地怪兽作为融合素材洗回卡组。
	local mg1=Duel.GetMatchingGroup(c24484270.filter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,nil,e)
	-- 获取额外卡组中可用 mg1 融合召唤的「宝石骑士」融合怪兽组。
	local sg1=Duel.GetMatchingGroup(c24484270.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 获取当前玩家受到的「连锁素材」类效果。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 获取额外卡组中可用连锁素材效果提供的 mg2 融合召唤的「宝石骑士」融合怪兽组。
		sg2=Duel.GetMatchingGroup(c24484270.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向操作玩家发出提示信息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 若所选融合怪兽可用常规素材 mg1 召唤，且不存在可用的连锁素材方案（或玩家选择不使用连锁素材），则走常规回卡组融合分支。
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从 mg1 中为 tc 选择融合素材。
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 为被选作融合素材的卡播放对象选择提示动画（不取对象）。
			Duel.HintSelection(mat1)
			-- 将选中的融合素材以效果·融合素材原因洗回卡组。
			Duel.SendtoDeck(mat1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果处理，使素材回卡组与后续融合召唤视为不同时处理。
			Duel.BreakEffect()
			-- 以融合召唤方式将选中的「宝石骑士」融合怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 让玩家从连锁素材效果提供的 mg2 中为 tc 选择融合素材。
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		-- 这个效果特殊召唤的怪兽在这个回合不能直接攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc:CompleteProcedure()
	end
end
