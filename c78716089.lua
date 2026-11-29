--予幻なき世界に託す約束
local s,id,o=GetID()
-- 初始化卡片，注册发动效果e1与墓地快速起动特殊召唤效果e2
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从自己的手卡以及自己场上的表侧表示怪兽之中把1只「米底乌斯」怪兽除外才能发动。从额外卡组特殊召唤的场上的怪兽全部除外。那之后，可以从自己墓地把1只「神艺」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的表侧表示怪兽的种族有3种以上的场合，把墓地的这张卡除外才能发动。自己的除外状态的1只「米底乌斯」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	-- 设置将墓地的这张卡本身除外作为发动代价的通用代价函数
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 过滤可作为效果①代价除外的卡：手卡或自己怪兽区表侧表示的「米底乌斯」怪兽，且除其外场上存在可除外的额外卡组特召怪兽
function s.cfilter(c,tp)
	return c:IsFaceupEx() and c:IsSetCard(0x1e8) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
		-- 检查除代价卡外双方怪兽区是否仍存在从额外卡组特殊召唤且可除外的怪兽
		and Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c)
end
-- 过滤场上从额外卡组特殊召唤且可被除外的怪兽
function s.rmfilter(c)
	return c:IsSummonLocation(LOCATION_EXTRA) and c:IsAbleToRemove()
end
-- 效果①的代价函数：从手卡或自己怪兽区选择1只满足条件的「米底乌斯」怪兽表侧除外
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区或手卡是否存在满足cfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,nil,tp) end
	-- 发送选择提示，提示玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己怪兽区·手卡选择1只满足条件的「米底乌斯」怪兽
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,1,nil,tp)
	-- 将选择的怪兽表侧除外作为发动代价
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 效果①的目标函数：检查发动条件并设置除外场上额外卡组特召怪兽的操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查代价是否已支付或双方怪兽区是否存在可除外的从额外卡组特殊召唤的怪兽
	if chk==0 then return e:IsCostChecked() or Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 获取双方怪兽区所有从额外卡组特殊召唤且可除外的怪兽组
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置将获取到的怪兽组全部除外的作用信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),0,0)
end
-- 过滤墓地中可被特殊召唤的「神艺」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1cd) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的处理函数：将场上所有从额外卡组特召的怪兽除外，那之后可从自己墓地特殊召唤1只「神艺」怪兽
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区所有符合条件的从额外卡组特殊召唤的怪兽
	local g=Duel.GetMatchingGroup(s.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 将这些怪兽表侧表示除外，并检查是否至少有1只成功移动到除外区
	if g:GetCount()>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)~=0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_REMOVED)
		-- 检查自己怪兽区是否至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在不受王家长眠之谷限制且可特召的「神艺」怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 询问玩家是否从自己墓地特殊召唤1只「神艺」怪兽
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 中断当前效果处理，使之后的墓地特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 发送选择提示，提示玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地选择1只不受王家长眠之谷影响且可特召的「神艺」怪兽
		local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		-- 将选中的「神艺」怪兽在自己场上表侧表示特殊召唤
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 效果②的发动条件函数：检查自己场上的表侧表示怪兽种族是否达到3种以上
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区所有表侧表示的怪兽组
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
	return g:GetClassCount(Card.GetRace)>2
end
-- 过滤除外状态中表侧表示且可特殊召唤的「米底乌斯」怪兽
function s.spfilter2(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x1e8) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标函数：检查怪兽区空位以及除外区是否存在可特召的「米底乌斯」怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查除自身外自己的除外区是否存在可特殊召唤的「米底乌斯」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_REMOVED,0,1,e:GetHandler(),e,tp) end
	-- 设置从除外区特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED)
end
-- 效果②的处理函数：从自己除外区选择1只表侧表示「米底乌斯」怪兽表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否有空位，若无则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送选择提示，提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己的除外区选择1只表侧表示且可特召的「米底乌斯」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「米底乌斯」怪兽在自己场上表侧表示特殊召唤
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
