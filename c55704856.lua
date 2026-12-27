--サイバーロード・フュージョン
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从自己场上以及除外的自己怪兽之中让融合怪兽卡决定的融合素材怪兽回到持有者卡组，把以「电子龙」怪兽为融合素材的那1只融合怪兽从额外卡组融合召唤。这个回合，这个效果特殊召唤的怪兽以外的自己怪兽不能攻击。
function c55704856.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：从自己场上以及除外的自己怪兽之中让融合怪兽卡决定的融合素材怪兽回到持有者卡组，把以「电子龙」怪兽为融合素材的那1只融合怪兽从额外卡组融合召唤。（注意：filter0/filter1缺少TYPE_MONSTER校验，详见第15/18行）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,55704856+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c55704856.target)
	e1:SetOperation(c55704856.activate)
	c:RegisterEffect(e1)
end
-- 【真缺陷 / YGO318】融合素材候选过滤函数filter0被用于LOCATION_MZONE+LOCATION_REMOVED，但缺少c:IsType(TYPE_MONSTER)校验；ocgcore的card::is_can_be_fusion_material并不自动过滤魔法・陷阱卡（直接返回TRUE），表侧除外的魔陷卡可能误入候选素材组。应补上c:IsType(TYPE_MONSTER)
function c55704856.filter0(c)
	return (c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) and c:IsCanBeFusionMaterial() and c:IsAbleToDeck()
end
-- 【真缺陷 / YGO318】效果处理阶段的融合素材候选过滤函数filter1同样被用于LOCATION_MZONE+LOCATION_REMOVED，缺少c:IsType(TYPE_MONSTER)校验；ocgcore的card::is_can_be_fusion_material不检查怪兽类型，表侧除外的魔陷卡可能误入候选素材组（同文件未使用的filter3反而写了该校验）。应补上c:IsType(TYPE_MONSTER)
function c55704856.filter1(c,e)
	return (c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) and c:IsCanBeFusionMaterial() and c:IsAbleToDeck() and not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤函数：检查额外卡组中的卡是否为以「电子龙」（0x1093）为融合素材、满足额外条件f且能以融合召唤方式特殊召唤的融合怪兽
