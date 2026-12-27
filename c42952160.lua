--冥府の合わせ鏡
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：对方的攻击·效果让自己受到伤害时才能发动。受到的伤害种类的以下效果适用。
-- ●战斗：把持有那个数值以下的攻击力的1只怪兽从自己墓地特殊召唤，那次伤害步骤结束后战斗阶段结束。
-- ●效果：给与对方那个数值2倍的伤害。
local s,id,o=GetID()
-- 注册陷阱卡「冥府的两镜相照」的两个发动分支：战斗伤害时触发的e1与效果伤害时触发的e2（共用同一回合1张誓约次数限制）。
function s.initial_effect(c)
	-- ①：对方的攻击·效果让自己受到伤害时才能发动。●战斗：把持有那个数值以下的攻击力的1只怪兽从自己墓地特殊召唤，那次伤害步骤结束后战斗阶段结束。（与效果分支共用这个卡名的卡1回合只能发动1张）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"战斗"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ●效果：给与对方那个数值2倍的伤害。（与战斗分支共用这个卡名的卡1回合只能发动1张）【脚本缺陷】e2误带CATEGORY_GRAVE_SPSUMMON分类（该分类应属于墓地苏生的e1而非只造成效果伤害的e2）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2))  --"效果"
	e2:SetCategory(CATEGORY_DAMAGE+CATEGORY_GRAVE_SPSUMMON)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetCode(EVENT_DAMAGE)
	e2:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCondition(s.dacon)
	e2:SetOperation(s.daop)
	c:RegisterEffect(e2)
end
-- 战斗伤害分支e1的发动条件spcon：检查伤害玩家为自己（ep==tp）且攻击怪兽由对方控制。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断受到战斗伤害的玩家ep是否为发动者tp，且此次攻击的怪兽由对方（1-tp）控制。
	return ep==tp and Duel.GetAttacker():IsControler(1-tp)
end
-- 定义特召筛选函数filter：检查怪兽攻击力是否在伤害数值v以下且可被特殊召唤。
function s.filter(c,v,e,tp)
	return c:IsAttackBelow(v) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 战斗伤害分支e1的target函数sptg：检查特召条件并设置墓地特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）是否满足发动条件。【脚本缺陷】r&REASON_EFFECT>0属于冗余残留逻辑（e1仅响应EVENT_BATTLE_DAMAGE，正常不会为效果伤害），仅应保留检查自己怪兽区有空位且墓地有攻击力不高于伤害值ev的可特召怪兽。
	if chk==0 then return r&REASON_EFFECT>0 or Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil,ev,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON），预计从自己墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 战斗伤害分支e1的处理函数spop：从自己墓地特殊召唤1只攻击力不高于战斗伤害值的怪兽，并在特召成功时注册本伤害步骤结束时跳过战斗阶段的全局效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 计算ss表示是否有空位且墓地存在满足aux.NecroValleyFilter(s.filter)的怪兽。【脚本缺陷】该局部变量ss定义后从未被使用，导致王家长眠之谷过滤和空位判断完全失效。
	local ss=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.filter),tp,LOCATION_GRAVE,0,1,nil,ev,e,tp)
	-- 向tp发送选择提示消息HINTMSG_SPSUMMON（请选择要特殊召唤的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让tp从自己墓地选择1只满足filter的怪兽。【脚本缺陷】此处未传入aux.NecroValleyFilter(s.filter)且未在前面判断空位，受王家长眠之谷影响时仍可能弹出选择框。
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil,ev,e,tp)
	-- 将选中的怪兽g以表侧表示特殊召唤到自己场上，并检查是否特召成功（数量>0）。
	if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 那次伤害步骤结束后战斗阶段结束；以及效果伤害分支e2（给与对方那个数值2倍的伤害）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_DAMAGE_STEP_END)
		e1:SetOperation(s.skipop)
		-- 设置全局连续效果e1的重置时机。【脚本缺陷/YGO334】e1是通过Duel.RegisterEffect注册的全局效果，仅响应RESET_PHASE/RESET_CHAIN，此处混入RESET_EVENT+RESETS_STANDARD会被引擎忽略，属于无效标志，应简化为RESET_PHASE+PHASE_DAMAGE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		-- 将伤害步骤结束时强制跳过战斗阶段的连续效果e1注册为对tp生效的全局效果。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 全局效果e1的处理函数skipop：在伤害步骤结束时跳过当前回合玩家的战斗阶段。
function s.skipop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用Duel.SkipPhase跳过当前回合玩家的战斗阶段（PHASE_BATTLE），使其在战斗步骤重置并结束战斗阶段。
	Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
end
-- 效果伤害分支e2的发动条件dacon：检查受到伤害的是自己（ep==tp）、伤害原因为效果伤害（REASON_EFFECT）且由对方（rp==1-tp）造成。
function s.dacon(e,tp,eg,ep,ev,re,r,rp)
	if ep~=tp then return false end
	return r&REASON_EFFECT>0 and rp==1-tp
end
-- 效果伤害分支e2的处理函数daop：给与对方相当于所受效果伤害ev的2倍的效果伤害。
function s.daop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因给与对方玩家（1-tp）数值为ev*2的效果伤害。
	Duel.Damage(1-tp,ev*2,REASON_EFFECT)
end
