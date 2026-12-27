--烙印融合
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
-- ①：自己的手卡·卡组·场上的怪兽2只作为融合素材，把以「阿不思的落胤」为融合素材的1只融合怪兽融合召唤。
function c44362883.initial_effect(c)
	-- 在卡片上记录关联卡名「阿不思的落胤」（68468459）
	aux.AddCodeList(c,68468459)
	-- ①：自己的手卡·卡组·场上的怪兽2只作为融合素材，把以「阿不思的落胤」为融合素材的1只融合怪兽融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,44362883+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c44362883.cost)
	e1:SetTarget(c44362883.target)
	e1:SetOperation(c44362883.activate)
	c:RegisterEffect(e1)
	-- 注册自定义操作计数器（44362883），记录本回合是否从额外卡组特殊召唤过非融合怪兽（注：YGO346提示counterfilter缺少IsFaceup()，但此处限定的是从额外卡组特召且判定融合怪兽卡种TYPE_FUSION，并非里侧非公开的属性/种族/字段，属保守静态提示/误报，无需强加IsFaceup）
	Duel.AddCustomActivityCounter(44362883,ACTIVITY_SPSUMMON,c44362883.counterfilter)
end
-- 计数器过滤函数：放行非从额外卡组特殊召唤的怪兽，或属于融合怪兽的卡
function c44362883.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_FUSION)
end
-- 发动代价函数：检查本回合未曾从额外卡组特殊召唤非融合怪兽，并注册本回合禁止从额外卡组特殊召唤非融合怪兽的誓约效果
function c44362883.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自定义计数器44362883的计数是否为0（即本回合未从额外卡组特召过非融合怪兽）
	if chk==0 then return Duel.GetCustomActivityCount(44362883,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c44362883.splimit)
	-- 向自己注册持续到回合结束时的誓约效果e1（禁止从额外卡组特殊召唤非融合怪兽）
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制函数：禁止从额外卡组特殊召唤不是融合怪兽的怪兽
function c44362883.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION)
end
-- 卡组融合素材过滤函数：筛选卡组中可作为融合素材且可送去墓地的怪兽
function c44362883.filter0(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToGrave()
end
-- 效果免疫过滤函数：排除不受本效果影响的手卡·场上融合素材
function c44362883.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤函数：检查是否是记录「阿不思的落胤」为素材、满足额外条件且当前可用素材集m合法融合召唤的融合怪兽
function c44362883.filter2(c,e,tp,m,f,chkf)
	-- 检查c是否为融合怪兽、卡表素材列表含「阿不思的落胤」(68468459)且满足外部限定函数f
	if not (c:IsType(TYPE_FUSION) and aux.IsMaterialListCode(c,68468459) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	-- 临时设置全局融合素材额外校验函数aux.FCheckAdditional（优先使用融合怪兽自定义branded_fusion_check，否则使用c44362883.fcheck）
	aux.FCheckAdditional=c.branded_fusion_check or c44362883.fcheck
	local res=c:CheckFusionMaterial(m,nil,chkf)
	-- 融合素材合法性检测结束后清空全局aux.FCheckAdditional，防止污染后续判定
	aux.FCheckAdditional=nil
	return res
end
-- 默认额外素材校验函数：素材数量不超过2只，且包含融合卡名视为「阿不思的落胤」(68468459)的怪兽
function c44362883.fcheck(tp,sg,fc)
	return sg:GetCount()<=2 and sg:IsExists(Card.IsFusionCode,1,nil,68468459)
end
-- 发动目标函数：合并手卡·场上与卡组可用融合素材，检查额外卡组是否存在可融合召唤的目标融合怪兽（兼顾连锁素材效果）
function c44362883.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己手卡·场上可用作融合素材的卡片组mg1
		local mg1=Duel.GetFusionMaterial(tp)
		-- 获取自己卡组中满足filter0条件的可用融合素材卡片组mg2
		local mg2=Duel.GetMatchingGroup(c44362883.filter0,tp,LOCATION_DECK,0,nil)
		mg1:Merge(mg2)
		-- 检查自己额外卡组是否存在至少1只满足filter2条件的融合怪兽
		local res=Duel.IsExistingMatchingCard(c44362883.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 检查自己是否受到连锁素材类效果影响（ce）
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 在连锁素材效果提供的素材组mg2与限制mf下，再次检查额外卡组是否存在可融合召唤的融合怪兽
				res=Duel.IsExistingMatchingCard(c44362883.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 设置当前连锁的特殊召唤操作信息（预计从额外卡组特殊召唤1只）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：按常规流程（手卡·场上·卡组送墓）或连锁素材流程执行融合召唤并完成正规召唤手续
function c44362883.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取自己手卡·场上不受本效果免疫影响的可融合素材卡片组mg1
	local mg1=Duel.GetFusionMaterial(tp):Filter(c44362883.filter1,nil,e)
	-- 获取自己卡组中满足filter0条件的可融合素材卡片组mg2
	local mg2=Duel.GetMatchingGroup(c44362883.filter0,tp,LOCATION_DECK,0,nil)
	mg1:Merge(mg2)
	-- 筛选自己额外卡组中可用mg1合法融合召唤的融合怪兽集合sg1
	local sg1=Duel.GetMatchingGroup(c44362883.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg3=nil
	local sg2=nil
	-- 检查自己是否受到连锁素材类效果影响（ce）
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg3=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 在连锁素材效果提供的素材组mg3与限制mf下，筛选额外卡组中可融合召唤的融合怪兽集合sg2
		sg2=Duel.GetMatchingGroup(c44362883.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向控制者发送提示信息：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断所选融合怪兽tc是否走常规融合流程（在sg1中且不适用或玩家放弃使用连锁素材效果ce）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 临时设置全局融合素材额外校验函数aux.FCheckAdditional以约束所选素材
			aux.FCheckAdditional=tc.branded_fusion_check or c44362883.fcheck
			-- 让控制者从合并后的素材组mg1中为tc选择合法融合素材mat1
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			-- 融合素材选择结束后清空全局aux.FCheckAdditional
			aux.FCheckAdditional=nil
			tc:SetMaterial(mat1)
			-- 以融合素材效果原因将选中的融合素材mat1送去墓地
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果处理（使素材送墓与后续融合召唤视为不同时处理）
			Duel.BreakEffect()
			-- 将融合怪兽tc以融合召唤方式表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 在连锁素材分支中，让控制者从mg3中为tc选择合法融合素材mat2
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
