--吸光融合
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是「宝石骑士」怪兽不能特殊召唤。
-- ①：从卡组把1张「宝石骑士」卡加入手卡。那之后，以下效果可以适用。
-- ●自己的手卡·场上的怪兽作为融合素材除外，把1只「宝石骑士」融合怪兽融合召唤。
function c71422989.initial_effect(c)
	-- ①：从卡组把1张「宝石骑士」卡加入手卡。那之后，以下效果可以适用。●自己的手卡·场上的怪兽作为融合素材除外，把1只「宝石骑士」融合怪兽融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,71422989+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c71422989.cost)
	e1:SetTarget(c71422989.target)
	e1:SetOperation(c71422989.activate)
	c:RegisterEffect(e1)
	-- 注册自定义特殊召唤活动计数器（71422989），用于追踪本回合是否特殊召唤过非「宝石骑士」怪兽。【静态提示 / YGO346】过滤函数 c71422989.counterfilter 未校验 c:IsFaceup()；按 OCG 裁定里侧特召的怪兽不具备公开字段信息，严格来说建议补充 c:IsFaceup() 以免里侧特殊召唤「宝石骑士」怪兽时计数漏记
	Duel.AddCustomActivityCounter(71422989,ACTIVITY_SPSUMMON,c71422989.counterfilter)
end
-- 特殊召唤计数器过滤函数：返回该卡是否属于「宝石骑士」（0x1047）字段（缺 c:IsFaceup() 校验，见第16行 YGO346 说明）
function c71422989.counterfilter(c)
	return c:IsSetCard(0x1047)
end
-- cost函数：检查本回合尚未特殊召唤过「宝石骑士」以外的怪兽，并施加本回合只能特殊召唤「宝石骑士」怪兽的誓约限制
function c71422989.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认玩家tp本回合非「宝石骑士」怪兽的特殊召唤活动计数为0
	if chk==0 then return Duel.GetCustomActivityCount(71422989,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是「宝石骑士」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c71422989.splimit)
	-- 为玩家tp注册持续到回合结束时的不能特殊召唤限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 限制过滤函数：禁止特殊召唤不带「宝石骑士」（0x1047）字段的怪兽
function c71422989.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x1047)
end
-- 检索过滤函数：卡组中可加入手卡的「宝石骑士」卡
function c71422989.filter(c)
	return c:IsSetCard(0x1047) and c:IsAbleToHand()
end
-- target函数：检查卡组是否存在可加入手卡的「宝石骑士」卡并设置操作信息
function c71422989.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认卡组至少有1张可加入手卡的「宝石骑士」卡
	if chk==0 then return Duel.IsExistingMatchingCard(c71422989.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 融合素材过滤：可以除外且不受此卡效果影响的怪兽
function c71422989.filter1(c,e)
	return c:IsAbleToRemove() and not c:IsImmuneToEffect(e)
end
-- 融合怪兽过滤：额外卡组中满足条件、可融合召唤且能以现有素材完成融合的「宝石骑士」融合怪兽
function c71422989.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0x1047) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- activate操作：从卡组把1张「宝石骑士」卡加入手卡，那之后可选择是否将自己手卡·场上的怪兽作为融合素材除外并融合召唤1只「宝石骑士」融合怪兽（兼容连锁素材）
function c71422989.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择要加入手牌的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从卡组选择1张可加入手卡的「宝石骑士」卡
	local g=Duel.SelectMatchingCard(tp,c71422989.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选卡片以效果原因加入己方手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开展示刚加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
		local chkf=tp
		-- 获取己方可用的融合素材并过滤出可除外且不受此效果影响的卡
		local mg1=Duel.GetFusionMaterial(tp):Filter(c71422989.filter1,nil,e)
		-- 获取额外卡组中可使用mg1素材融合召唤的「宝石骑士」融合怪兽
		local sg1=Duel.GetMatchingGroup(c71422989.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
		local mg2=nil
		local sg2=nil
		-- 检查玩家是否受到【连锁素材】等替代融合素材效果的影响
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			mg2=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 获取额外卡组中可使用替代融合素材mg2融合召唤的「宝石骑士」融合怪兽
			sg2=Duel.GetMatchingGroup(c71422989.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
		end
		-- 若存在可融合召唤的怪兽且玩家选择适用融合效果，则继续执行融合召唤流程
		if (sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0)) and Duel.SelectYesNo(tp,aux.Stringid(71422989,0)) then  --"是否把「宝石骑士」融合怪兽融合召唤"
			-- 中断效果处理，使检索与后续融合召唤视为不同时处理
			Duel.BreakEffect()
			local sg=sg1:Clone()
			if sg2 then sg:Merge(sg2) end
			-- 向己方玩家发送选择要特殊召唤的融合怪兽的提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tg=sg:Select(tp,1,1,nil)
			local tc=tg:GetFirst()
			-- 判断走常规除外融合分支还是【连锁素材】等替代素材分支
			if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or not Duel.SelectYesNo(tp,ce:GetDescription())) then
				-- 让玩家从mg1中选择选定融合怪兽tc所需的融合素材
				local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
				tc:SetMaterial(mat1)
				-- 将所选融合素材以表侧表示除外（原因包含效果、素材与融合）
				Duel.Remove(mat1,POS_FACEUP,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				-- 中断效果处理，使除外素材与特殊召唤融合怪兽视为不同时处理
				Duel.BreakEffect()
				-- 将融合怪兽tc以融合召唤方式表侧表示特殊召唤到自己场上
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			else
				-- 在连锁素材分支下，让玩家从替代素材组mg2中选择融合素材
				local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
				local fop=ce:GetOperation()
				fop(ce,e,tp,tc,mat2)
			end
			tc:CompleteProcedure()
		end
	end
end
