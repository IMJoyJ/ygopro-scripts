--見えざる幽獄
-- 效果：
-- ①：可以从以下效果选择1个发动（这个卡名的以下效果1回合各能选择1次）。
-- ●自己场上有「不可见之手」怪兽存在的场合，以对方场上1张魔法·陷阱卡为对象才能发动。那张卡回到手卡。
-- ●自己的场上·墓地的怪兽作为融合素材除外，把1只「不可见之手」融合怪兽融合召唤。把原本持有者是对方的自己场上的表侧表示怪兽作为融合素材的场合，可以当作「不可见之手」怪兽使用。
local s,id,o=GetID()
-- 卡片初始效果注册：注册可二选一发动的自由时点速攻/陷阱发动效果 e1。
function s.initial_effect(c)
	-- ①：可以从以下效果选择1个发动（这个卡名的以下效果1回合各能选择1次）。●自己场上有「不可见之手」怪兽存在的场合，以对方场上1张魔法·陷阱卡为对象才能发动。那张卡回到手卡。●自己的场上·墓地的怪兽作为融合素材除外，把1只「不可见之手」融合怪兽融合召唤。把原本持有者是对方的自己场上的表侧表示怪兽作为融合素材的场合，可以当作「不可见之手」怪兽使用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetProperty(EFFECT_FLAG_FUSION_SUMMON|EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 弹回分支过滤函数：检查对方场上的卡是否为魔法或陷阱卡且能返回手卡。
function s.cfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- 融合素材过滤函数（场上）：检查场上怪兽是否可除外且不受本效果免疫影响。
function s.filter1(c,e)
	return c:IsOnField() and c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤函数：检查额外卡组的怪兽是否为「不可见之手」融合怪兽、可融合召唤且能用当前素材组完成融合。
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x1d3) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- 融合素材过滤函数（墓地）：检查墓地卡片是否为怪兽、可作为融合素材且能除外。
function s.filter3(c)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToRemove()
end
-- 融合字段追加目标过滤函数：限定为自己场上原本持有者是对手（Owner==1-tp）的表侧表示怪兽。
function s.ffilter(e,c)
	return c:IsFaceup() and c:GetOwner()==1-e:GetHandlerPlayer()
end
-- 【真实脚本缺陷 / YGO304】取对象效果 e1 带有 EFFECT_FLAG_CARD_TARGET 且 op==1 分支取对象，但 s.target 函数完全缺少 chkc 对象转移校验（if chkc then ... end）。当对方发动转移对象效果时，引擎调用 s.target(chkc) 不会返回合法性布尔值，而是误入正常选分支流程（甚至临时注册 EFFECT_ADD_FUSION_SETCODE、弹出选项框与重选对象）。应在函数开头补充 if chkc then return chkc:IsLocation(LOCATION_ONFIELD) and chkc:IsControler(1-tp) and s.cfilter(chkc) end。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 判定第一个选项（弹回魔陷）是否满足存在对方场上可回手魔陷卡的条件。
	local b1=Duel.IsExistingTarget(s.cfilter,tp,0,LOCATION_ONFIELD,1,nil)
		and (not e:IsCostChecked()
		-- 检查本回合是否未使用过弹回魔陷选项（FlagEffect 为 0）。
		or Duel.GetFlagEffect(tp,id)==0
			-- 检查自己怪兽区是否存在表侧表示的「不可见之手」怪兽。
			and Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsSetCard),tp,LOCATION_MZONE,0,1,nil,0x1d3))
	local chkf=tp
	-- 获取我方可用融合素材中在场上且符合 filter1（可除外、非免疫）的怪兽。
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 获取我方墓地中符合 filter3（怪兽、可作融合素材、可除外）的卡片组。
	local mg2=Duel.GetMatchingGroup(s.filter3,tp,LOCATION_GRAVE,0,nil)
	mg1:Merge(mg2)
	-- ●自己的场上·墓地的怪兽作为融合素材除外，把1只「不可见之手」融合怪兽融合召唤。把原本持有者是对方的自己场上的表侧表示怪兽作为融合素材的场合，可以当作「不可见之手」怪兽使用（含临时赋予 EFFECT_ADD_FUSION_SETCODE 以参与融合检查、选择选项与后续实际融合处理）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_ADD_FUSION_SETCODE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.ffilter)
	e1:SetValue(0x1d3)
	-- 临时向玩家 tp 注册字段追加效果 e1，使原本持有者是对方的自己表侧怪兽在本次检查中被视为「不可见之手」怪兽。
	Duel.RegisterEffect(e1,tp)
	-- 检查额外卡组是否存在可用当前素材组 mg1 融合召唤的「不可见之手」融合怪兽。
	local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
	if not res then
		-- 检查玩家 tp 是否受到连锁素材（GetChainMaterial）效果影响。
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			local mg3=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 若受到连锁素材影响，改用连锁素材提供的素材组与过滤函数再次检查是否存在可融合召唤的「不可见之手」融合怪兽。
			res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,mf,chkf)
		end
	end
	local b2=res
		and (not e:IsCostChecked()
		-- 检查本回合是否未使用过融合召唤选项（FlagEffect id+o 为 0）。
		or Duel.GetFlagEffect(tp,id+o)==0)
	e1:Reset()
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 or b2 then
		-- 让操作者在当前可发动的选项中选择要发动的效果（1=弹回魔陷，2=融合召唤）。
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,1),1},  --"让魔陷回到手卡"
			{b2,aux.Stringid(id,2),2})  --"融合召唤"
	end
	e:SetLabel(op)
	if op==1 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_TOHAND)
			e:SetProperty(EFFECT_FLAG_FUSION_SUMMON|EFFECT_FLAG_CARD_TARGET)
			-- 为玩家 tp 注册本回合的标识效果 id，记录弹回魔陷分支本回合已使用。
			Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
		end
		-- 向操作者发送选择提示信息：请选择要返回手牌的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
		-- 让操作者在对方场上选择1张魔法·陷阱卡作为效果对象。
		local g=Duel.SelectTarget(tp,s.cfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
		-- 设置连锁操作信息：预计将所选对象卡返回手卡。
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	elseif op==2 then
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON+CATEGORY_REMOVE)
			e:SetProperty(EFFECT_FLAG_FUSION_SUMMON)
			-- 为玩家 tp 注册本回合的标识效果 id+o，记录融合召唤分支本回合已使用。
			Duel.RegisterFlagEffect(tp,id+o,RESET_PHASE+PHASE_END,0,1)
		end
		-- 设置连锁操作信息：预计从额外卡组特殊召唤1只怪兽。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
		-- 设置连锁操作信息：预计从自己场上·墓地除外至少1张卡作为融合素材。
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_ONFIELD+LOCATION_GRAVE)
	end
