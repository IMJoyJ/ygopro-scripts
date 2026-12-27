--終天獄神Ωヴィードリウム
-- 效果：
-- ←11 【灵摆】 11→
-- ①：从额外卡组有怪兽特殊召唤的场合才能发动。这张卡回到额外卡组。那之后，可以把包含自己场上的「狱神」怪兽的自己·对方场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
-- 【怪兽效果】
-- 从额外卡组特殊召唤的攻击力3000以上的怪兽×3
-- 这张卡用融合召唤才能从额外卡组特殊召唤。
-- ①：这张卡只要在怪兽区域存在，不受「狱神」卡以外的卡的效果影响。
-- ②：对方把怪兽的效果发动时，若和那只怪兽相同种族的怪兽在对方场上有2只以上存在，从卡组上面把3张卡里侧除外才能发动。那个发动无效并里侧除外。
-- ③：自己准备阶段发动。这张卡在自己的灵摆区域放置。
local s,id,o=GetID()
-- 初始化「终天狱神 Ω比托利姆」的融合素材、灵摆属性、苏生限制及全部效果注册
function s.initial_effect(c)
	-- 为该卡添加融合召唤手续：需要3只满足s.ffilter条件的怪兽作为融合素材，且允许作为融合素材替代处理（insf=true）
	aux.AddFusionProcFunRep(c,s.ffilter,3,true)
	-- 为该卡启用灵摆怪兽属性，参数false表示不自动注册从手卡作为灵摆魔法卡发动的效果
	aux.EnablePendulumAttribute(c,false)
	c:EnableReviveLimit()
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetRange(LOCATION_EXTRA)
	-- 设定特殊召唤限制为仅允许通过融合召唤方式（aux.fuslimit）从额外卡组特殊召唤
	e1:SetValue(aux.fuslimit)
	c:RegisterEffect(e1)
	-- ①：从额外卡组有怪兽特殊召唤的场合才能发动。这张卡回到额外卡组。那之后，可以把包含自己场上的「狱神」怪兽的自己·对方场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"回到额外卡组"
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	-- ①：这张卡只要在怪兽区域存在，不受「狱神」卡以外的卡的效果影响。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(s.efilter)
	c:RegisterEffect(e3)
	-- ②：对方把怪兽的效果发动时，若和那只怪兽相同种族的怪兽在对方场上有2只以上存在，从卡组上面把3张卡里侧除外才能发动。那个发动无效并里侧除外。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"发动无效"
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(s.negcon)
	e4:SetCost(s.negcost)
	e4:SetTarget(s.negtg)
	e4:SetOperation(s.negop)
	c:RegisterEffect(e4)
	-- ③：自己准备阶段发动。这张卡在自己的灵摆区域放置。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,3))  --"放置灵摆区域"
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e5:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCondition(s.pencon)
	e5:SetTarget(s.pentg)
	e5:SetOperation(s.penop)
	c:RegisterEffect(e5)
end
-- 定义融合素材过滤函数：须为从额外卡组特殊召唤且攻击力3000以上的怪兽
function s.ffilter(c)
	return c:IsSummonLocation(LOCATION_EXTRA) and c:IsAttackAbove(3000)
end
-- 定义灵摆①效果的诱发条件过滤函数：检查被特殊召唤的怪兽是否从额外卡组特殊召唤
function s.cfilter(c,tp)
	return c:IsSummonLocation(LOCATION_EXTRA)
end
-- 定义灵摆①效果的发动条件函数：判断事件卡片组eg中是否存在从额外卡组特殊召唤的怪兽
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 定义灵摆①效果的目标检查函数，确认自身可回到额外卡组并登记回额外卡组的操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToExtra() end
	-- 登记当前连锁将自身卡片回到额外卡组（CATEGORY_TOEXTRA）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,e:GetHandler(),1,0,0)
end
-- 定义融合素材必含条件辅助过滤函数：控制者为tp且属于「狱神」字段（0x1ce）
function s.fsfilter(c,tp)
	return c:IsSetCard(0x1ce) and c:IsControler(tp)
end
-- 定义额外融合素材组合校验函数fcheck：所选融合素材组sg中须至少包含1张自己场上的「狱神」卡
function s.fcheck(tp,sg,fc)
	return sg:IsExists(s.fsfilter,1,nil,tp)
end
-- 定义对方场上可选融合素材过滤函数：表侧表示、可作为融合素材且不受本效果影响
function s.filter1(c,e)
	return c:IsFaceup() and c:IsCanBeFusionMaterial() and not c:IsImmuneToEffect(e)
