--終天獄神Ωヴィードリウム
local s,id,o=GetID()
-- 定义终天狱神Ω维德利姆的初始化函数，设置融合召唤手续与灵摆属性，并注册召唤条件、灵摆触发融合、效果抗性、怪兽效果康以及放置进灵摆区的效果
function s.initial_effect(c)
	-- 注册融合召唤条件：需以3只满足s.ffilter条件（从额外卡组特殊召唤且攻击力3000以上）的怪兽作为融合素材
	aux.AddFusionProcFunRep(c,s.ffilter,3,true)
	-- 为该卡赋予灵摆怪兽属性，且不自动注册作为灵摆卡在魔法与陷阱区域的发动效果
	aux.EnablePendulumAttribute(c,false)
	c:EnableReviveLimit()
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetRange(LOCATION_EXTRA)
	-- 设置特殊召唤限制的判定函数为aux.fuslimit，即仅允许通过融合召唤方式特殊召唤
	e1:SetValue(aux.fuslimit)
	c:RegisterEffect(e1)
	-- ①（灵摆效果）：怪兽从额外卡组特殊召唤的场合才能发动。灵摆区域的这张卡回到额外卡组。那之后，可以把包含自己场上1只「狱神」怪兽的双方场上的怪兽作为融合素材，把1只融合怪兽融合召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON+CATEGORY_FUSION_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	-- ①（怪兽效果）：场上的这张卡不受「狱神」卡以外的效果影响。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(s.efilter)
	c:RegisterEffect(e3)
	-- ②（怪兽效果）：对手把怪兽的效果发动时，若与那只怪兽相同种族的表侧表示怪兽在对手场上有2只以上存在，从自己卡组上面把3张卡里侧除外才能发动。那个发动无效并里侧除外。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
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
	-- ③（怪兽效果）：自己准备阶段发动。怪兽区域的这张卡在自己的灵摆区域放置。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,3))
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e5:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCondition(s.pencon)
	e5:SetTarget(s.pentg)
	e5:SetOperation(s.penop)
	c:RegisterEffect(e5)
end
-- 融合素材过滤函数：筛选从额外卡组特殊召唤且攻击力在3000以上的怪兽
function s.ffilter(c)
	return c:IsSummonLocation(LOCATION_EXTRA) and c:IsAttackAbove(3000)
end
-- 触发条件过滤函数：判断怪兽是否是从额外卡组特殊召唤的
function s.cfilter(c,tp)
	return c:IsSummonLocation(LOCATION_EXTRA)
end
-- 灵摆效果e2的发动条件判断：检查事件卡片组eg中是否存在从额外卡组特殊召唤的怪兽
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 灵摆效果e2的目标检查与信息设定函数：发动前检查自身能否回到额外卡组，并声明回额外卡组操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToExtra() end
	-- 设置当前连锁的操作信息：声明将效果所在卡（自身）送回额外卡组
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,e:GetHandler(),1,0,0)
end
-- 融合素材检查辅助函数：判断卡片是否为自己控制的「狱神」卡
function s.fsfilter(c,tp)
	return c:IsSetCard(0x1ce) and c:IsControler(tp)
end
-- 融合素材组合额外检查函数：确保选出的融合素材组sg中至少包含1张自己场上的「狱神」卡
function s.fcheck(tp,sg,fc)
	return sg:IsExists(s.fsfilter,1,nil,tp)
end
-- 对手场上融合素材过滤函数：筛选表侧表示、可作为融合素材且不受当前效果影响的怪兽
function s.filter1(c,e)
	return c:IsFaceup() and c:IsCanBeFusionMaterial() and not c:IsImmuneToEffect(e)
end
-- 额外卡组融合怪兽过滤函数头：检查怪兽是否为融合怪兽、满足额外过滤条件且可被融合召唤
function s.filter2(c,e,tp,m,f,chkf)
	if not (c:IsType(TYPE_FUSION) and (not f or f(c))
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_FUSION,tp,false,false)) then return false end
	-- 设置全局额外融合素材检查回调为s.fcheck，用于验证候选融合怪兽是否满足素材组合要求
	aux.FCheckAdditional=s.fcheck
	local res=c:CheckFusionMaterial(m,nil,chkf)
	-- 检查完毕后重置全局额外融合素材检查回调aux.FCheckAdditional为nil
	aux.FCheckAdditional=nil
	return res
end
-- 己方融合素材过滤函数：筛选在场上且不受当前效果影响的卡片
function s.filter3(c,e)
	return c:IsOnField() and not c:IsImmuneToEffect(e)
