--DDヴァイス・テュポーン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤成功时，把自己场上1只「DD」怪兽解放才能发动。从卡组把1只7星「DDD」怪兽特殊召唤。
-- ②：这张卡被送去墓地的回合的自己主要阶段才能发动。8星以上的「DDD」融合怪兽卡决定的包含这张卡的融合素材怪兽从自己墓地除外，把那1只融合怪兽从额外卡组融合召唤。
function c59123937.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡召唤成功时，把自己场上1只「DD」怪兽解放才能发动。从卡组把1只7星「DDD」怪兽特殊召唤。（缺陷：spcost可能解放额外怪兽区EMZ的怪兽而未检查主要怪兽区空位，sptg使用GetLocationCount>-1会在满场时误判并空发）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(59123937,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,59123937)
	e1:SetCost(c59123937.spcost)
	e1:SetTarget(c59123937.sptg)
	e1:SetOperation(c59123937.spop)
	c:RegisterEffect(e1)
	-- 登记这张卡被送去墓地的回合的标记（通过不入连锁且不会被无效的持续触发效果在送墓时注册持续至回合结束的FlagEffect）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetOperation(c59123937.regop)
	c:RegisterEffect(e2)
	-- ②：这张卡被送去墓地的回合的自己主要阶段才能发动。8星以上的「DDD」融合怪兽卡决定的包含这张卡的融合素材怪兽从自己墓地除外，把那1只融合怪兽从额外卡组融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(59123937,1))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,59123938)
	e1:SetCondition(c59123937.condition)
	e1:SetTarget(c59123937.target)
	e1:SetOperation(c59123937.operation)
	c:RegisterEffect(e1)
end
-- ①效果的Cost函数：检查并选择自己场上1只「DD」怪兽解放作为发动代价（未配合GetMZoneCount检查解放后是否能腾出主要怪兽区空位）
function c59123937.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价可行性检查：确认自己场上至少存在1只可解放的「DD」怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,nil,0xaf) end
	-- 让自己在场上选择1只「DD」怪兽作为解放代价
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,nil,0xaf)
	-- 以代价原因解放选中的怪兽
	Duel.Release(g,REASON_COST)
end
-- 特殊召唤过滤函数：判定卡片是否为可以特殊召唤的7星「DDD」怪兽
function c59123937.spfilter(c,e,tp)
	return c:IsLevel(7) and c:IsSetCard(0x10af) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的Target函数：检查卡组是否存在可特召的7星「DDD」怪兽及空位并设置操作信息（缺陷：使用GetLocationCount>-1未考虑额外怪兽区EMZ怪兽被解放时不腾出主要怪兽区空位）
function c59123937.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：检查解放后怪兽区空位（真实缺陷[YGO355]：spcost可能选中并解放额外怪兽区EMZ的「DD」怪兽，在主要怪兽区5格全满时解放EMZ怪兽并不会腾出主要怪兽区空位，此处使用Duel.GetLocationCount(tp,LOCATION_MZONE)>-1会误判为有空位而允许发动，导致结算时spop因GetLocationCount<1直接空发；应联动spcost与Duel.GetMZoneCount(tp,c)>0校验解放后确有可用主要怪兽区空位）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 确认自己卡组至少存在1只符合spfilter条件的怪兽
		and Duel.IsExistingMatchingCard(c59123937.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预期从自己卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果的Operation函数：确认怪兽区有空位后从卡组选择1只7星「DDD」怪兽表侧特殊召唤
function c59123937.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己主要怪兽区域空位不足1则直接终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 向自己显示选择提示文字：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从卡组选择1只符合spfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c59123937.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 送墓登记处理：给自身注册持续到本回合结束阶段的FlagEffect，供②效果确认本回合是否送墓
function c59123937.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:RegisterFlagEffect(59123937,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 融合素材过滤函数（Target检查用）：判定墓地卡片是否为可作为融合素材且可除外的怪兽
function c59123937.filter0(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToRemove()
end
-- 融合素材过滤函数（Operation处理用）：判定墓地卡片是否为可作为融合素材、可除外且不受本效果免疫影响的怪兽
function c59123937.filter1(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤函数：判定额外卡组怪兽是否为8星以上的「DDD」融合怪兽、可融合召唤、满足素材条件且额外卡组有出场位置
function c59123937.filter2(c,e,tp,m,f,gc,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x10af)
		and c:IsLevelAbove(8) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,gc,chkf)
		-- 检查自己场上是否存在可让该融合怪兽从额外卡组特殊召唤的可用空位
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ②效果的Condition函数：检查这张卡是否带有本回合送去墓地的FlagEffect标记
function c59123937.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(59123937)~=0
end
-- ②效果的Target函数：校验墓地融合素材（必须包含自身）或连锁素材效果下是否存在可融合召唤的8星以上「DDD」融合怪兽，并设置特殊召唤和除外的操作信息
function c59123937.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		local chkf=tp
		-- 获取自己墓地所有满足filter0条件的候选融合素材怪兽
		local mg1=Duel.GetMatchingGroup(c59123937.filter0,tp,LOCATION_GRAVE,0,nil)
		-- 检查自己额外卡组是否存在可用mg1且必须包含自身完成融合召唤的8星以上「DDD」融合怪兽
		local res=Duel.IsExistingMatchingCard(c59123937.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,c,chkf)
		if not res then
			-- 获取当前玩家受到的连锁素材类替代融合素材效果
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 使用连锁素材效果提供的素材组和过滤条件再次检查是否存在可融合召唤的怪兽
				res=Duel.IsExistingMatchingCard(c59123937.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,c,chkf)
			end
		end
		return res
	end
	-- 设置连锁操作信息：预期从额外卡组特殊召唤1只怪兽（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 设置连锁操作信息：预期将墓地中的这张卡除外（CATEGORY_REMOVE）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,c,1,tp,LOCATION_GRAVE)
end
-- ②效果的Operation函数：确认自身仍关联且不受免疫影响后，筛选可融合召唤的8星以上「DDD」融合怪兽，按普通墓地除外或连锁素材方式选择素材并执行融合召唤
function c59123937.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local chkf=tp
	if not c:IsRelateToEffect(e) or c:IsImmuneToEffect(e) then return end
	-- 获取自己墓地所有满足filter1条件（含不免疫检查）的可用融合素材怪兽
	local mg1=Duel.GetMatchingGroup(c59123937.filter1,tp,LOCATION_GRAVE,0,nil,e)
	-- 获取自己额外卡组中可用mg1且包含自身进行融合召唤的怪兽集合
	local sg1=Duel.GetMatchingGroup(c59123937.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,c,chkf)
	local mg2=nil
	local sg2=nil
	-- 获取当前玩家受到的连锁素材类替代融合素材效果
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 获取使用连锁素材效果提供的素材组与过滤条件可融合召唤的怪兽集合
		sg2=Duel.GetMatchingGroup(c59123937.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,c,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向自己显示选择提示文字：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断是否采用常规墓地除外分支：若tc在sg1中，且不在sg2中或玩家拒绝使用连锁素材效果则进入常规融合
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从墓地素材mg1中选择必须包含自身在内的tc的融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,c,chkf)
			tc:SetMaterial(mat1)
			-- 将选中的融合素材从墓地表侧表示除外，原因同时包含效果、素材与融合
			Duel.Remove(mat1,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断效果处理，使除外素材与融合召唤视为不同时处理
			Duel.BreakEffect()
			-- 以融合召唤方式将选中的8星以上「DDD」融合怪兽从额外卡组表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 若选择连锁素材分支，让玩家从ce提供的素材组mg2中选择必须包含自身在内的tc的融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,c,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