end
-- e1 效果处理函数：按 Label 分别执行弹回对方魔陷或进行除外融合召唤。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		-- 获取弹回魔陷分支所指定的对象卡。
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToChain() then
			-- 以效果为原因将对象魔陷卡 tc 返回持有者手卡。
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
		end
	elseif e:GetLabel()==2 then
		-- ●自己的场上·墓地的怪兽作为融合素材除外，把1只「不可见之手」融合怪兽融合召唤。把原本持有者是对方的自己场上的表侧表示怪兽作为融合素材的场合，可以当作「不可见之手」怪兽使用。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_ADD_FUSION_SETCODE)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetTarget(s.ffilter)
		e1:SetValue(0x1d3)
		-- 在处理融合期间临时注册字段追加效果 e1，让原本持有者是对方的自己表侧怪兽可当作「不可见之手」怪兽作为素材。
		Duel.RegisterEffect(e1,tp)
		local chkf=tp
		-- 重新获取我方场上满足 filter1 条件的融合素材怪兽。
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
		-- 重新获取我方墓地满足 filter3 条件的融合素材怪兽。
		local mg2=Duel.GetMatchingGroup(s.filter3,tp,LOCATION_GRAVE,0,nil)
		mg1:Merge(mg2)
		-- 获取额外卡组中可用常规素材组 mg1 融合召唤的「不可见之手」融合怪兽集合 sg1。
		local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
		local mg3=nil
		local sg2=nil
		-- 检查结算时玩家 tp 是否受到连锁素材效果影响。
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			mg3=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 若存在连锁素材效果，获取其可用素材集合下能融合召唤的「不可见之手」融合怪兽集合 sg2。
			sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
		end
		if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
			local sg=sg1:Clone()
			if sg2 then sg:Merge(sg2) end
			-- 向操作者发送选择提示信息：请选择要特殊召唤的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tg=sg:Select(tp,1,1,nil)
			local tc=tg:GetFirst()
			-- 判断玩家选择的是使用常规除外素材组 sg1 融合，还是使用连锁素材效果 ce 的规则融合。
			if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
				-- 让操作者从素材组 mg1 中选择用于融合召唤 tc 的融合素材。
				local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
				tc:SetMaterial(mat1)
				-- 以效果·融合素材原因为名将选定的素材表侧表示除外。
				Duel.Remove(mat1,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				-- 中断当前效果处理（使除外素材与特殊召唤视为不同时处理）。
				Duel.BreakEffect()
				-- 从额外卡组将融合怪兽 tc 以融合召唤方式表侧表示特殊召唤。
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			elseif ce then
				-- 若选择连锁素材分支，则按连锁素材提供的素材组 mg3 选择融合素材。
				local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
				local fop=ce:GetOperation()
				fop(ce,e,tp,tc,mat2)
			end
			tc:CompleteProcedure()
		end
		e1:Reset()
	end
end
