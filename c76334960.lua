--召喚魔術－「杯」
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己的场上、墓地或除外状态有「阿莱斯特」怪兽存在的场合，可以从以下效果选择1个发动。
-- ●自己的手卡·场上的怪兽1只和自己卡组的怪兽1只作为融合素材除外，把1只「召唤兽」融合怪兽融合召唤。
-- ●自己场上的怪兽1只和对方场上的表侧表示怪兽1只作为融合素材除外，把1只「召唤兽」融合怪兽融合召唤。
local s,id,o=GetID()
-- 初始化卡片效果，注册「召唤魔术-「杯」」的魔法卡发动效果 e1
function s.initial_effect(c)
	-- 【效果】这个卡名的卡在1回合只能发动1张。①：自己的场上、墓地或除外状态有「阿莱斯特」怪兽存在的场合，可以从以下效果选择1个发动。●自己的手卡·场上的怪兽1只和自己卡组的怪兽1只作为融合素材除外，把1只「召唤兽」融合怪兽融合召唤。●自己场上的怪兽1只和对方场上的表侧表示怪兽1只作为融合素材除外，把1只「召唤兽」融合怪兽融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数 s.cfilter：检查卡片是否为表侧表示（含墓地·表侧除外）的「阿莱斯特」（0x1e1）字段卡（注：未显式限定 TYPE_MONSTER，在墓地或除外区若存在「阿莱斯特」魔法·陷阱卡可能被误计入）
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x1e1)
end
-- 发动条件函数 s.condition：检查自己怪兽区、墓地或除外状态是否存在满足 s.cfilter 条件的「阿莱斯特」卡
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己的怪兽区域、墓地或除外状态是否存在至少1张表侧表示的「阿莱斯特」卡
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil)
end
-- 融合素材过滤函数 s.fmfilter1（对应第1个选项）：检查自己可用的融合素材卡不受此效果影响且可以被除外
function s.fmfilter1(c,e)
	return not c:IsImmuneToEffect(e) and c:IsAbleToRemove()
end
-- 融合素材过滤函数 s.fmfilter2（对应第2个选项）：检查自己可用的融合素材卡位于怪兽区域、不受此效果影响且可以被除外
function s.fmfilter2(c,e)
	return c:IsLocation(LOCATION_MZONE) and not c:IsImmuneToEffect(e)
		and c:IsAbleToRemove()
end
-- 卡组融合素材过滤函数 s.dmfilter（对应第1个选项）：检查卡组中的卡是否为怪兽、可以作为融合素材且可以被除外
function s.dmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToRemove()
end
-- 对方怪兽过滤函数 s.cmfilter（对应第2个选项）：检查对方怪兽区域的卡是否为表侧表示、可以作为融合素材、可以被除外且不受此效果影响
function s.cmfilter(c,e)
	return c:IsFaceup() and c:IsCanBeFusionMaterial() and c:IsAbleToRemove()
		and not c:IsImmuneToEffect(e)
