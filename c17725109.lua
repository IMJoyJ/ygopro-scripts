--青眼龍轟臨
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：自己的卡组·墓地·除外状态的1只「青眼」怪兽守备表示特殊召唤。自己场上没有「青眼白龙」存在的场合，这个效果不是「青眼白龙」不能特殊召唤。这个回合，自己不是龙族怪兽不能从额外卡组特殊召唤。
-- ②：把墓地的这张卡除外才能发动。包含「青眼」怪兽的自己的手卡·场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
local s,id,o=GetID()
-- 注册卡片初始化效果：记载「青眼白龙」卡名，并分别注册①效果（发动特殊召唤）与②效果（墓地除外融合召唤），两者共用 1 回合 1 次的同名卡使用次数限制。
function s.initial_effect(c)
	-- 为这张卡记录关联卡名「青眼白龙」(89631139)。
	aux.AddCodeList(c,89631139)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：自己的卡组·墓地·除外状态的1只「青眼」怪兽守备表示特殊召唤（自己场上没有「青眼白龙」存在的场合，不是「青眼白龙」不能特殊召唤）。这个回合，自己不是龙族怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：把墓地的这张卡除外才能发动。包含「青眼」怪兽的自己的手卡·场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"融合召唤"
	e2:SetCategory(CATEGORY_FUSION_SUMMON+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	-- 设置②效果的发动代价为将墓地的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.fsptg)
	e2:SetOperation(s.fspop)
	c:RegisterEffect(e2)
end
-- ①效果特殊召唤筛选函数：先判断自己场上是否存在表侧表示的「青眼白龙」，再筛选出卡名含「青眼」(0xdd)、表侧或非公开状态、满足「场上已有青眼白龙或自身即为青眼白龙」且可守备表示特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	-- 检查自己场上（怪兽区或魔陷区）是否存在表侧表示的「青眼白龙」(89631139)。
	local sp=Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsCode),tp,LOCATION_ONFIELD,0,1,nil,89631139)
	return c:IsFaceupEx() and c:IsSetCard(0xdd)
		and (sp or c:IsCode(89631139))
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果发动目标检查函数：判断自己怪兽区有空位，且卡组·墓地·除外区存在满足条件的「青眼」怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己怪兽区是否有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己的卡组·墓地·除外区是否存在至少1只满足 spfilter 的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 登记本次连锁的操作信息为从自己卡组·墓地·除外区特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED)
end
-- ①效果处理函数：选择并守备表示特殊召唤满足条件的「青眼」怪兽，然后对己方注册直到回合结束不能从额外卡组特殊召唤龙族以外怪兽的自肃效果。（存在 YGO356 缺陷：第41行早退 return 会跳过尾部自肃注册）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- [静态诊断YGO356-确认真实脚本缺陷] 此处 `if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end` 顶层早退会直接跳过第47–54行的回合自肃 Duel.RegisterEffect(e1,tp)。按官方 FAQ 裁定，无论特殊召唤是否成功，只要①效果发动与效果未被无效，「这个回合，自己不是龙族怪兽不能从额外卡组特殊召唤」的自肃都必须适用；应改为 `if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then ... end` 包裹前半段特召处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向操作玩家发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己的卡组·墓地·除外区（经王家长眠之谷过滤器检查）选择1只满足条件的「青眼」怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧守备表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
	-- 这个回合，自己不是龙族怪兽不能从额外卡组特殊召唤。（注册影响己方玩家直到回合结束的额外卡组特殊召唤限制效果）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将龙族以外额外卡组特殊召唤限制效果 e1 注册到己方玩家 tp 上，持续至本回合结束。
	Duel.RegisterEffect(e1,tp)
end
-- 自肃限制判断函数：拦截所有非龙族且来自额外卡组的特殊召唤。
function s.splimit(e,c)
	return not c:IsRace(RACE_DRAGON) and c:IsLocation(LOCATION_EXTRA)
end
-- 融合素材过滤函数1：排除不受本效果影响的卡。
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 融合怪兽筛选函数2：判断是否为可进行融合召唤且能用指定素材组 m 满足融合素材条件的融合怪兽。
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- 额外融合条件检查函数：确保所选融合素材组 sg 中至少包含1只「青眼」(0xdd)怪兽。
function s.fcheck(tp,sg,fc)
	return sg:IsExists(Card.IsFusionSetCard,1,nil,0xdd)
end
-- ②效果目标检查函数：校验己方是否存在可用常规融合素材（或连锁素材）并包含「青眼」怪兽来融合召唤的融合怪兽，然后登记操作信息。
function s.fsptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己当前可用于融合召唤的素材卡片组（手卡·场上怪兽等）。
		local mg1=Duel.GetFusionMaterial(tp)
		-- 临时设置全局辅助回调 aux.FCheckAdditional 为 s.fcheck，以强制要求融合素材包含「青眼」怪兽。
		aux.FCheckAdditional=s.fcheck
		-- 检查自己额外卡组是否存在可用 mg1 完成融合召唤且满足条件的融合怪兽。
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		-- 清除全局辅助回调 aux.FCheckAdditional，避免污染后续其他融合判定。
		aux.FCheckAdditional=nil
		if not res then
			-- 检查玩家是否受到「连锁素材」等替代融合素材的效果影响。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 在连锁素材分支下检查额外卡组是否存在可融合召唤的融合怪兽。
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 登记本次连锁的操作信息为从自己额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理函数：收集不受本效果影响的可用素材组与可能存在的连锁素材组，选择1只融合怪兽并决定素材与送墓方式，最后执行融合召唤并完成正规召唤程序。
function s.fspop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取自己可用的融合素材组，并过滤掉不受本效果影响的卡。
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 临时设置 aux.FCheckAdditional 为 s.fcheck，限定素材必须包含「青眼」怪兽。
	aux.FCheckAdditional=s.fcheck
	-- 获取额外卡组中当前可用常规素材 mg1 融合召唤的全部融合怪兽。
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	-- 清除 aux.FCheckAdditional。
	aux.FCheckAdditional=nil
	local mg2=nil
	local sg2=nil
	-- 检查玩家当前是否受到「连锁素材」等替代素材效果影响。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 获取额外卡组中可通过连锁素材效果融合召唤的全部融合怪兽。
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向操作玩家发送选择提示信息：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断所选融合怪兽是否采用常规融合分支（存在于 sg1 中，且不存在于 sg2 或玩家选择不使用连锁素材效果）。
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 再次临时设置 aux.FCheckAdditional 为 s.fcheck，确保手动选择素材时包含「青眼」怪兽。
			aux.FCheckAdditional=s.fcheck
			-- 让操作玩家从素材组 mg1 中为目标融合怪兽 tc 选择融合素材。
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			-- 清除 aux.FCheckAdditional。
			aux.FCheckAdditional=nil
			tc:SetMaterial(mat1)
			-- 将所选融合素材以效果·素材·融合为原因送去墓地。
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果处理，使素材送墓与融合召唤视为不同时处理。
			Duel.BreakEffect()
			-- 将融合怪兽 tc 以表侧表示融合召唤到自己场上。
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		elseif ce then
			-- 在连锁素材分支下，让操作玩家从连锁素材组 mg2 中为目标融合怪兽 tc 选择融合素材。
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
