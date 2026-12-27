--対壊獣用決戦兵器メカサンダー・キング
-- 效果：
-- 这个卡名的④的效果在决斗中只能使用1次。
-- ①：双方的主要阶段把这张卡从手卡丢弃才能发动。选原本持有者是对方的自己场上1只「坏兽」怪兽除外。那之后，可以从自己墓地选1只怪兽特殊召唤。
-- ②：「坏兽」怪兽在自己场上只能有1只表侧表示存在。
-- ③：场上的这张卡不受其他的「坏兽」卡的效果影响，不会被和「坏兽」怪兽的战斗破坏。
-- ④：自己结束阶段才能发动。这张卡从墓地特殊召唤。
function c29913783.initial_effect(c)
	-- 实现②效果：限制「坏兽」（0xd3）怪兽在自己怪兽区（LOCATION_MZONE）只能有1只表侧表示存在。
	c:SetUniqueOnField(1,0,aux.FilterBoolFunction(Card.IsSetCard,0xd3),LOCATION_MZONE)
	-- ①：双方的主要阶段把这张卡从手卡丢弃才能发动。选原本持有者是对方的自己场上1只「坏兽」怪兽除外。那之后，可以从自己墓地选1只怪兽特殊召唤。【脚本缺陷提示】e1未声明CATEGORY_GRAVE_SPSUMMON且sptg未标注LOCATION_GRAVE，会导致《屋敷童》等无法连锁。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(29913783,0))  --"除外坏兽并苏生"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMING_MAIN_END)
	e1:SetCondition(c29913783.spcon)
	e1:SetCost(c29913783.spcost)
	e1:SetTarget(c29913783.sptg)
	e1:SetOperation(c29913783.spop)
	c:RegisterEffect(e1)
	-- ③（前半）：这张卡不会被和「坏兽」怪兽的战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(c29913783.indval)
	c:RegisterEffect(e2)
	-- ③（后半）：场上的这张卡不受其他的「坏兽」卡的效果影响（仅在LOCATION_MZONE生效的永续效果）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetValue(c29913783.efilter)
	c:RegisterEffect(e3)
	-- ④：这个卡名的④的效果在决斗中只能使用1次。自己结束阶段才能发动。这张卡从墓地特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(29913783,1))  --"这张卡特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,29913783+EFFECT_COUNT_CODE_DUEL)
	e4:SetCondition(c29913783.spcon2)
	e4:SetTarget(c29913783.sptg2)
	e4:SetOperation(c29913783.spop2)
	c:RegisterEffect(e4)
end
-- ①效果的发动条件函数spcon：限定仅在自己或对方的主要阶段1或主要阶段2可以发动。
function c29913783.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为主要阶段1（PHASE_MAIN1）或主要阶段2（PHASE_MAIN2）。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- ①效果的发动代价函数spcost：将手卡的这张卡丢弃送去墓地作为发动代价。
function c29913783.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 以代价+丢弃原因（REASON_COST+REASON_DISCARD）将手卡的这张卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 定义除外过滤函数rmfilter：筛选自己场上表侧表示、原本持有者为对方（1-tp）且可被除外的「坏兽」（0xd3）怪兽。
function c29913783.rmfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xd3) and c:IsAbleToRemove() and c:GetOwner()==1-tp
end
-- ①效果的发动检查与信息设置函数sptg：检查自己场上是否存在符合条件的对方原持有的「坏兽」怪兽，并设置除外操作信息。
function c29913783.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己怪兽区存在至少1只满足rmfilter条件的「坏兽」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c29913783.rmfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 设置当前连锁的操作信息：类型为除外（CATEGORY_REMOVE），预计从自己怪兽区除外1张卡。【脚本缺陷】未声明墓地特殊召唤相关的CATEGORY_GRAVE_SPSUMMON或LOCATION_GRAVE信息，影响《屋敷童》等连锁判定。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_MZONE)
end
-- 定义苏生过滤函数spfilter：筛选能够以此效果在自己场上表侧表示特殊召唤的怪兽。
function c29913783.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- ①效果的处理函数spop：先从自己场上选1只满足条件的「坏兽」怪兽除外，成功后再可选从自己墓地选1只怪兽表侧表示特殊召唤。
function c29913783.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己（tp）发送提示信息，准备选择要除外的「坏兽」怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己怪兽区选择1只满足rmfilter条件的「坏兽」怪兽（g）。
	local g=Duel.SelectMatchingCard(tp,c29913783.rmfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	local tc=g:GetFirst()
	-- 以效果原因将选中的「坏兽」怪兽tc表侧表示除外，并确认除外成功。
	if tc and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0
		-- 检查自己墓地是否存在不受「王家长眠之谷」限制（aux.NecroValleyFilter）且可特殊召唤的怪兽。
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c29913783.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 检查自己怪兽区是否至少有1个可用的空怪兽格。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 询问玩家是否继续执行“从自己墓地选1只怪兽特殊召唤”的可选处理。
		and Duel.SelectYesNo(tp,aux.Stringid(29913783,2)) then  --"是否从墓地特殊召唤？"
		-- 中断当前效果，使之前的除外处理与之后的墓地特殊召唤视为不同时处理（符合官方裁定）。
		Duel.BreakEffect()
		-- 向自己（tp）发送提示信息，准备选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己墓地选择1只不受王谷影响且可特殊召唤的怪兽（g）。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c29913783.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		-- 【真缺陷 / YGO265】将选中的墓地怪兽g以表侧表示特殊召唤到自己场上。错误原因：效果e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE，未声明CATEGORY_GRAVE_SPSUMMON，且sptg中的SetOperationInfo未标注LOCATION_GRAVE。实际影响：按《屋敷童》(c73642296)等脚本逻辑，引擎无法识别本效果包含从墓地特殊召唤的处理，导致《屋敷童》《闭锁世界的冥神》无法连锁此①效果。正确思路：在e1:SetCategory中补充CATEGORY_GRAVE_SPSUMMON（标准可选苏生效果惯用法，参见官方FAQ fid=23215）。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果战破抗性的Value函数indval：当战斗对手属于「坏兽」（0xd3）字段时返回true，表示不会被战斗破坏。
function c29913783.indval(e,c)
	return c:IsSetCard(0xd3)
end
-- ③效果效果免疫的Value函数efilter：当发动效果的卡属于「坏兽」（0xd3）字段时返回true，使这张卡不受其效果影响。
function c29913783.efilter(e,te)
	return te:GetHandler():IsSetCard(0xd3)
end
-- ④效果的发动条件函数spcon2：限定仅在自己的结束阶段可以发动。
function c29913783.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己（tp）。
	return tp==Duel.GetTurnPlayer()
end
-- ④效果的发动检查与信息设置函数sptg2：确认自身可被特殊召唤且自己怪兽区有空位，并设置特殊召唤操作信息。
function c29913783.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认墓地中的这张卡自身满足特殊召唤条件，且自己怪兽区有空怪兽格。
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 设置当前连锁的操作信息：类型为特殊召唤（CATEGORY_SPECIAL_SUMMON），对象为这张卡自身（e:GetHandler()）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ④效果的处理函数spop2：若墓地中的这张卡仍与效果保持联系，则将其表侧表示特殊召唤到自己场上。
function c29913783.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡自身以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