end
-- 定义候选融合怪兽过滤函数前半段：须为融合怪兽、满足额外过滤f且能被本效果融合召唤
function s.filter2(c,e,tp,m,f,chkf)
	if not (c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	-- 临时设置全局额外融合素材校验钩子aux.FCheckAdditional为s.fcheck
	aux.FCheckAdditional=s.fcheck
	local res=c:CheckFusionMaterial(m,nil,chkf)
	-- 完成CheckFusionMaterial检测后立即将aux.FCheckAdditional复位为nil
	aux.FCheckAdditional=nil
	return res
end
-- 定义己方可选融合素材过滤函数：须位于场上且不受本效果影响
function s.filter3(c,e)
	return c:IsOnField() and not c:IsImmuneToEffect(e)
end
-- 定义灵摆①效果处理函数：将自身回额外卡组后，可选把包含自己场上「狱神」怪兽的双方场上怪兽作为素材融合召唤1只融合怪兽（注：第98行存在LUA108规范缺陷，Duel.SendtoDeck返回整数未作~=0比较，但紧接c:IsLocation(LOCATION_EXTRA)缓解了运行期误判）
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实代码规范缺陷 / LUA108】确认自身与连锁关联后尝试送回额外卡组；经查ocgcore/libduel.cpp:688，Duel.SendtoDeck返回整数（Lua中0也为真），直接作布尔条件会在移动失败返回0时仍判真，虽后续c:IsLocation(LOCATION_EXTRA)在运行期部分兜底，仍应补充~=0或>0
	if c:IsRelateToChain() and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		and c:IsLocation(LOCATION_EXTRA) then
		local chkf=tp
		-- 获取tp可用的融合素材卡片组并过滤出己方场上不受本效果影响的卡
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter3,nil,e)
		-- 获取对方怪兽区域中表侧表示、可作融合素材且不受本效果影响的怪兽并准备合并入mg1
		local mg2=Duel.GetMatchingGroup(s.filter1,tp,0,LOCATION_MZONE,nil,e)
		mg1:Merge(mg2)
		-- 筛选额外卡组中可用mg1完成融合召唤（满足s.fcheck）的融合怪兽集合sg1
		local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
		local mg3=nil
		local sg2=nil
		-- 获取玩家tp当前受到的连锁素材类融合替代效果ce
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			mg3=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 若存在连锁素材效果ce，用其提供的素材组mg3与限制函数mf筛选可融合召唤的怪兽集合sg2
			sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
		end
		-- 若存在可融合召唤的目标（sg1或sg2非空），询问玩家tp是否执行融合召唤
		if (sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0)) and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then  --"是否融合召唤？"
			-- 插入Duel.BreakEffect()，使回到额外卡组与后续融合召唤视为不同时处理
			Duel.BreakEffect()
			local sg=sg1:Clone()
			if sg2 then sg:Merge(sg2) end
			-- 向玩家tp发送选择提示信息：“请选择要特殊召唤的卡”
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tg=sg:Select(tp,1,1,nil)
			local tc=tg:GetFirst()
			-- 判断所选融合怪兽tc是采用常规场上融合素材sg1路径还是连锁素材效果ce路径
			if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
				-- 为Duel.SelectFusionMaterial临时设置aux.FCheckAdditional为s.fcheck
				aux.FCheckAdditional=s.fcheck
				-- 让玩家tp从双方场上素材mg1中选择满足tc融合条件及s.fcheck的素材组mat1
				local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
				-- 素材选择完成后立即清除aux.FCheckAdditional钩子
				aux.FCheckAdditional=nil
				tc:SetMaterial(mat1)
				-- 将所选融合素材mat1作为效果融合素材送去墓地
				Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				-- 插入Duel.BreakEffect()，使送墓融合素材与特殊召唤融合怪兽视为不同时处理
				Duel.BreakEffect()
				-- 将所选融合怪兽tc以融合召唤方式表侧表示特殊召唤到tp场上
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			elseif ce then
				-- 为连锁素材路径的Duel.SelectFusionMaterial临时设置aux.FCheckAdditional为s.fcheck
				aux.FCheckAdditional=s.fcheck
				-- 让玩家tp从连锁素材组mg3中选择满足tc融合条件及s.fcheck的素材组mat2
				local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
				-- 连锁素材选择完成后立即清除aux.FCheckAdditional钩子
				aux.FCheckAdditional=nil
				local fop=ce:GetOperation()
				fop(ce,e,tp,tc,mat2)
			end
			tc:CompleteProcedure()
		end
	end
end
-- 定义怪兽①效果的免疫判定函数：不受所有者卡片不属于「狱神」字段（0x1ce）的效果影响
function s.efilter(e,te)
	return not te:GetOwner():IsSetCard(0x1ce)
end
-- 定义怪兽②效果的种族统计过滤函数：筛选表侧表示且种族与触发效果怪兽相同的怪兽
function s.ctfilter(c,race)
	return c:IsFaceup() and c:IsRace(race)
