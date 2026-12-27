--粉砕せし破壊神
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次，那些发动和效果不会被无效化。
-- ①：从自己的手卡·墓地选1只「欧贝利斯克之巨神兵」特殊召唤。这个效果特殊召唤的怪兽在这个回合不受对方的效果影响。
-- ②：自己场上有「欧贝利斯克之巨神兵」存在的状态，自己为让卡的效果发动而把自己场上的怪兽2只以上同时解放的场合，把墓地的这张卡除外才能发动。对方墓地的怪兽全部除外，给与对方那个数量×500伤害。
local s,id,o=GetID()
-- 初始化卡片效果：注册「欧贝利斯克之巨神兵」卡名关联，并分别注册①效果（特殊召唤并赋予抗性）与②效果（墓地除外清对方墓地怪兽并给予伤害）
function s.initial_effect(c)
	-- 向引擎登记本卡卡文记载了「欧贝利斯克之巨神兵」（10000000）的卡名，供卡名关联检索效果判定
	aux.AddCodeList(c,10000000)
	-- 这个卡名的①的效果1回合只能使用1次，那些发动和效果不会被无效化。①：从自己的手卡·墓地选1只「欧贝利斯克之巨神兵」特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CANNOT_INACTIVATE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次，那些发动和效果不会被无效化。②：自己场上有「欧贝利斯克之巨神兵」存在的状态，自己为让卡的效果发动而把自己场上的怪兽2只以上同时解放的场合，把墓地的这张卡除外才能发动。对方墓地的怪兽全部除外，给与对方那个数量×500伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_RELEASE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CANNOT_INACTIVATE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CAN_FORBIDDEN)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.rmcon)
	-- ②效果的发动代价：把墓地的这张卡除外（使用 aux.bfgcost 通用代价函数）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
end
-- 过滤函数：判定卡片是否为「欧贝利斯克之巨神兵」且可以被该效果正常特殊召唤
function s.spfilter(c,e,tp)
	return c:IsCode(10000000) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的 Target 回调：在发动检测时确认自己怪兽区域有空位且手卡·墓地存在可特殊召唤的「欧贝利斯克之巨神兵」
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时确认自己怪兽区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检测时确认自己手卡或墓地存在至少1只满足 s.spfilter 条件的「欧贝利斯克之巨神兵」
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：将从自己手卡或墓地特殊召唤1只怪兽（不取对象，目标位置不确定）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- ①效果的 Operation 回调：从手卡·墓地选1只「欧贝利斯克之巨神兵」特殊召唤，并为其附加本回合不受对方效果影响的客户端提示与免疫效果
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区域是否仍有空位，若无则不处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向己方玩家发送选择提示「请选择要特殊召唤的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡·墓地选择1只满足 s.spfilter 且不受「王家长眠之谷」等效果阻挡的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 分步尝试将选中的怪兽在自己场上表侧表示特殊召唤，成功时进入抗性效果注册分支
	if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的怪兽在这个回合不受对方的效果影响。（后续同时包含②效果的相关辅助函数与操作逻辑）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,2))  --"「粉碎的破坏神」效果适用中"
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		-- 【脚本缺陷/无效代码（YGO302）】单卡效果 e1（EFFECT_TYPE_SINGLE + EFFECT_IMMUNE_EFFECT）设置了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE；根据 ocgcore/effect.cpp，缺少该标志时引擎不会检查 in_range，此 SetRange 完全无效。因 e1 带有 RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END，离场会自动重置，故场上实际抗性不受影响；建议补充 EFFECT_FLAG_SINGLE_RANGE 或删除多余的 SetRange
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetValue(s.efilter)
		e1:SetOwnerPlayer(tp)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1,true)
	end
	-- 完成分步特殊召唤流程并触发相关时点
	Duel.SpecialSummonComplete()
end
-- 免疫判定函数：仅对与当前效果控制者（发动时的 tp）不同的对方玩家的效果免疫
function s.efilter(e,re)
	return e:GetOwnerPlayer()~=re:GetOwnerPlayer()
end
-- 过滤函数：判定解放的卡在离场前是否位于自己怪兽区域且控制者为自己
function s.cfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
end
-- 过滤函数：判定场上是否存在表侧表示的「欧贝利斯克之巨神兵」
function s.cfilter1(c)
	return c:IsCode(10000000) and c:IsFaceup()
end
-- 过滤函数：判定被解放离场的卡中是否包含原本在自己怪兽区域表侧表示的「欧贝利斯克之巨神兵」
function s.cfilter2(c,tp)
	return c:IsCode(10000000) and s.cfilter(c,tp) and c:IsPreviousPosition(POS_FACEUP)
end
-- ②效果的发动条件：由卡片效果发动的代价同时解放自己怪兽区域2只以上怪兽，且此时自己场上仍有表侧表示的「欧贝利斯克之巨神兵」或本次解放中包含了表侧表示的「欧贝利斯克之巨神兵」
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:IsActivated() and r&REASON_COST~=0 and eg:IsExists(s.cfilter,2,nil,tp)
		-- 判定当前自己场上是否存在表侧表示的「欧贝利斯克之巨神兵」
		and (Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_ONFIELD,0,1,nil)
			or eg:IsExists(s.cfilter2,1,nil,tp))
end
-- 过滤函数：判定卡片是否为怪兽且可以被除外
function s.rmfilter(c)
	return c:IsAbleToRemove() and c:IsType(TYPE_MONSTER)
end
-- ②效果的 Target 回调：检测对方墓地是否存在可除外的怪兽，并设置除外与伤害的操作信息
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时确认对方墓地至少有1只可被除外的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,0,LOCATION_GRAVE,1,nil) end
	-- 获取对方墓地所有满足 s.rmfilter 条件（可除外的怪兽）的卡片组
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,0,LOCATION_GRAVE,nil)
	-- 设置操作信息：将对方墓地符合条件的怪兽全部除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,#g,0,0)
	-- 设置操作信息：预计给与对方「当前可除外怪兽数量×500」的效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,#g*500)
end
-- ②效果的 Operation 回调：将对方墓地所有可除外的怪兽除外，若至少除外了1只则给与对方实际除外数量×500的效果伤害
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新获取对方墓地所有可被除外的怪兽卡组
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,0,LOCATION_GRAVE,nil)
	-- 将获取的对方墓地怪兽全部表侧表示除外，并记录实际除外的数量 ct
	local ct=Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	if ct>0 then
		-- 以效果伤害给与对方 ct×500 点伤害
		Duel.Damage(1-tp,ct*500,REASON_EFFECT)
	end
end
