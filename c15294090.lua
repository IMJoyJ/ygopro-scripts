--デステニー・ミラージュ
-- 效果：
-- 自己场上名字带有「命运英雄」的怪兽被对方的卡的效果破坏送去墓地时才能发动。把这个回合被破坏送去墓地的名字带有「命运英雄」的怪兽全部在自己场上特殊召唤。
function c15294090.initial_effect(c)
	-- 自己场上名字带有「命运英雄」的怪兽被对方的卡的效果破坏送去墓地时才能发动。把这个回合被破坏送去墓地的名字带有「命运英雄」的怪兽全部在自己场上特殊召唤。（缺陷：王家长眠之谷相关检测与过滤缺失，详见 id 11）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c15294090.condition)
	e1:SetTarget(c15294090.target)
	e1:SetOperation(c15294090.operation)
	c:RegisterEffect(e1)
end
-- 事件过滤条件：送墓前为自己场上表侧表示的「命运英雄」怪兽
function c15294090.cfilter(c,tp)
	return c:IsPreviousSetCard(0xc008) and c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
end
-- 发动条件：包含效果破坏原因、由对方引发且事件卡组中存在自己场上表侧表示被破坏送墓的「命运英雄」怪兽
function c15294090.condition(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT)~=0 and rp==1-tp and eg:IsExists(c15294090.cfilter,1,nil,tp)
end
-- 特召过滤条件：因破坏原因进入墓地、转移到当前位置的回合为本回合、属于「命运英雄」字段且可以特殊召唤
function c15294090.spfilter(c,e,tp)
	-- 判断卡片是否因破坏送墓、在本回合进入墓地且属于「命运英雄」字段
	return c:IsReason(REASON_DESTROY) and c:GetTurnID()==Duel.GetTurnCount() and c:IsSetCard(0xc008)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标校验：获取双方墓地符合条件的怪兽组 g，要求数量大于 0 且自己主要怪兽区空位数足够，并声明特召操作信息（缺陷：不取对象却以未关联的 g 调用 SetOperationInfo 且未填 LOCATION_GRAVE，王谷无法自动无效）
function c15294090.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取双方墓地中符合特召条件的「命运英雄」怪兽组 g
	local g=Duel.GetMatchingGroup(c15294090.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
	-- 发动时检查存在至少 1 只可特召怪兽，且自己主要怪兽区空位不少于其数量
	if chk==0 then return g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>=g:GetCount() end
	-- 声明当前连锁将特殊召唤 g 中全部怪兽的操作信息（由于 g 未通过 SelectTarget/SetTargetCard 建立关联且 target_param 为 0 而非 LOCATION_GRAVE，王谷 discheck 无法据此识别涉及墓地）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- 效果处理：重新获取双方墓地符合条件的怪兽组 g，若空位数不足或超过 1 只时受青眼精灵龙效果影响则不处理，否则全部表侧特殊召唤到自己场上
function c15294090.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取双方墓地中符合特召条件的「命运英雄」怪兽组 g（真实缺陷 [YGO384]：target 中 SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0) 的 g 是未关联的临时 Group 且 target_param 为 0 而非 LOCATION_GRAVE，导致王家长眠之谷 c47355498 的 discheck 中 v==LOCATION_GRAVE 和 IsRelateToEffect 均不成立而无法自动无效；且此处漏用 aux.NecroValleyFilter / NecroValleyNegateCheck，王谷生效时仍会非法从墓地特殊召唤。应补设正确的墓地 OperationInfo 或在结算时进行王谷过滤/无效检查）
	local g=Duel.GetMatchingGroup(c15294090.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
	-- 获取自己当前可用的主要怪兽区空位数 ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ft<=0 or ft<g:GetCount() or (g:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133)) then return end
	if g:GetCount()>0 then
		-- 将怪兽组 g 全部以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
