--サイバー・ネットワーク
-- 效果：
-- 这张卡发动后，第3次的自己准备阶段破坏。
-- ①：1回合1次，场上有「电子龙」存在的场合才能发动。从卡组把1只机械族·光属性怪兽除外。
-- ②：这张卡从场上送去墓地的场合发动。除外的自己的机械族·光属性怪兽尽可能特殊召唤，自己场上的魔法·陷阱卡全部破坏。这个效果特殊召唤的怪兽不能把效果发动。这个效果发动的回合，自己不能进行战斗阶段。
function c12670770.initial_effect(c)
	-- 这张卡发动后，第3次的自己准备阶段破坏。（发动时若场上有「电子龙」且卡组有光属性·机械族怪兽，还可选择同时适用①效果）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c12670770.target1)
	e1:SetOperation(c12670770.operation)
	c:RegisterEffect(e1)
	-- ①：1回合1次，场上有「电子龙」存在的场合才能发动。从卡组把1只机械族·光属性怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12670770,2))  --"从卡组把1只机械族·光属性怪兽除外"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(c12670770.condition)
	e2:SetTarget(c12670770.target2)
	e2:SetOperation(c12670770.operation)
	c:RegisterEffect(e2)
	-- ②：这张卡从场上送去墓地的场合发动。除外的自己的机械族·光属性怪兽尽可能特殊召唤，自己场上的魔法·陷阱卡全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(12670770,3))  --"除外的怪兽特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c12670770.spcon)
	e3:SetCost(c12670770.spcost)
	e3:SetTarget(c12670770.sptg)
	e3:SetOperation(c12670770.spop)
	c:RegisterEffect(e3)
end
-- 过滤函数：检查场上是否为表侧表示的「电子龙」(70095154)
function c12670770.filter1(c)
	return c:IsFaceup() and c:IsCode(70095154)
end
-- 过滤函数：检查卡片是否为机械族·光属性怪兽且可被除外
function c12670770.filter2(c)
	return c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsAbleToRemove()
