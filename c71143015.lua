--究極融合
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己·对方的主要阶段才能发动。自己的手卡·场上·墓地的怪兽作为融合素材回到卡组，把以「青眼白龙」或「青眼究极龙」为融合素材的1只融合怪兽融合召唤。那之后，可以把最多有那些作为融合素材的场上的「青眼白龙」「青眼究极龙」数量的对方场上的表侧表示卡破坏。
function c71143015.initial_effect(c)
	-- 在卡上注册所记述的卡名「青眼白龙」（89631139）和「青眼究极龙」（23995346），供卡名记述检索与判定使用
	aux.AddCodeList(c,89631139,23995346)
	-- ①：自己·对方的主要阶段才能发动。自己的手卡·场上·墓地的怪兽作为融合素材回到卡组，把以「青眼白龙」或「青眼究极龙」为融合素材的1只融合怪兽融合召唤。那之后，可以把最多有那些作为融合素材的场上的「青眼白龙」「青眼究极龙」数量的对方场上的表侧表示卡破坏。（注：YGO402真实缺陷——SetCategory漏写了CATEGORY_DESTROY，尽管破坏为可选后续处理且发动时不设Destroy的OperationInfo，SetCategory仍应补全CATEGORY_DESTROY）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCountLimit(1,71143015+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c71143015.condition)
	e1:SetTarget(c71143015.target)
	e1:SetOperation(c71143015.activate)
	c:RegisterEffect(e1)