end
-- 第1个选项的融合怪兽过滤函数 s.fspfilter1：检查额外卡组中的卡是否为满足连锁素材附加条件 f 的「召唤兽」（0xf4）融合怪兽，且可以按融合召唤方式特殊召唤
function s.fspfilter1(c,e,tp,m,f,chkf)
	if not (c:IsType(TYPE_FUSION) and c:IsSetCard(0xf4) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	-- 临时设置全局附加融合素材检查回调 aux.FCheckAdditional 为 s.fcheck1（限定为自己手卡·场上1只与卡组1只的组合）
	aux.FCheckAdditional=s.fcheck1
	local res=c:CheckFusionMaterial(m,nil,chkf)
	-- 检查完毕后清空全局附加融合素材检查回调 aux.FCheckAdditional，避免影响其他卡片的融合判定
	aux.FCheckAdditional=nil
	return res
end
-- 第2个选项的融合怪兽过滤函数 s.fspfilter2：检查额外卡组中的卡是否为满足连锁素材附加条件 f 的「召唤兽」（0xf4）融合怪兽，且可以按融合召唤方式特殊召唤
function s.fspfilter2(c,e,tp,m,f,chkf)
	if not (c:IsType(TYPE_FUSION) and c:IsSetCard(0xf4) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	-- 临时设置全局附加融合素材检查回调 aux.FCheckAdditional 为 s.fcheck2（限定为自己场上1只与对方场上1只的组合）
	aux.FCheckAdditional=s.fcheck2
	local res=c:CheckFusionMaterial(m,nil,chkf)
	-- 检查完毕后清空全局附加融合素材检查回调 aux.FCheckAdditional，避免影响其他卡片的融合判定
	aux.FCheckAdditional=nil
	return res
end
-- 第1个选项的融合素材组合校验函数 s.fcheck1：要求所选素材中恰好1张来自手卡或场上，且恰好1张来自卡组
function s.fcheck1(tp,sg,fc)
	return sg:FilterCount(Card.IsLocation,nil,LOCATION_HAND+LOCATION_ONFIELD)==1
		and sg:FilterCount(Card.IsLocation,nil,LOCATION_DECK)==1
end
-- 第2个选项的融合素材组合校验函数 s.fcheck2：要求所选素材中恰好1张由自己控制，且恰好1张由对方控制
function s.fcheck2(tp,sg,fc)
	return sg:FilterCount(Card.IsControler,nil,tp)==1
		and sg:FilterCount(Card.IsControler,nil,1-tp)==1
end
-- 效果对象/发动检查函数 s.target：分别计算两个融合分支是否可行（含连锁素材兼容），并在发动时让玩家选择其中1个分支并记录到 Label
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local chkf=tp
	-- 获取自己可用的基础融合素材组，并按 s.fmfilter1 过滤出不受此效果影响且可除外的卡，作为第1个选项的素材候选
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.fmfilter1,nil,e)
	-- 获取自己卡组中满足 s.dmfilter 的怪兽卡组，准备并入第1个选项的素材候选 mg1
	local mg2=Duel.GetMatchingGroup(s.dmfilter,tp,LOCATION_DECK,0,nil)
	mg1:Merge(mg2)
	-- 获取自己可用的基础融合素材组，并按 s.fmfilter2 过滤出位于怪兽区域、不受此效果影响且可除外的卡，作为第2个选项的素材候选
	local mg3=Duel.GetFusionMaterial(tp):Filter(s.fmfilter2,nil,e)
	-- 获取对方怪兽区域中满足 s.cmfilter 的表侧表示怪兽组，准备并入第2个选项的素材候选 mg3
	local mg4=Duel.GetMatchingGroup(s.cmfilter,tp,0,LOCATION_MZONE,nil,e)
	mg3:Merge(mg4)
	-- 检查自己额外卡组是否存在满足 s.fspfilter1 且可使用 mg1 完成第1分支融合召唤的「召唤兽」融合怪兽
	local res1=Duel.IsExistingMatchingCard(s.fspfilter1,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
	if not res1 then
		-- 若常规素材无法完成第1分支融合召唤，获取当前玩家受到的连锁素材类效果（如「连锁素材」）
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			local mg5=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 在存在连锁素材效果的场合，改用其提供的素材组 mg5 与附加条件 mf 重新检查第1分支能否融合召唤
			res1=Duel.IsExistingMatchingCard(s.fspfilter1,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg5,mf,chkf)
		end
	end
	-- 检查自己额外卡组是否存在满足 s.fspfilter2 且可使用 mg3 完成第2分支融合召唤的「召唤兽」融合怪兽
	local res2=Duel.IsExistingMatchingCard(s.fspfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,nil,chkf)
	if not res2 then
		-- 若常规素材无法完成第2分支融合召唤，获取当前玩家受到的连锁素材类效果
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			local mg6=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 在存在连锁素材效果的场合，改用其提供的素材组 mg6 与附加条件 mf 重新检查第2分支能否融合召唤
			res2=Duel.IsExistingMatchingCard(s.fspfilter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg6,mf,chkf)
		end
	end
	if chk==0 then return res1 or res2 end
	-- 通过 aux.SelectFromOptions 让玩家从当前可执行的融合分支（手卡·场上+卡组，或自己场上+对方场上）中选择1个
	local op=aux.SelectFromOptions(tp,
			{res1,aux.Stringid(id,1),1},  --"手卡场上卡组融合"
			{res2,aux.Stringid(id,2),2})  --"自己对方场上融合"
	e:SetLabel(op)
	-- 设置操作信息：预计从自己额外卡组特殊召唤1只融合怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数 s.activate：依据发动时记录的分支重新收集融合素材与可融合召唤怪兽（兼容连锁素材），选择怪兽与素材后将其除外并融合召唤
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	local mg1=Group.CreateGroup()
	local sg1=Group.CreateGroup()
	if e:GetLabel()==1 then
		-- 第1分支：重新获取自己可用的融合素材并按 s.fmfilter1 过滤出不受此效果影响且可除外的卡
		mg1=Duel.GetFusionMaterial(tp):Filter(s.fmfilter1,nil,e)
		-- 第1分支：重新获取自己卡组中满足 s.dmfilter 的可除外融合素材怪兽
		local mg2=Duel.GetMatchingGroup(s.dmfilter,tp,LOCATION_DECK,0,nil)
		mg1:Merge(mg2)
		-- 第1分支：从自己额外卡组筛选可使用 mg1 融合召唤的「召唤兽」融合怪兽集合 sg1
		sg1=Duel.GetMatchingGroup(s.fspfilter1,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	elseif e:GetLabel()==2 then
		-- 第2分支：重新获取自己可用的融合素材并按 s.fmfilter2 过滤出怪兽区域中不受此效果影响且可除外的卡
		mg1=Duel.GetFusionMaterial(tp):Filter(s.fmfilter2,nil,e)
		-- 第2分支：重新获取对方怪兽区域中满足 s.cmfilter 的表侧表示可除外融合素材怪兽
		local mg2=Duel.GetMatchingGroup(s.cmfilter,tp,0,LOCATION_MZONE,nil,e)
		mg1:Merge(mg2)
		-- 第2分支：从自己额外卡组筛选可使用 mg1 融合召唤的「召唤兽」融合怪兽集合 sg1
		sg1=Duel.GetMatchingGroup(s.fspfilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	end
	local mg2=nil
	local sg2=nil
	-- 获取当前玩家受到的连锁素材类效果，用于处理是否适用替代素材与替代融合操作
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		if e:GetLabel()==1 then
			-- 第1分支下若存在连锁素材效果，筛选可使用其素材组 mg2 与条件 mf 融合召唤的「召唤兽」融合怪兽集合 sg2
			sg2=Duel.GetMatchingGroup(s.fspfilter1,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
		elseif e:GetLabel()==2 then
			-- 第2分支下若存在连锁素材效果，筛选可使用其素材组 mg2 与条件 mf 融合召唤的「召唤兽」融合怪兽集合 sg2
			sg2=Duel.GetMatchingGroup(s.fspfilter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
		end
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向玩家发出选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断是否采用常规融合路径：所选怪兽属于 sg1，且不属于连锁素材集合 sg2（或玩家选择不使用连锁素材效果）
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
			if e:GetLabel()==1 then
				-- 第1分支：为即将执行的融合素材选择临时设置附加校验 s.fcheck1（手卡·场上1只+卡组1只）
				aux.FCheckAdditional=s.fcheck1
			elseif e:GetLabel()==2 then
				-- 第2分支：为即将执行的融合素材选择临时设置附加校验 s.fcheck2（自己1只+对方1只）
				aux.FCheckAdditional=s.fcheck2
			end
			-- 让玩家从常规素材候选 mg1 中选择融合成目标怪兽 tc 所需的融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			-- 融合素材选择完成后清空全局附加校验 aux.FCheckAdditional
			aux.FCheckAdditional=nil
			tc:SetMaterial(mat1)
			-- 将选中的融合素材以表侧表示按效果·融合素材原因除外
			Duel.Remove(mat1,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断效果处理，使素材除外与后续的融合召唤视为不同时处理
			Duel.BreakEffect()
			-- 以融合召唤方式把所选「召唤兽」融合怪兽表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		elseif ce then
			-- 若选用连锁素材路径，让玩家从连锁素材效果提供的素材组 mg2 中选择融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