end
-- 定义怪兽②效果的发动条件函数：对方怪兽效果发动且可无效时，检查对方场上是否存在2只以上同种族表侧怪兽
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取触发连锁ev的怪兽发动时的种族信息race
	local race=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_RACE)
	-- 检查发动方为对方、自身未在战斗中被破坏、连锁ev发动可被无效且触发类型为怪兽效果
	return rp==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev) and re:IsActiveType(TYPE_MONSTER)
		-- 检查对方怪兽区域是否存在至少2只表侧表示且种族为race的怪兽
		and Duel.IsExistingMatchingCard(s.ctfilter,tp,0,LOCATION_MZONE,2,nil,race)
end
-- 定义替代代价卡片过滤函数：若自身是「狱神」卡，检查墓地卡片c是否可除外且带有99311889替代效果
function s.costfilter(c,e,tp)
	return e:GetHandler():IsSetCard(0x1ce) and c:IsAbleToRemove() and c:IsHasEffect(99311889,tp)
end
-- 定义怪兽②效果的发动代价函数chk==0检查：可从卡组顶把3张里侧除外，或存在墓地99311889可替代除外
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取玩家tp卡组最上方的3张卡作为默认里侧除外代价候选组g
	local g=Duel.GetDecktopGroup(tp,3)
	if chk==0 then return g:FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==3
		-- 确保玩家tp卡组剩余数量至少有3张（防止卡组不足3张时误判）
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3
		-- 或检查墓地是否存在满足s.costfilter的可替代除外卡片（如「绝境的狱神域-威利亚」）
		or Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	if g:FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==3
		-- 实际支付代价时再次确认卡组至少有3张且3张均可作为代价里侧除外
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3
		-- 判断墓地是否不存在可替代代价的卡片
		and (not Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 或询问玩家tp是否放弃使用墓地「绝境的狱神域-威利亚」作为替代代价
		or not Duel.SelectYesNo(tp,aux.Stringid(99311889,1))) then  --"是否作为代替把「绝境的狱神域-威利亚」除外？"
		-- 调用Duel.DisableShuffleCheck()避免卡组顶除外触发不必要的洗切检测
		Duel.DisableShuffleCheck()
		-- 将卡组最上方的3张卡里侧表示作为发动代价除外
		Duel.Remove(g,POS_FACEDOWN,REASON_COST)
	else
		-- 向玩家tp发送选择提示信息：“请选择要除外的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让玩家tp从墓地选择1张带有99311889替代效果的卡片
		local sg=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		local tc=sg:GetFirst()
		local te=tc:IsHasEffect(99311889,tp)
		if te then
			te:UseCountLimit(tp)
			-- 将所选替代卡表侧除外（标记REASON_COST+REASON_REPLACE）并消耗其效果使用次数
			Duel.Remove(tc,POS_FACEUP,REASON_COST+REASON_REPLACE)
		end
	end
end
-- 定义怪兽②效果的目标可执行性判定函数：玩家tp须能除外，且触发卡若仍关联原连锁则须可里侧除外
function s.nbcond(tp,re)
	local rc=re:GetHandler()
	-- 检查玩家tp当前是否未被禁止执行除外操作
	return Duel.IsPlayerCanRemove(tp)
		and (not rc:IsRelateToEffect(re) or rc:IsAbleToRemove(tp,POS_FACEDOWN))
end
-- 定义怪兽②效果的目标函数：登记无效发动与（若关联原连锁则）里侧除外的操作信息，并按发动位置动态维护CATEGORY_GRAVE_ACTION
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.nbcond(tp,re) end
	-- 登记无效连锁eg发动（CATEGORY_NEGATE）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) then
		-- 若触发卡仍与原连锁有关联，登记将其除外（CATEGORY_REMOVE）的操作信息
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
	if re:GetActivateLocation()==LOCATION_GRAVE then
		e:SetCategory(e:GetCategory()|CATEGORY_GRAVE_ACTION)
	else
		e:SetCategory(e:GetCategory()&~CATEGORY_GRAVE_ACTION)
	end
end
-- 定义怪兽②效果处理函数：先无效对方连锁ev的发动，成功且原卡仍关联连锁ev时将其里侧除外
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效连锁ev的发动，并确认触发卡仍与连锁ev有关联
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 将触发效果的卡片eg以里侧表示作为效果除外
		Duel.Remove(eg,POS_FACEDOWN,REASON_EFFECT)
	end
end
-- 定义怪兽③效果的发动条件函数：仅在自己的回合触发
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为tp
	return Duel.GetTurnPlayer()==tp
end
-- 定义怪兽③效果的目标函数：作为强制发动的准备阶段诱发效果，直接返回true
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 定义怪兽③效果处理函数：若自身仍关联连锁且在怪兽区域，将其正面朝上移动至自己的灵摆区域
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsLocation(LOCATION_MZONE) then
		-- 将自身从怪兽区域正面朝上放置到tp自己的灵摆区域并立即适用其灵摆效果
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
