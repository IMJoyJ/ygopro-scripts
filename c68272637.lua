--方界覚
local s,id,o=GetID()
-- 初始化卡片效果，注册发动时卡组堆墓（e1）、丢手卡放置方界指示物并封锁攻击与效果（e2）以及监听「方界」怪兽特殊召唤并触发融合召唤（e30/e3）的效果。
function s.initial_effect(c)
	-- ①：作为这张卡发动时的效果处理，可以从卡组把1张「方界」卡送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：1回合1次，丢弃1张手卡才能发动。选对方场上1只表侧表示怪兽放置1个方界指示物。有方界指示物放置的怪兽不能攻击，效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.ctcost)
	e2:SetTarget(s.cttg)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)
	-- ③效果的触发监听效果：每当自己场上有表侧表示的「方界」怪兽特殊召唤时触发，用于在当前时点或连锁结束时发出自定义事件以供融合召唤效果发动。
	local e30=Effect.CreateEffect(c)
	e30:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e30:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e30:SetCode(EVENT_SPSUMMON_SUCCESS)
	e30:SetRange(LOCATION_SZONE)
	e30:SetCondition(s.regcon)
	e30:SetOperation(s.regop)
	c:RegisterEffect(e30)
	-- ③：自己场上有「方界」怪兽特殊召唤的场合才能发动。从自己的手卡·场上把「方界」融合怪兽卡决定的融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_CUSTOM+id)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(s.fspcon)
	e3:SetTarget(s.fsptg)
	e3:SetOperation(s.fspop)
	c:RegisterEffect(e3)
end
s.counter_add_list={0x1038}
s.mentioned_counter={[0x1038]=true}
-- 过滤卡组中可以送去墓地的「方界」卡。
function s.filter(c)
	return c:IsSetCard(0xe3) and c:IsAbleToGrave()
end
-- ①效果的处理函数，卡组存在「方界」卡时询问玩家是否把其中1张送去墓地。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中所有可送去墓地的「方界」卡。
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_DECK,0,nil)
	-- 判断卡组是否存在可送墓的「方界」卡，并询问玩家是否选择送去墓地。
	if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		-- 发送提示消息，引导玩家选择要送去墓地的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将选中的1张「方界」卡以效果原因送去墓地。
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end
-- 支付②效果的发动代价，检查并从手卡丢弃1张卡。
function s.ctcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己手卡存在至少1张可丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家从手卡选择1张可丢弃的卡作为代价丢弃。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 过滤表侧表示且可以放置1个方界指示物的怪兽。
function s.ctfilter(c)
	return c:IsFaceup() and c:IsCanAddCounter(0x1038,1)
end
-- ②效果的发动条件检查，确认对方场上存在符合条件的怪兽并登记放置指示物的操作信息。
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区是否存在至少1只可放置方界指示物的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.ctfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向引擎登记此效果将放置1个方界指示物的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x1038)
end
-- ②效果的处理函数，选定对方场上1只怪兽放置方界指示物，并为其附加不能攻击与效果无效的效果。
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 发送提示消息，引导玩家选择要放置指示物的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)  --"请选择要放置指示物的卡"
	-- 让玩家从对方怪兽区选择1只可放置方界指示物的表侧表示怪兽。
	local g=Duel.SelectMatchingCard(tp,s.ctfilter,tp,0,LOCATION_MZONE,1,1,nil)
	if g:GetCount()>0 then
		-- 为选中的怪兽播放被选中的提示动画。
		Duel.HintSelection(g)
		local tc=g:GetFirst()
		if tc:AddCounter(0x1038,1) then
			-- 有方界指示物放置的怪兽不能攻击。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_ATTACK)
			e1:SetCondition(s.condition)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE)
			tc:RegisterEffect(e2)
		end
	end
end
-- 检查赋予目标怪兽的效果是否依然适用（该怪兽上仍有方界指示物）。
function s.condition(e)
	return e:GetHandler():GetCounter(0x1038)>0
end
-- 过滤己方控制的表侧表示「方界」卡（用于判定特殊召唤触发条件）。
function s.exfilter(c,tp)
	return c:IsControler(tp) and c:IsSetCard(0xe3) and c:IsFaceup()
