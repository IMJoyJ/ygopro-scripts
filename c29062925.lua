--絵札融合
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从自己的手卡·场上把战士族·光属性的融合怪兽卡决定的融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。自己场上有「王后骑士」「卫兵骑士」「国王骑士」的其中任意种存在的场合，自己卡组的怪兽也能有最多1只作为融合素材。
function c29062925.initial_effect(c)
	-- 为卡片注册记述卡名列表：「王后骑士」(25652259)、「国王骑士」(64788463)、「卫兵骑士」(90876561)，供相关检索与支援效果识别。
	aux.AddCodeList(c,25652259,64788463,90876561)
	-- 这个卡名的卡在1回合只能发动1张。①：从自己的手卡·场上把战士族·光属性的融合怪兽卡决定的融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。自己场上有「王后骑士」「卫兵骑士」「国王骑士」的其中任意种存在的场合，自己卡组的怪兽也能有最多1只作为融合素材。【脚本缺陷提示】e1未声明CATEGORY_DECKDES且target未标注LOCATION_DECK的CATEGORY_TOGRAVE信息，会导致《灰流丽》无法连锁本卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,29062925+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c29062925.target)
	e1:SetOperation(c29062925.activate)
	c:RegisterEffect(e1)
end
-- 定义额外卡组融合条件过滤函数exconfilter：筛选表侧表示的「王后骑士」「国王骑士」或「卫兵骑士」。
function c29062925.exconfilter(c)
	return c:IsCode(25652259,64788463,90876561) and c:IsFaceup()
end
-- 定义判定函数excon：判断自己场上是否满足可使用卡组怪兽作为融合素材的条件。
function c29062925.excon(tp)
	-- 检查自己怪兽区是否存在至少1只满足exconfilter条件（表侧表示的三骑士之一）的怪兽。
	return Duel.IsExistingMatchingCard(c29062925.exconfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义素材过滤函数filter1：排除不受本魔法卡效果影响的怪兽，确保仅合法素材被送去墓地。
function c29062925.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 定义融合怪兽过滤函数filter2：筛选额外卡组中为光属性·战士族、满足连锁素材额外限制（如有）、能以此效果进行融合特殊召唤，且存在可用融合素材组合的融合怪兽。
function c29062925.filter2(c,e,tp,m,f,chkf)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_WARRIOR) and c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- 定义卡组素材过滤函数fexfilter：筛选卡组中可作为融合素材且能够送去墓地的怪兽卡。
function c29062925.fexfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToGrave()
end
-- 定义融合素材额外校验函数frcheck：限制所选素材组合（sg）中来自卡组（LOCATION_DECK）的怪兽最多1只。
function c29062925.frcheck(tp,sg,fc)
	return sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)<=1
end
-- 定义通用组合校验函数gcheck：配合FCheckAdditional限制选中的卡组怪兽数量不超过1只。
function c29062925.gcheck(sg)
	return sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)<=1