function c55704856.filter2(c,e,tp,m,f,chkf)
	-- 判断是否为融合怪兽、素材列表含「电子龙」（0x1093）字段且满足可选过滤函数f
	if not (c:IsType(TYPE_FUSION) and aux.IsMaterialListSetCard(c,0x1093) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	-- 临时设置融合素材追加校验函数为该融合怪兽自定义的cyber_fusion_check或默认fcheck
	aux.FCheckAdditional=c.cyber_fusion_check or c55704856.fcheck
	local res=c:CheckFusionMaterial(m,nil,chkf)
	-- 融合素材检查完毕后清空aux.FCheckAdditional全局钩子
	aux.FCheckAdditional=nil
	return res
end
-- 未使用的辅助过滤函数（死代码）：检查怪兽卡能否作为融合素材且可返回卡组
function c55704856.filter3(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToDeck()
end
-- 默认融合素材追加校验：要求所选素材组中至少包含1只「电子龙」（0x1093）字段的怪兽
function c55704856.fcheck(tp,sg,fc)
	return sg:IsExists(Card.IsFusionSetCard,1,nil,0x1093)
end
-- 发动条件与目标检查函数：收集自己场上和除外的融合素材（含连锁素材ce的情况），判断能否融合召唤符合条件的融合怪兽
function c55704856.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 从自己怪兽区与除外区收集满足filter0条件的候选融合素材组mg
		local mg=Duel.GetMatchingGroup(c55704856.filter0,tp,LOCATION_MZONE+LOCATION_REMOVED,0,nil)
		-- 从Duel.GetFusionMaterial获取额外合法融合素材并排除手卡后得到mg2
		local mg2=Duel.GetFusionMaterial(tp):Filter(aux.NOT(Card.IsLocation),nil,LOCATION_HAND)
		mg:Merge(mg2)
		-- 判断额外卡组是否存在可用mg融合召唤的符合条件的融合怪兽
		local res=Duel.IsExistingMatchingCard(c55704856.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg,nil,chkf)
		if not res then
			-- 检查自己是否受到连锁素材（如连锁素材效果）的影响
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg3=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 在受连锁素材影响时，重新判断能否用ce提供的素材组mg3融合召唤符合条件的融合怪兽
				res=Duel.IsExistingMatchingCard(c55704856.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,mf,chkf)
			end
		end
		return res
	end
	-- 登记特殊召唤操作信息：预计从额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：执行融合素材返回卡组与融合召唤，并施加本回合其他怪兽不能攻击的限制
function c55704856.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 从自己怪兽区与除外区收集满足filter1（不免疫本效果）条件的候选融合素材组mg
	local mg=Duel.GetMatchingGroup(c55704856.filter1,tp,LOCATION_MZONE+LOCATION_REMOVED,0,nil,e)
	-- 获取Duel.GetFusionMaterial提供的素材并排除手卡后合并入mg
	local mg2=Duel.GetFusionMaterial(tp):Filter(aux.NOT(Card.IsLocation),nil,LOCATION_HAND)
	mg:Merge(mg2)
	-- 筛选额外卡组中可用mg融合召唤的融合怪兽组sg1
	local sg1=Duel.GetMatchingGroup(c55704856.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg,nil,chkf)
	local mg3=nil
	local sg2=nil
	-- 获取当前生效的连锁素材效果ce
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg3=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 若存在连锁素材效果ce，筛选可用mg3融合召唤的融合怪兽组sg2
		sg2=Duel.GetMatchingGroup(c55704856.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向自己提示选择要融合召唤的融合怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 为所选融合怪兽tc设置临时融合素材追加校验aux.FCheckAdditional
		aux.FCheckAdditional=tc.cyber_fusion_check or c55704856.fcheck
		-- 若选用本卡常规融合方式（而非连锁素材方式）则进入该分支
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从mg中选择tc的融合素材
			local mat=Duel.SelectFusionMaterial(tp,tc,mg,nil,chkf)
			tc:SetMaterial(mat)
			if mat:IsExists(Card.IsFacedown,1,nil) then
				local cg=mat:Filter(Card.IsFacedown,nil)
				-- 若素材中包含里侧表示的卡，向对方展示确认
				Duel.ConfirmCards(1-tp,cg)
			end
			if mat:Filter(c55704856.cfilter,nil):GetCount()>0 then
				local cg=mat:Filter(c55704856.cfilter,nil)
				-- 若素材中包含除外区或场上表侧表示的卡，为其显示选择提示动画
				Duel.HintSelection(cg)
			end
			-- 将融合素材洗切返回持有者卡组（原因包含效果、融合素材）
			Duel.SendtoDeck(mat,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果，使素材回卡组与后续融合召唤视为不同时处理
			Duel.BreakEffect()
			-- 将所选融合怪兽以融合召唤方式表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		else
			-- 若使用连锁素材分支，则从mg3中选择融合素材并交由ce的操作函数处理
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
		local fid=e:GetHandler():GetFieldID()
		tc:RegisterFlagEffect(55704856,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,fid)
		-- 这个回合，这个效果特殊召唤的怪兽以外的自己怪兽不能攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetProperty(EFFECT_FLAG_OATH)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetTarget(c55704856.ftarget)
		e1:SetLabel(fid)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 为自己注册本回合生效的禁止攻击字段效果e1
		Duel.RegisterEffect(e1,tp)
	end
	-- 处理结束时清空aux.FCheckAdditional全局钩子
	aux.FCheckAdditional=nil
end
-- 提示过滤函数：判定卡是否位于除外区或为怪兽区表侧表示
function c55704856.cfilter(c)
	return c:IsLocation(LOCATION_REMOVED) or (c:IsLocation(LOCATION_MZONE) and c:IsFaceup())
end
-- 攻击限制目标函数：筛选出没有本次特殊召唤对应FlagLabel标记的其他自己怪兽
function c55704856.ftarget(e,c)
	return e:GetLabel()~=c:GetFlagEffectLabel(55704856)
end