end
-- 判断本次特殊召唤事件中是否包含己方控制的表侧表示「方界」怪兽。
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.exfilter,1,nil,tp)
end
-- 监听效果处理函数：若未在连锁中则立即发出自定义事件，否则打上标记并注册连锁结束时发出事件的临时效果。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查当前是否处于非连锁处理状态且并非连锁结束时点。
	if Duel.GetCurrentChain()==0 and not Duel.CheckEvent(EVENT_CHAIN_END) then
		-- 立即以当前卡片触发自定义事件，使③效果可进入后续诱发窗口。
		Duel.RaiseEvent(c,EVENT_CUSTOM+id,re,r,rp,ep,ev)
	elseif c:GetFlagEffect(id)==0 then
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 自己场上有「方界」怪兽特殊召唤的场合（若在连锁中则在连锁结束后）才能发动：从自己的手卡·场上把「方界」融合怪兽卡决定的融合素材怪兽送去墓地，把那1只融合怪兽从额外卡组融合召唤。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_END)
		e1:SetLabelObject(c)
		e1:SetOperation(s.raiseop)
		-- 为玩家注册监听连锁结束时点以延迟触发自定义事件的临时效果。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 连锁结束时检查标记并触发自定义事件，随后销毁自身临时效果。
function s.raiseop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject()
	if c:GetFlagEffect(id)>0 then
		c:ResetFlagEffect(id)
		-- 在连锁结束时正式触发自定义事件以供③效果连锁响应。
		Duel.RaiseEvent(c,EVENT_CUSTOM+id,re,r,rp,ep,ev)
	end
	e:Reset()
end
-- 检查触发自定义事件的卡片集合中是否包含这张卡自身。
function s.fspcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsContains(e:GetHandler())
end
-- 过滤不受当前融合效果免疫影响的可作为融合素材的卡。
function s.filter1(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 过滤额外卡组中可用当前素材组满足融合素材要求且可融合召唤的「方界」融合怪兽。
function s.filter2(c,e,tp,m,f,chkf)
	return c:IsType(TYPE_FUSION) and c:IsSetCard(0xe3) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false) and c:CheckFusionMaterial(m,nil,chkf)
end
-- ③效果的发动条件检查（含连锁素材判定）并登记从额外卡组特殊召唤的操作信息。
function s.fsptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local chkf=tp
		-- 获取己方可用作融合素材的卡组并过滤掉对本效果免疫的怪兽。
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
		-- 检查额外卡组中是否存在可用常规融合素材融合召唤的「方界」融合怪兽。
		local res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg1,nil,chkf)
		if not res then
			-- 获取玩家当前受到的连锁素材（特殊融合素材）效果。
			local ce=Duel.GetChainMaterial(tp)
			if ce~=nil then
				local fgroup=ce:GetTarget()
				local mg2=fgroup(ce,e,tp)
				local mf=ce:GetValue()
				-- 若常规素材不足，检查是否存在可使用连锁素材融合召唤的「方界」融合怪兽。
				res=Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,mg2,mf,chkf)
			end
		end
		return res
	end
	-- 向引擎登记此效果将从额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ③效果的处理函数，选择额外卡组的「方界」融合怪兽与融合素材，将素材送墓后执行融合召唤。
function s.fspop(e,tp,eg,ep,ev,re,r,rp)
	local chkf=tp
	-- 获取己方当前有效且不免疫本效果的常规融合素材卡组。
	local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter1,nil,e)
	-- 收集额外卡组中可用常规融合素材融合召唤的「方界」融合怪兽。
	local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
	local mg2=nil
	local sg2=nil
	-- 检查玩家是否适用了连锁素材等特殊融合替代效果。
	local ce=Duel.GetChainMaterial(tp)
	if ce~=nil then
		local fgroup=ce:GetTarget()
		mg2=fgroup(ce,e,tp)
		local mf=ce:GetValue()
		-- 收集额外卡组中可用连锁素材融合召唤的「方界」融合怪兽。
		sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg2,mf,chkf)
	end
	if sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0) then
		local sg=sg1:Clone()
		if sg2 then sg:Merge(sg2) end
		-- 发送提示消息，引导玩家选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(tp,1,1,nil)
		local tc=tg:GetFirst()
		-- 判断玩家选择的融合怪兽是否采用常规融合素材路径进行融合召唤。
		if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
			-- 让玩家从常规素材组中选择融合该怪兽所需的融合素材。
			local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
			tc:SetMaterial(mat1)
			-- 将选定的融合素材作为效果及融合素材送去墓地。
			Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
			-- 中断当前效果处理，使素材送去墓地与随后的融合召唤视为不同时处理。
			Duel.BreakEffect()
			-- 将选中的「方界」融合怪兽以融合召唤方式表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
		elseif ce then
			-- 若使用连锁素材效果，从连锁素材组中选择融合召唤所需的素材。
			local mat2=Duel.SelectFusionMaterial(tp,tc,mg2,nil,chkf)
			local fop=ce:GetOperation()
			fop(ce,e,tp,tc,mat2)
		end
		tc:CompleteProcedure()
	end
end
