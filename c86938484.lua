--シャドール・ネフィリム
-- 效果：
-- 反转怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。自己的手卡·场上的怪兽作为融合素材，把1只「影依」融合怪兽融合召唤。
-- ②：这张卡在墓地存在的场合才能发动。从自己的手卡·场上（表侧表示）把1张「影依」卡送去墓地，这张卡特殊召唤。
function c86938484.initial_effect(c)
	c:EnableReviveLimit()
	-- 反转怪兽2只（定义该连接怪兽的连接召唤素材条件，要求正好2只反转怪兽）。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkType,TYPE_FLIP),2,2)
	-- ①：自己主要阶段才能发动。自己的手卡·场上的怪兽作为融合素材，把1只「影依」融合怪兽融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(86938484,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,86938484)
	e1:SetTarget(c86938484.sptg)
	e1:SetOperation(c86938484.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合才能发动。从自己的手卡·场上（表侧表示）把1张「影依」卡送去墓地，这张卡特殊召唤。【缺陷/YGO402】e2在spop2中以REASON_EFFECT效果原因调用了Duel.SendtoGrave送墓「影依」卡，但e2:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE，应改为CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(86938484,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,86938485)
	e2:SetTarget(c86938484.sptg2)
	e2:SetOperation(c86938484.spop2)
	c:RegisterEffect(e2)
end
-- 融合素材过滤函数：排除不受当前融合效果e影响的怪兽。
function c86938484.spfilter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤函数：筛选「影依」（0x9d）融合怪兽，需满足额外限制f（如有）、能被融合特殊召唤，且当前素材组mg可组成其合法融合素材。
function c86938484.spfilter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x9d) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ①效果发动条件检测：检查自己的手卡·场上素材（以及连锁素材等额外效果提供的素材）能否融合召唤出额外卡组1只「影依」融合怪兽，并设置特殊召唤操作信息。
function c86938484.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取玩家tp可用的常规融合素材卡片组（手卡·场上怪兽及受额外融合素材效果影响的卡）。
		local mg1=Duel.GetFusionMaterial(tp)
		-- 检查额外卡组是否存在可用mg1进行融合召唤的「影依」融合怪兽。
		local res=Duel.IsExistingMatchingCard(c86938484.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 若常规素材无法融合，获取玩家tp受到的连锁素材类效果（EFFECT_CHAIN_MATERIAL）。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 使用连锁素材效果提供的素材组mg2和限制条件mf检查是否能融合召唤「影依」融合怪兽。
				res=Duel.IsExistingMatchingCard(c86938484.spfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置从自己额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果处理：收集常规素材及连锁素材效果提供的可融合「影依」融合怪兽，由玩家选择1只并选择是否使用连锁素材进行融合召唤（常规流程送墓素材、BreakEffect后融合召唤；连锁素材流程调用对应Operation），最后完成正规召唤手续。
function c86938484.spop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取玩家tp可用且不受本效果免疫影响的常规融合素材。
	local mg1=Duel.GetFusionMaterial(tp):Filter(c86938484.spfilter1,nil,e)
	-- 筛选出额外卡组中可用常规素材mg1融合召唤的「影依」融合怪兽组sg1。
	local sg1=Duel.GetMatchingGroup(c86938484.spfilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 检查玩家tp是否存在可用的连锁素材类效果。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 筛选出额外卡组中可用连锁素材mg2融合召唤的「影依」融合怪兽组sg2。
		sg2=Duel.GetMatchingGroup(c86938484.spfilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 提示玩家tp选择要特殊召唤的融合怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断是否走常规融合流程（选中的怪兽在sg1中，且不存在连锁素材选项或玩家选择不使用连锁素材）。
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家tp从常规素材mg1中选择目标融合怪兽tc所需的融合素材。
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 以效果、融合素材原因将所选素材送去墓地。
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果处理，使之后的特殊召唤视为与素材送墓不同时处理。
			Duel.BreakEffect()
			-- 将选中的融合怪兽tc以融合召唤方式表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 让玩家tp从连锁素材mg2中选择目标融合怪兽tc所需的融合素材。
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
-- ②效果送墓卡过滤函数：筛选自己手卡或场上表侧表示、可送去墓地的「影依」卡，且其离开后自己场上仍有可用怪兽区（用于特召自身）。
function c86938484.cfilter(c,tp)
	-- 判定卡片位于手卡或为表侧表示、属于「影依」（0x9d）、能被送去墓地，且该卡离场后tp的怪兽区有空位。
	return (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsSetCard(0x9d) and c:IsAbleToGrave() and Duel.GetMZoneCount(tp,c)>0
end
-- ②效果发动检测与信息设置：检查自身能否从墓地特殊召唤以及手卡·场上是否存在满足cfilter条件的「影依」卡。
function c86938484.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己手卡·场上是否存在至少1张满足cfilter条件的「影依」卡。
		and Duel.IsExistingMatchingCard(c86938484.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil,tp) end
	-- 设置将墓地中的这张卡特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果处理：从自己手卡·场上（表侧表示）选1张「影依」卡以效果原因送去墓地，确认实际送墓且位于墓地后将墓地中的自身表侧表示特殊召唤。【缺陷/YGO402】本函数以REASON_EFFECT调用Duel.SendtoGrave，但e2的SetCategory未包含CATEGORY_TOGRAVE。
function c86938484.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家tp选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡·场上选择1张满足cfilter条件的「影依」卡。
	local tg=Duel.SelectMatchingCard(tp,c86938484.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil,tp)
	local c=e:GetHandler()
	local tc=tg:GetFirst()
	-- 以效果原因将选中的「影依」卡送去墓地，并检查实际送墓数量非0且已进入墓地。【缺陷/YGO402】所属发动型效果e2的SetCategory仅含CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE；由于这是效果送墓而非cost，应补充CATEGORY_TOGRAVE以免影响依赖分类检测的卡片或裁定判定。
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE)
		and c:IsRelateToEffect(e) then
		-- 若这张卡仍与效果关联，则将其从墓地表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