end
-- 灵摆效果e2的效果处理函数：将自身回额外卡组后，询问是否使用双方场上包含自己「狱神」怪兽的素材进行融合召唤
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断自身是否仍与连锁相关并尝试将其洗回额外卡组
	if c:IsRelateToChain() and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		and c:IsLocation(LOCATION_EXTRA) then
		local chkf=tp
		-- 获取己方可用的融合素材并过滤出在场上且不受本效果影响的卡
		local mg1=Duel.GetFusionMaterial(tp):Filter(s.filter3,nil,e)
		-- 获取对手场上表侧表示且不受本效果影响的可作为融合素材的怪兽
		local mg2=Duel.GetMatchingGroup(s.filter1,tp,0,LOCATION_MZONE,nil,e)
		mg1:Merge(mg2)
		-- 从自己额外卡组中筛选当前素材组mg1可融合召唤的融合怪兽集合
		local sg1=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg1,nil,chkf)
		local mg3=nil
		local sg2=nil
		-- 检查己方是否存在连锁素材类的替代融合素材效果
		local ce=Duel.GetChainMaterial(tp)
		if ce~=nil then
			local fgroup=ce:GetTarget()
			mg3=fgroup(ce,e,tp)
			local mf=ce:GetValue()
			-- 获取使用连锁素材效果时额外卡组中可融合召唤的融合怪兽集合
			sg2=Duel.GetMatchingGroup(s.filter2,tp,LOCATION_EXTRA,0,nil,e,tp,mg3,mf,chkf)
		end
		-- 检查是否存在可融合召唤的融合怪兽，并询问玩家是否进行融合召唤
		if (sg1:GetCount()>0 or (sg2~=nil and sg2:GetCount()>0)) and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			-- 插入效果处理断点（Duel.BreakEffect），使后续融合召唤与前面回额外卡组视为不同时处理
			Duel.BreakEffect()
			local sg=sg1:Clone()
			if sg2 then sg:Merge(sg2) end
			-- 发送选择特殊召唤卡片的提示消息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tg=sg:Select(tp,1,1,nil)
			local tc=tg:GetFirst()
			-- 判断选中的融合怪兽是否采用常规融合方式进行召唤（未使用连锁素材替代）
			if sg1:IsContains(tc) and (sg2==nil or not sg2:IsContains(tc) or ce and not Duel.SelectYesNo(tp,ce:GetDescription())) then
				-- 设置全局额外融合素材检查回调为s.fcheck，限定本次选择必须包含己方「狱神」怪兽
				aux.FCheckAdditional=s.fcheck
				-- 让玩家从己方及对手场上的候选素材中选择本次融合召唤所需的融合素材
				local mat1=Duel.SelectFusionMaterial(tp,tc,mg1,nil,chkf)
				-- 重置全局额外融合素材检查回调aux.FCheckAdditional为nil
				aux.FCheckAdditional=nil
				tc:SetMaterial(mat1)
				-- 将选定的常规融合素材作为融合素材因效果送去墓地
				Duel.SendtoGrave(mat1,REASON_EFFECT+REASON_MATERIAL+REASON_FUSION)
				-- 插入效果处理断点，使素材送墓与融合怪兽特殊召唤视为不同时处理
				Duel.BreakEffect()
				-- 将选定的融合怪兽以表侧表示融合召唤到自己场上
				Duel.SpecialSummon(tc,SUMMON_TYPE_FUSION,tp,tp,false,false,POS_FACEUP)
			elseif ce then
				-- 使用连锁素材分支时，设置全局额外融合素材检查回调为s.fcheck
				aux.FCheckAdditional=s.fcheck
				-- 在连锁素材分支下让玩家选择融合素材
				local mat2=Duel.SelectFusionMaterial(tp,tc,mg3,nil,chkf)
				-- 重置全局额外融合素材检查回调aux.FCheckAdditional为nil
				aux.FCheckAdditional=nil
				local fop=ce:GetOperation()
				fop(ce,e,tp,tc,mat2)
			end
			tc:CompleteProcedure()
		end
	end
end
-- 抗性过滤函数：使这张卡免疫所有者不是「狱神」字段的效果
function s.efilter(e,te)
	return not te:GetOwner():IsSetCard(0x1ce)
end
-- 种族统计过滤函数：筛选场上表侧表示且属于指定种族race的怪兽
function s.ctfilter(c,race)
	return c:IsFaceup() and c:IsRace(race)