end
-- 定义发动条件函数condition，限定仅在自己或对方的主要阶段1或主要阶段2才能发动
function c71143015.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的决斗阶段
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
-- 定义融合素材过滤函数filter0：筛选怪兽卡、可作为融合素材、可回到卡组且不受本效果影响的卡
function c71143015.filter0(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
-- 定义可融合召唤的额外卡组怪兽过滤函数filter1：检查融合怪兽种类、素材表含「青眼白龙」或「青眼究极龙」、符合额外限制f及当前融合素材组合
function c71143015.filter1(c,e,tp,m,f,chkf)
	-- 检查卡片c是否为融合怪兽、融合素材记述中包含「青眼白龙」（89631139）或「青眼究极龙」（23995346），并满足连锁素材等附加筛选函数f
	if not (c:IsType(TYPE_FUSION) and (aux.IsMaterialListCode(c,89631139) or aux.IsMaterialListCode(c,23995346)) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	-- 临时设置全局附加融合素材检查函数aux.FCheckAdditional，优先使用目标融合怪兽自带的ultimate_fusion_check，否则使用c71143015.fcheck
	aux.FCheckAdditional=c.ultimate_fusion_check or c71143015.fcheck
	local res=c:CheckFusionMaterial(m,nil,chkf)
	-- 融合素材检查结束后立即清空全局变量aux.FCheckAdditional，避免污染后续其他融合判定
	aux.FCheckAdditional=nil
	return res
end
-- 定义附加融合素材检查函数fcheck：确认选定的素材组中至少包含作为该融合怪兽素材记述的「青眼白龙」或「青眼究极龙」
function c71143015.fcheck(tp,sg,fc)
	-- 判定素材组sg中是否存在融合卡名为「青眼白龙」（89631139）的卡且目标融合怪兽fc的素材表记载了该卡名
	return sg:IsExists(Card.IsFusionCode,1,nil,89631139) and aux.IsMaterialListCode(fc,89631139)
		-- 或者判定素材组sg中是否存在融合卡名为「青眼究极龙」（23995346）的卡且目标融合怪兽fc的素材表记载了该卡名
		or sg:IsExists(Card.IsFusionCode,1,nil,23995346) and aux.IsMaterialListCode(fc,23995346)
end
-- 定义target函数：检查常规手卡·场上·墓地素材或连锁素材效果下是否存在可融合召唤的怪兽，并登记特殊召唤操作信息
function c71143015.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取自己手卡、场上及墓地中所有符合filter0条件的候选融合素材组
		local mg=Duel.GetMatchingGroup(c71143015.filter0,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,nil,e)
		-- 检查自己额外卡组是否存在至少1只可以用上述素材融合召唤的符合filter1条件的怪兽
		local res=Duel.IsExistingMatchingCard(c71143015.filter1,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,nil,chkf)
		if not res then
			-- 检查当前玩家是否受到「连锁素材」等改变融合素材范围的全局效果影响
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg3=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 使用连锁素材效果指定的素材组mg3与限制函数mf，再次检查额外卡组是否存在可融合召唤的目标
				res=Duel.IsExistingMatchingCard(c71143015.filter1,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,mf,chkf)
			end
		end
		return res
	end
	-- 登记连锁操作信息：预计从自己额外卡组特殊召唤1只怪兽（因破坏取决于素材与可选处理，此处不登记CATEGORY_DESTROY的OperationInfo）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 定义desfilter函数：统计作为融合素材的卡中，融合卡名为「青眼白龙」或「青眼究极龙」且来自场上的卡
function c71143015.desfilter(c)
	return c:IsFusionCode(89631139,23995346) and c:IsOnField()
end
-- 定义效果处理函数activate：从手卡·场上·墓地（或连锁素材）把怪兽回卡组融合召唤目标怪兽，那之后按场上的「青眼白龙」「青眼究极龙」素材数量可选破坏对方场上表侧表示卡（注：YGO402真实缺陷——第111行调用Duel.Destroy但e1:SetCategory未包含CATEGORY_DESTROY）
function c71143015.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取受王家长眠之谷效果过滤后的自己手卡·场上·墓地候选融合素材组
	local mg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c71143015.filter0),tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,nil,e)
	-- 获取额外卡组中可使用常规素材组mg进行融合召唤的所有符合条件怪兽组sg1
	local sg1=Duel.GetMatchingGroup(c71143015.filter1,tp,LOCATION_EXTRA,0,nil,e,tp,mg,nil,chkf)
	local mg3=nil
	local sg2=nil
	local ct=0
	local spchk=0
	-- 获取当前玩家是否受到「连锁素材」等替换素材效果的影响
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg3=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果，获取额外卡组中可使用其素材组mg3与限制mf进行融合召唤的怪兽组sg2
		sg2=Duel.GetMatchingGroup(c71143015.filter1,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向自己发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 为所选的融合怪兽tc临时设置附加融合素材检查函数aux.FCheckAdditional
		aux.FCheckAdditional=tc.ultimate_fusion_check or c71143015.fcheck
		-- 判断所选怪兽是否走常规素材路径（若也在连锁素材候选内，则询问玩家是否使用连锁素材效果）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从常规候选素材mg中选择作为融合怪兽tc的融合素材mat1
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
			ct=mat1:FilterCount(c71143015.desfilter,nil)
			tc:SetMaterial(mat1)
			if mat1:IsExists(Card.IsFacedown,1,nil) then
				local cg=mat1:Filter(Card.IsFacedown,nil)
				-- 若所选素材中存在里侧表示的卡，向对方展示确认这些里侧卡
				Duel.ConfirmCards(1-tp,cg)
			end
			if mat1:Filter(c71143015.cfilter,nil):GetCount()>0 then
				local cg=mat1:Filter(c71143015.cfilter,nil)
				-- 若所选素材中存在墓地或场上表侧表示的卡，手动显示这些卡被选为对象的提示动画
				Duel.HintSelection(cg)
			end
			-- 以效果、融合素材原因将所选融合素材回到持有者卡组并洗切
			Duel.SendtoDeck(mat1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前处理使回卡组与随后的融合特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 以融合召唤方式将所选融合怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			spchk=1
		else
			-- 若走连锁素材路径，让玩家从连锁素材组mg3中选择融合素材mat2
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
			ct=mat2:FilterCount(c71143015.desfilter,nil)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
			spchk=1
		end
		tc:CompleteProcedure()
	end
	-- 融合处理结束后清空全局变量aux.FCheckAdditional
	aux.FCheckAdditional=nil
	-- 若本次有场上的「青眼白龙」「青眼究极龙」作为融合素材且成功融合召唤、对方场上存在表侧表示卡，询问是否破坏对方卡片
	if ct>0 and spchk>0 and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(71143015,0)) then  --"是否选对方的卡破坏？"
		-- 中断当前处理使融合召唤与随后的破坏处理视为不同时处理
		Duel.BreakEffect()
		-- 向自己发送选择提示：请选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让玩家从对方场上选择1至ct张表侧表示的卡作为破坏对象
		local dg=Duel.SelectMatchingCard(tp,Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,ct,nil)
		-- 对选中的对方表侧表示卡显示被选中的提示动画
		Duel.HintSelection(dg)
		-- 以效果原因破坏选中的对方表侧表示卡（缺陷/YGO402：e1:SetCategory未包含CATEGORY_DESTROY，应在e1初始化时补充CATEGORY_DESTROY以准确标记效果分类；破坏为可选后续分支，target不设OperationInfo本身符合规范）
		Duel.Destroy(dg,REASON_EFFECT)
	end
end
-- 定义cfilter辅助函数：判定卡片是否在墓地或为怪兽区表侧表示的卡，用于决定是否需要HintSelection
function c71143015.cfilter(c)
	return c:IsLocation(LOCATION_GRAVE) or (c:IsLocation(LOCATION_MZONE) and c:IsFaceup())
end
