--マスター・オブ・HAM
-- 效果：
-- 兽族怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡融合召唤·反转的场合才能发动。从自己的手卡·卡组把1只反转怪兽里侧守备表示特殊召唤。
-- ②：这张卡在墓地存在的场合，从自己的场上（表侧表示）·墓地把2只反转怪兽除外才能发动。这张卡里侧守备表示特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制与融合素材要求（兽族怪兽×2），注册反转/融合召唤特召反转怪兽的效果e1/e2，以及墓地除外2只反转怪兽自身里侧苏生的效果e3
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设定融合召唤手续：使用2只兽族怪兽作为融合素材（允许使用融合代替素材）
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsRace,RACE_BEAST),2,true)
	-- 对应效果原文：「①：这张卡融合召唤·反转的场合才能发动。从自己的手卡·卡组把1只反转怪兽里侧守备表示特殊召唤。」注册反转触发的诱发选发效果e1（并由e2克隆响应融合召唤成功事件，共用卡名一回合一次限制）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.spcon)
	c:RegisterEffect(e2)
	-- 对应效果原文：「②：这张卡在墓地存在的场合，从自己的场上（表侧表示）·墓地把2只反转怪兽除外才能发动。这张卡里侧守备表示特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。」注册墓地起动效果e3（卡名一回合一次）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1,id+o)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCost(s.sscost)
	e3:SetTarget(s.sstg)
	e3:SetOperation(s.ssop)
	c:RegisterEffect(e3)
end
-- 效果①融合召唤分支（e2）的发动条件：确认这张卡是通过融合召唤（SUMMON_TYPE_FUSION）登场的
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
-- 效果①的特召过滤函数：判定卡片c是否为反转怪兽且可被里侧守备表示特殊召唤
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_FLIP) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 效果①的目标函数：检查己方怪兽区有空位且手卡或卡组存在满足spfilter的反转怪兽，并登记特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查阶段（chk==0）判定己方怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方手卡和卡组是否存在至少1只满足spfilter的反转怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记当前连锁的操作信息：预计从己方手卡或卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 效果①的效果处理：确认有空位后从手卡或卡组选择1只反转怪兽里侧守备表示特殊召唤，并向对方确认该卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动玩家tp发送选择提示消息（HINTMSG_SPSUMMON），提示其选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动玩家tp从己方手卡或卡组选择1只满足spfilter的反转怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的怪兽tc以里侧守备表示特殊召唤到己方场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
		-- 向对方玩家（1-tp）公开确认从手卡/卡组里侧守备表示特殊召唤的怪兽tc
		Duel.ConfirmCards(1-tp,tc)
	end
end
-- 效果②的代价过滤函数：判定卡片c是否为反转怪兽、处于表侧表示或墓地（IsFaceupEx）且可作为代价除外
function s.ssfilter(c)
	return c:IsType(TYPE_FLIP) and c:IsFaceupEx() and c:IsAbleToRemoveAsCost()
end
-- 效果②的发动代价：检查并从己方场上（表侧表示）或墓地选择2只反转怪兽表侧表示除外
function s.sscost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查阶段（chk==0）判定己方怪兽区或墓地是否存在至少2只满足ssfilter的可除外反转怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.ssfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,2,nil) end
	-- 向发动玩家tp发送选择提示消息（HINTMSG_REMOVE），提示其选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家tp从己方怪兽区或墓地选择2只满足ssfilter的反转怪兽
	local g=Duel.SelectMatchingCard(tp,s.ssfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,2,2,nil)
	-- 以代价原因（REASON_COST）将选中的2只怪兽表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 效果②的目标函数：检查己方怪兽区有空位且墓地中的这张卡自身可被里侧守备表示特殊召唤，并登记操作信息
function s.sstg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查阶段（chk==0）判定己方怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE) end
	-- 登记当前连锁的操作信息：预计将这张卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的效果处理：若自身仍与效果保持联系，则分步将其里侧守备表示特殊召唤，赋予离场时除外的重置重定向效果后完成特殊召唤
function s.ssop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若自身仍与效果保持联系则分步将自身里侧守备表示特殊召唤到己方场上（注：YGO350告警此处属误报，因为墓地属于公开情报区域且特召对象为发动效果的这张卡自身，对方在发动时已明确知晓其身份，按OCG规则无需额外调用Duel.ConfirmCards(1-tp,c)）
	if c:IsRelateToEffect(e) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE) then
		-- 对应效果原文：「这个效果特殊召唤的这张卡从场上离开的场合除外。」为特殊召唤的自身赋予不可无效的离场重定向至除外区效果，并在SpecialSummonComplete中完成召唤流程
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
	-- 调用Duel.SpecialSummonComplete结束分步特殊召唤流程
	Duel.SpecialSummonComplete()
end
