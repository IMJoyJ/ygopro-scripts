--カウンターマジック「攻撃の無力化」
local s,id,o=GetID()
-- 卡片初始化函数，注册陷阱卡发动效果 e1（战斗阶段二选一效果）与墓地除外特召效果 e2。
function s.initial_effect(c)
	-- ①：自己·对方的战斗阶段中，可以从以下效果选择1个发动。●对方怪兽的攻击宣言时，对方场上的怪兽数量比自己场上的怪兽多的场合才能发动。那次攻击无效，那之后战斗阶段结束。●对方把怪兽的效果发动时才能发动。那个效果无效并破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_ATTACK)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己抽卡阶段自己通常抽卡时，把墓地的这张卡除外才能发动。从手卡把1只怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DRAW)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(s.drcon)
	-- 设置效果 e2 的代价为将墓地的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 效果 e1 的发动条件函数，检查当前是否处于战斗阶段。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于战斗阶段。
	return Duel.IsBattlePhase()
end
-- 效果 e1 的目标与选项选择函数，判定两个分支的可发动性、让玩家二选一并动态设置分类及操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前正在进行攻击宣言的怪兽。
	local a=Duel.GetAttacker()
	-- 检查当前是否处于攻击宣言时点并结合攻击方及怪兽数量条件判定分支1是否可用。
	local b1=Duel.CheckEvent(EVENT_ATTACK_ANNOUNCE)
		and a~=nil and a:IsControler(1-tp) and a:IsType(TYPE_MONSTER)
		-- 检查对方场上怪兽数量是否严格多于自己场上怪兽数量。
		and Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)
	-- 获取当前连锁序号，用于检索前一个触发的效果。
	local ch=Duel.GetCurrentChain()
	local b2=false
	local og=Group.CreateGroup()
	local tsp=-1
	local tse=nil
	if e:GetHandler():IsStatus(STATUS_CHAINING) then ch=ch-1 end
	if ch>0 then
		-- 获取上一连锁的发动玩家与发动效果。
		tsp,tse=Duel.GetChainInfo(ch,CHAININFO_TRIGGERING_PLAYER,CHAININFO_TRIGGERING_EFFECT)
		og:AddCard(tse:GetHandler())
		if tsp==1-tp and tse and tse:IsActiveType(TYPE_MONSTER) then
			b2=true
		end
	end
	if chk==0 then return b1 or b2 end
	-- 让发动玩家从可用的选项1（无效攻击并结束战阶）或选项2（无效怪兽效果并破坏）中选择其一。
	local op=aux.SelectFromOptions(tp,
		{b1,aux.Stringid(id,2),1},
		{b2,aux.Stringid(id,3),2})
	e:SetLabel(op)
	if op==1 then
		if e:IsCostChecked() then
			e:SetCategory(0)
		end
	else
		if e:IsCostChecked() then
			e:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
		end
		-- 设置操作信息，声明将无效目标效果的发动处理。
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,og,1,0,0)
		if tse and tse:GetHandler():IsDestructable() and tse:GetHandler():IsRelateToEffect(tse) then
			-- 设置操作信息，声明将破坏目标效果所在的卡片。
			Duel.SetOperationInfo(0,CATEGORY_DESTROY,og,1,0,0)
		end
	end
end
-- 效果 e1 的处理函数，根据所选分支执行无效攻击并结束战斗阶段，或无效上一连锁怪兽效果并破坏。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		-- 无效当前攻击，并判断攻击是否成功被无效。
		if Duel.NegateAttack() then
			-- 插入效果中断，使无效攻击与跳过战斗阶段视为不同时处理。
			Duel.BreakEffect()
			-- 跳过当前回合玩家的战斗阶段至战斗阶段结束，从而强制结束战斗阶段。
			Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
		end
	elseif e:GetLabel()==2 then
		-- 计算触发本卡的前一连锁的连锁序号。
		local ch=Duel.GetCurrentChain()-1
		-- 获取前一连锁的触发效果。
		local tse=Duel.GetChainInfo(ch,CHAININFO_TRIGGERING_EFFECT)
		-- 无效前一连锁的效果，并检查其所属卡片是否仍与该连锁相关。
		if Duel.NegateEffect(ch) and tse:GetHandler():IsRelateToChain(ch) then
			-- 将被无效效果的对方怪兽卡以效果破坏。
			Duel.Destroy(tse:GetHandler(),REASON_EFFECT)
		end
	end
end
-- 效果 e2 的发动条件函数，检查是否为自己抽卡阶段的通常抽卡。
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断抽卡玩家是否为自己、抽卡原因为规则抽卡且当前处于抽卡阶段。
	return ep==tp and r==REASON_RULE and Duel.GetCurrentPhase()==PHASE_DRAW
end
-- 过滤函数，筛选当前可以正规特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果 e2 的目标检查与信息登记函数，确认自己场上存在怪兽区空位且手卡有可特召怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡是否存在满足 s.spfilter 的可特殊召唤怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息，声明将从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 效果 e2 的处理函数，在确认有空位后从手卡选1只怪兽表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次检查自己怪兽区是否有空位，若无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送提示消息，提示选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只满足 s.spfilter 的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