end
-- ①效果的发动检查与操作信息设置函数target：确认是否存在可融合召唤的光属性·战士族融合怪兽（包含满足条件时的卡组最多1只素材以及连锁素材效果），并设置特殊召唤操作信息。
function c29062925.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己通常可用于融合召唤的素材卡片组（手卡·场上及受额外融合素材效果影响的怪兽）。
		local mg1=Duel.GetFusionMaterial(tp)
		if c29062925.excon(tp) then
			-- 当自己场上存在三骑士之一时，从自己卡组获取所有可作为融合素材且可送去墓地的怪兽组mg2。
			local mg2=Duel.GetMatchingGroup(c29062925.fexfilter,tp,LOCATION_DECK,0,nil)
			if mg2:GetCount()>0 then
				mg1:Merge(mg2)
				-- 临时设置辅助变量aux.FCheckAdditional为frcheck，限制融合素材中最多包含1只卡组怪兽。
				aux.FCheckAdditional=c29062925.frcheck
				-- 临时设置辅助变量aux.GCheckAdditional为gcheck，在组合生成阶段同步限制卡组怪兽数量不超过1只。
				aux.GCheckAdditional=c29062925.gcheck
			end
		end
		-- 检查额外卡组是否存在至少1只满足filter2条件（可使用当前素材组mg1进行融合召唤）的光属性·战士族融合怪兽。
		local res=Duel.IsExistingMatchingCard(c29062925.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		-- 检查完毕后清空aux.FCheckAdditional，防止污染后续其他卡的融合素材校验。
		aux.FCheckAdditional=nil
		-- 检查完毕后清空aux.GCheckAdditional，防止污染后续其他卡的组合校验。
		aux.GCheckAdditional=nil
		if not res then
			-- 获取玩家可能受到的连锁素材（EFFECT_CHAIN_MATERIAL）效果ce。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 若常规素材无法融合召唤但存在连锁素材效果ce，则使用ce提供的素材组与额外限制重新检查额外卡组是否存在可融合召唤的目标。
				res=Duel.IsExistingMatchingCard(c29062925.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置操作信息：声明将从额外卡组特殊召唤1只怪兽。【脚本缺陷】此处未补充标注LOCATION_DECK的CATEGORY_TOGRAVE信息（且效果e1未设置CATEGORY_DECKDES），导致《灰流丽》无法识别并连锁此卡。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理函数activate：重新筛选可用融合素材（含满足条件时的卡组最多1只素材）及可选连锁素材，选择融合怪兽并完成素材送墓与融合召唤手续。
function c29062925.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取当前可用的常规融合素材卡片组，并过滤掉不受本效果影响的怪兽。
	local mg1=Duel.GetFusionMaterial(tp):Filter(c29062925.filter1,nil,e)
	local exmat=false
	if c29062925.excon(tp) then
		-- 若处理时自己场上存在表侧表示的三骑士之一，则从自己卡组获取符合fexfilter条件的可送墓怪兽组mg2。
		local mg2=Duel.GetMatchingGroup(c29062925.fexfilter,tp,LOCATION_DECK,0,nil)
		if mg2:GetCount()>0 then
			mg1:Merge(mg2)
			exmat=true
		end
	end
	if exmat then
		-- 在存在可用卡组素材时，临时设置aux.FCheckAdditional为frcheck以限制卡组素材最多1只。
		aux.FCheckAdditional=c29062925.frcheck
		-- 在存在可用卡组素材时，临时设置aux.GCheckAdditional为gcheck以同步限制卡组素材最多1只。
		aux.GCheckAdditional=c29062925.gcheck
	end
	-- 获取额外卡组中当前可使用素材组mg1融合召唤的所有光属性·战士族融合怪兽sg1。
	local sg1=Duel.GetMatchingGroup(c29062925.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	-- 清空aux.FCheckAdditional，恢复全局辅助校验状态。
	aux.FCheckAdditional=nil
	-- 清空aux.GCheckAdditional，恢复全局辅助校验状态。
	aux.GCheckAdditional=nil
	local mg2=nil
	local sg2=nil
	-- 获取玩家当前受到的连锁素材（EFFECT_CHAIN_MATERIAL）效果ce。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果ce，获取额外卡组中可使用ce素材组mg2融合召唤的所有光属性·战士族融合怪兽sg2。
		sg2=Duel.GetMatchingGroup(c29062925.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向自己（tp）发送提示信息，准备从额外卡组选择要特殊召唤的融合怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断所选融合怪兽是否采用本卡自身的融合处理路径（而非选择应用连锁素材效果ce）。
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			if exmat then
				-- 在存在可用卡组素材时，重新设置aux.FCheckAdditional为frcheck，确保选素材阶段卡组怪兽最多1只。
				aux.FCheckAdditional=c29062925.frcheck
				-- 在存在可用卡组素材时，重新设置aux.GCheckAdditional为gcheck，同步限制卡组怪兽最多1只。
				aux.GCheckAdditional=c29062925.gcheck
			end
			-- 让玩家从素材组mg1中为目标融合怪兽tc选择一组符合要求的融合素材mat1。
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			-- 选择素材结束后清空aux.FCheckAdditional。
			aux.FCheckAdditional=nil
			-- 选择素材结束后清空aux.GCheckAdditional。
			aux.GCheckAdditional=nil
			tc:SetMaterial(mat1)
			-- 【真缺陷 / YGO266】以效果·融合素材原因将所选融合素材mat1送去墓地（满足条件时其中可包含1只卡组怪兽）。错误原因：e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON，未包含CATEGORY_DECKDES，且target中的SetOperationInfo未标注LOCATION_DECK。实际影响：按《灰流丽》(c14558127)脚本逻辑，引擎无法识别本卡包含从卡组送墓的效果，导致《灰流丽》完全无法连锁本卡。正确思路：在e1:SetCategory补充CATEGORY_DECKDES（或在target中补充LOCATION_DECK相关SetOperationInfo，标准融合卡惯用CATEGORY_DECKDES）。
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果，使融合素材送墓与随后的融合怪兽特殊召唤视为不同时处理（符合官方裁定）。
			Duel.BreakEffect()
			-- 将选中的融合怪兽tc以融合召唤方式表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 若选择适用连锁素材效果ce，则从ce提供的素材组mg2中选择融合素材mat2并交给ce的Operation处理。
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
