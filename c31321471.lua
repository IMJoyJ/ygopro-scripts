--白鴉の魔女の幻姿
local s,id,o=GetID()
-- 初始化卡片效果：注册融合召唤幻想魔族怪兽的发动效果(e1)以及发动被对方无效时盖放并弹回对方全场的效果(e2/e3)
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己的场上·额外卡组的怪兽作为融合素材送去墓地，把1只幻想魔族融合怪兽融合召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(s.negreg)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡的发动被对方无效的场合才能发动。墓地的这张卡在自己场上盖放，对方场上的卡全部回到手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_CHAIN_NEGATED)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_CUSTOM+id)
	e3:SetCondition(s.setcon2)
	c:RegisterEffect(e3)
end
-- ①效果的代价回调：在卡片发动时注册监听自身连锁是否被对方无效的连续效果
function s.negreg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	local c=e:GetHandler()
	-- （辅助监听逻辑：检测这张卡的发动是否被对方无效，以便触发后续②效果。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_NEGATED)
	e1:SetLabelObject(e)
	e1:SetOperation(s.negcheck)
	e1:SetReset(RESET_CHAIN)
	-- 为自己注册持续至本连锁结束的连锁无效检测效果
	Duel.RegisterEffect(e1,tp)
end
-- 连锁无效检查回调：若这张卡的发动被对方无效，则注册在连锁结束时触发自定义事件的效果
function s.negcheck(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	-- 获取引发连锁无效的原因效果和执行无效的玩家
	local de,dp=Duel.GetChainInfo(ev,CHAININFO_DISABLE_REASON,CHAININFO_DISABLE_PLAYER)
	if rp==tp and de and dp==1-tp and re==te then
		-- （辅助监听逻辑：当这张卡的发动被对方无效时，在连锁结束时抛出自定义事件以触发②效果。）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_END)
		e1:SetOperation(s.negevent)
		e1:SetLabelObject(te)
		-- 为自己注册在连锁结束时触发自定义事件的连续效果
		Duel.RegisterEffect(e1,tp)
	end
end
-- 连锁结束回调：触发自定义事件通知这张卡发动被无效，随后重置自身
function s.negevent(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	-- 触发自定义事件EVENT_CUSTOM+id，传递被无效的效果信息
	Duel.RaiseEvent(te:GetHandler(),EVENT_CUSTOM+id,te,0,tp,tp,0)
	e:Reset()
end
-- 过滤函数：筛选额外卡组中可作为融合素材送去墓地且不受此卡效果影响的怪兽
function s.filter0(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeFusionMaterial() and c:IsAbleToGrave() and not c:IsImmuneToEffect(e)
end
-- 过滤函数：筛选场上可用作融合素材且不受此卡效果影响的怪兽
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e) and c:IsOnField()
end
-- 过滤函数：筛选可使用给定素材池融合召唤的幻想魔族融合怪兽
function s.filter2(c,e,tp,m,f,chkf)
	if not (c:IsType(TYPE_FUSION) and c:IsRace(RACE_ILLUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	return c:CheckFusionMaterial(m,nil,chkf)
end
-- ①效果的发动检查与信息设置：结合场上、额外卡组及连锁素材效果检查能否融合召唤幻想魔族怪兽
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取并筛选自己场上可作为融合素材的怪兽
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
		-- 获取自己额外卡组中可作为融合素材送去墓地的怪兽
		local mg2=Duel.GetMatchingGroup(s.filter0,tp,LOCATION_EXTRA,0,nil,e)
		mg1:Merge(mg2)
		-- 检查是否存在可使用场上与额外卡组素材融合召唤的幻想魔族融合怪兽
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取当前对己方生效的连锁融合素材效果（如「连锁素材」）
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg3=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 检查是否存在可使用连锁素材效果融合召唤的幻想魔族融合怪兽
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg3,mf,chkf)
			end
		end
		return res
	end
	-- 设置当前连锁包含从额外卡组特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理：选择融合怪兽并从场上·额外卡组送墓素材将其融合召唤，之后施加手卡·墓地怪兽发动限制
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取并筛选自己场上可作为融合素材的怪兽
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 获取自己额外卡组中可作为融合素材送去墓地的怪兽
	local mg2=Duel.GetMatchingGroup(s.filter0,tp,LOCATION_EXTRA,0,nil,e)
	mg1:Merge(mg2)
	-- 获取可通过常规融合方式召唤的幻想魔族融合怪兽集合
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg3=nil
	local sg2=nil
	-- 获取当前对己方生效的连锁融合素材效果
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg3=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 获取可通过连锁素材效果召唤的幻想魔族融合怪兽集合
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 向玩家发送选择要特殊召唤的融合怪兽的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断所选融合怪兽是否采用常规融合素材流程而非连锁素材效果
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家选择用于此次融合召唤的融合素材
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 将所选融合素材作为融合召唤送去墓地
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 插入处理断点，使送墓素材与特殊召唤融合怪兽视为不同时处理
			Duel.BreakEffect()
			-- 将所选幻想魔族融合怪兽表侧表示融合召唤到自己场上
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		elseif ce then
			-- 让玩家依照连锁素材效果选择融合素材
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡的发动后，直到回合结束时自己不能把手卡·墓地的幻想魔族以外的怪兽的效果发动。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己注册持续至回合结束的怪兽效果发动限制
	Duel.RegisterEffect(e1,tp)
end
-- 发动限制过滤：禁止发动位于手卡或墓地的非幻想魔族怪兽的效果
function s.aclimit(e,re,tp)
	local c=re:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and not c:IsRace(RACE_ILLUSION) and c:IsLocation(LOCATION_HAND+LOCATION_GRAVE)
end
-- ②效果（连锁被无效时）的发动条件：确认此卡由自己发动且因对方效果导致发动被无效并送墓
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取导致连锁被无效的原因效果和玩家
	local de,dp=Duel.GetChainInfo(ev,CHAININFO_DISABLE_REASON,CHAININFO_DISABLE_PLAYER)
	return rp==tp and de and dp==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		and e:GetHandler()==re:GetHandler() and e:GetHandler():GetReasonEffect()==de
end
-- ②效果（自定义事件分支）的发动条件：确认事件源为自身且无记录的原因效果
function s.setcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c==re:GetHandler() and c:GetReasonEffect()==nil
end
-- ②效果的发动检查与信息设置：确认自身可盖放且对方场上有可回手卡的卡
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取对方场上所有可以返回手卡的卡（排除自身）
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,e:GetHandler())
	if chk==0 then return c:IsSSetable()
		and g:GetCount()>0 end
	-- 设置当前连锁包含使墓地的这张卡离墓的操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
	-- 设置当前连锁包含将对方场上全部卡放回手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- ②效果的处理：确认自身在连锁中且不受王家长眠之谷影响，盖放自身后将对方场上全部卡放回手卡
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否仍与连锁保持联系且不受王家长眠之谷效果影响
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c)
		-- 将墓地的这张卡盖放到自己的魔法与陷阱区域并检查是否成功
		and Duel.SSet(tp,c)~=0 then
		-- 获取对方场上所有可以返回手卡的卡
		local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,nil)
		-- 将对方场上的这些卡全部以效果放回手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