end
-- ①效果（e2）的发动条件：检查双方场上是否存在表侧表示的「电子龙」
function c12670770.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 在双方场上检索表侧表示的「电子龙」
	return Duel.IsExistingMatchingCard(c12670770.filter1,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
-- 卡片发动（e1）的 target 函数：注册3个己方准备阶段后自爆的计数效果，并询问发动时是否同时适用①效果
function c12670770.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 这张卡发动后，第3次的自己准备阶段破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(12670770,4))  --"回合计数"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetCountLimit(1)
	e1:SetCondition(c12670770.sdescon)
	e1:SetOperation(c12670770.sdesop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,3)
	c:RegisterEffect(e1)
	c:SetTurnCounter(0)
	-- 检查发动时双方场上是否存在表侧表示的「电子龙」
	if Duel.IsExistingMatchingCard(c12670770.filter1,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		-- 检查己方卡组是否存在可除外的机械族·光属性怪兽
		and Duel.IsExistingMatchingCard(c12670770.filter2,tp,LOCATION_DECK,0,1,nil)
		-- 弹窗询问玩家是否立即在卡片发动的同时使用①效果
		and Duel.SelectYesNo(tp,aux.Stringid(12670770,0)) then  --"是否现在使用「电子网络」的效果？"
		-- 若玩家选择同时使用①效果，则动态设置操作信息：预计从卡组除外1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
		c:RegisterFlagEffect(12670770,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
		c:RegisterFlagEffect(0,RESET_CHAIN,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(12670770,1))  --"使用效果"
	end
end
-- ①效果（e2）的 target 函数：检查本回合未使用过①效果且卡组有符合条件的怪兽，登记除外操作信息并添加本回合已使用标记
function c12670770.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(12670770)==0
		-- 检查己方卡组是否存在可除外的机械族·光属性怪兽
		and Duel.IsExistingMatchingCard(c12670770.filter2,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从卡组除外1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
	e:GetHandler():RegisterFlagEffect(12670770,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- ①效果的共用处理函数（e1与e2共用）：若本回合已标记使用且卡片仍与效果关联，则从卡组选1只机械族·光属性怪兽除外
function c12670770.operation(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetFlagEffect(12670770)==0 or not e:GetHandler():IsRelateToEffect(e) then return end
	-- 向己方玩家发送选择提示：“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从卡组选择1只可除外的机械族·光属性怪兽
	local g=Duel.SelectMatchingCard(tp,c12670770.filter2,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选怪兽表侧表示除外；【分类提示/YGO402】e1（卡片发动）未设置 SetCategory(CATEGORY_REMOVE)（因发动时可选是否同时适用①效果，仅在 target1 选择适用时才动态 SetOperationInfo）；同时共用此函数的 e2（①效果）也确实漏设了 SetCategory(CATEGORY_REMOVE)，依赖除外分类检测的连锁效果可能无法正确识别
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end
-- 回合计数自爆效果的触发条件：仅在己方回合准备阶段满足
function c12670770.sdescon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为这张卡的控制者
	return tp==Duel.GetTurnPlayer()
end
-- 回合计数自爆效果的处理函数：回合计数加1，达到3时以规则原因破坏自身
function c12670770.sdesop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetTurnCounter()
	ct=ct+1
	c:SetTurnCounter(ct)
	if ct==3 then
		-- 计数达到3时，以规则原因（REASON_RULE）破坏自身
		Duel.Destroy(c,REASON_RULE)
	end
end
-- ②效果的发动条件：检查这张卡送去墓地前的位置是否为场上
function c12670770.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 特殊召唤过滤函数：检查除外区卡片是否为表侧表示、机械族·光属性且能特殊召唤的怪兽
function c12670770.spfilter(c,e,tp)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的誓约代价函数：检查本回合未进入过战斗阶段，并施加本回合不能进行战斗阶段的限制
function c12670770.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方本回合进入战斗阶段的次数是否为0
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_BATTLE_PHASE)==0 end
	-- 这个效果发动的回合，自己不能进行战斗阶段。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BP)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合不能进入战斗阶段的誓约效果注册给己方玩家
	Duel.RegisterEffect(e1,tp)
end
-- ②效果的 target 函数：必发效果始终返回true，并登记从除外区特殊召唤的操作信息（未登记己方魔陷破坏信息）
function c12670770.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计从己方除外区特殊召唤至少1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end
-- 破坏过滤函数：筛选魔法·陷阱卡
function c12670770.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ②效果的处理函数：尽可能将除外的机械族·光属性怪兽特殊召唤（施加不能发动效果限制），然后破坏自己场上全部魔法·陷阱卡
function c12670770.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取己方主要怪兽区的可用空格数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取己方除外区所有表侧表示、机械族·光属性且可特殊召唤的怪兽
	local tg=Duel.GetMatchingGroup(c12670770.spfilter,tp,LOCATION_REMOVED,0,nil,e,tp)
	if ft<=0 or tg:GetCount()==0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向己方玩家发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local g=tg:Select(tp,ft,ft,nil)
	local tc=g:GetFirst()
	while tc do
		-- 逐只将所选怪兽以特殊召唤分解步骤表侧表示特殊召唤到己方场上
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
		-- 这个效果特殊召唤的怪兽不能把效果发动。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
	-- 完成本批所有怪兽的特殊召唤流程
	Duel.SpecialSummonComplete()
	-- 获取自己场上所有魔法·陷阱卡
	local dg=Duel.GetMatchingGroup(c12670770.desfilter,tp,LOCATION_ONFIELD,0,nil)
	-- 将自己场上的魔法·陷阱卡全部以效果破坏；【脚本缺陷/YGO402】破坏自己场上魔陷是②效果的固定处理，但 e3:SetCategory(CATEGORY_SPECIAL_SUMMON) 漏写了 CATEGORY_DESTROY（且 sptg 中也未设置 CATEGORY_DESTROY 的 SetOperationInfo），导致依赖破坏分类检测的效果（如代破/反制）可能无法正确识别此效果
	Duel.Destroy(dg,REASON_EFFECT)
end