end
-- 康效果e4的发动条件函数：检查对手发动怪兽效果且对方场上存在至少2只同种族表侧怪兽
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁ev中发动效果的怪兽当时的种族信息
	local race=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_RACE)
	-- 判断连锁ev是否由对手发动、自身未被战斗破坏、该连锁可被无效且发动的是怪兽效果
	return rp==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev) and re:IsActiveType(TYPE_MONSTER)
		-- 检查对手怪兽区域是否存在至少2只与发动效果怪兽同种族的表侧表示怪兽
		and Duel.IsExistingMatchingCard(s.ctfilter,tp,0,LOCATION_MZONE,2,nil,race)
end
-- 代价替代过滤函数：检查自身是否为「狱神」怪兽且墓地卡片拥有卡号99311889的除外替代代价效果
function s.costfilter(c,e,tp)
	return e:GetHandler():IsSetCard(0x1ce) and c:IsAbleToRemove() and c:IsHasEffect(99311889,tp)
end
-- 康效果e4的代价函数头与发动前检查：确认能否将卡组顶端3张卡里侧除外或用墓地的替代卡除外
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取己方卡组最上方的3张卡
	local g=Duel.GetDecktopGroup(tp,3)
	if chk==0 then return g:FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==3
		-- 检查己方卡组数量是否不少于3张
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3
		-- 或者检查墓地是否存在可作为替代代价除外的「绝境的狱神域-威利亚」等卡
		or Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	if g:FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==3
		-- 实际支付代价前再次确认卡组数量不少于3张
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3
		-- 且墓地不存在可替代除外的卡
		and (not Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 或者玩家选择不适用「绝境的狱神域-威利亚」的墓地除外替代效果
		or not Duel.SelectYesNo(tp,aux.Stringid(99311889,1))) then  --"是否作为代替把「绝境的狱神域-威利亚」除外？"
		-- 禁用下一次操作后的洗切卡组检查，以便从卡组顶端直接里侧除外
		Duel.DisableShuffleCheck()
		-- 将卡组最上方的3张卡作为发动代价以里侧表示除外
		Duel.Remove(g,POS_FACEDOWN,REASON_COST)
	else
		-- 在使用替代代价分支时，提示玩家选择墓地中要除外的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让玩家从己方墓地选择1张拥有替代代价效果的卡
		local sg=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		local tc=sg:GetFirst()
		local te=tc:IsHasEffect(99311889,tp)
		if te then
			te:UseCountLimit(tp)
			-- 消耗该替代效果的使用次数并将其作为替代代价以表侧表示除外
			Duel.Remove(tc,POS_FACEUP,REASON_COST+REASON_REPLACE)
		end
	end
end
-- 辅助检查函数：判断玩家是否能执行除外操作，且目标卡不在连锁中或可被里侧除外
function s.nbcond(tp,re)
	local rc=re:GetHandler()
	-- 检查玩家是否具备执行除外操作的基本权限
	return Duel.IsPlayerCanRemove(tp)
		and (not rc:IsRelateToEffect(re) or rc:IsAbleToRemove(tp,POS_FACEDOWN))
end
-- 康效果e4的目标函数：检查能否除外目标并设置无效发动与除外操作信息，同时根据发动位置维护墓地动作分类标志
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return s.nbcond(tp,re) end
	-- 设置当前连锁的操作信息：声明将无效该连锁的发动
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsRelateToEffect(re) then
		-- 设置当前连锁的操作信息：当发动卡仍与效果相关时声明将其除外
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
	if re:GetActivateLocation()==LOCATION_GRAVE then
		e:SetCategory(e:GetCategory()|CATEGORY_GRAVE_ACTION)
	else
		e:SetCategory(e:GetCategory()&~CATEGORY_GRAVE_ACTION)
	end
end
-- 康效果e4的效果处理函数：无效该连锁的发动，若原卡仍与该连锁相关则将其里侧除外
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的发动无效，并检查发动效果的卡是否仍与连锁ev保持联系
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 将发动效果的卡片组以里侧表示因效果除外
		Duel.Remove(eg,POS_FACEDOWN,REASON_EFFECT)
	end
end
-- 放置进灵摆区效果e5的发动条件函数：判断当前是否为自己的回合
function s.pencon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为效果控制者tp
	return Duel.GetTurnPlayer()==tp
end
-- 放置进灵摆区效果e5的目标函数：必发效果，检查通过直接返回true
function s.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 放置进灵摆区效果e5的效果处理函数：若自身仍与连锁相关且在怪兽区，则移动至自己的灵摆区
function s.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsLocation(LOCATION_MZONE) then
		-- 将怪兽区域的这张卡以表侧表示移动到己方的灵摆区域
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
