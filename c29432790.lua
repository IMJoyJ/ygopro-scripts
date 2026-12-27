--青き眼の激臨
-- 效果：
-- 这张卡发动的回合，自己不是「青眼白龙」不能召唤·特殊召唤。
-- ①：包含这张卡的自己的手卡·场上·墓地的卡全部里侧表示除外，从卡组把最多3只「青眼白龙」特殊召唤。
function c29432790.initial_effect(c)
	-- 注册卡片记载的卡名代码列表：本卡文本记载了「青眼白龙」(89631139)。
	aux.AddCodeList(c,89631139)
	-- ①：包含这张卡的自己的手卡·场上·墓地的卡全部里侧表示除外，从卡组把最多3只「青眼白龙」特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCost(c29432790.cost)
	e1:SetTarget(c29432790.target)
	e1:SetOperation(c29432790.activate)
	c:RegisterEffect(e1)
	-- 注册自定义行动计数器(29432790)，追踪本回合玩家进行的召唤(不含盖放)操作，满足 counterfilter 的卡不计入违规次数。
	Duel.AddCustomActivityCounter(29432790,ACTIVITY_SUMMON,c29432790.counterfilter)
	-- 注册自定义行动计数器(29432790)，追踪本回合玩家进行的特殊召唤操作，满足 counterfilter 的卡不计入违规次数；静态提示 YGO346 建议补 c:IsFaceup()，但此处过滤的是精确卡号 c:IsCode(89631139) 而非属性/种族/字段，ocgcore 中 card::get_code() 在里侧时仍返回原卡名(且里侧时改名效果不生效)，属偏保守提示/合法惯用法。
	Duel.AddCustomActivityCounter(29432790,ACTIVITY_SPSUMMON,c29432790.counterfilter)
end
-- 自定义行动计数器的过滤函数：若召唤/特殊召唤的怪兽卡号是「青眼白龙」(89631139)则返回 true（允许），否则返回 false（计入违规次数）。
function c29432790.counterfilter(c)
	return c:IsCode(89631139)
end
-- 发动代价检查函数：检查本回合自己是否没有召唤或特殊召唤过「青眼白龙」以外的怪兽，发动后施加本回合的召唤·特殊召唤限制誓约。
function c29432790.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认本回合自己进行过的非「青眼白龙」召唤次数为 0。
	if chk==0 then return Duel.GetCustomActivityCount(29432790,tp,ACTIVITY_SUMMON)==0
		-- 发动条件检查：确认本回合自己进行过的非「青眼白龙」特殊召唤次数为 0。
		and Duel.GetCustomActivityCount(29432790,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是「青眼白龙」不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c29432790.splimit)
	-- 对玩家 tp 注册本回合生效的禁止特殊召唤「青眼白龙」以外怪兽的誓约效果 e1。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	-- 对玩家 tp 注册本回合生效的禁止召唤「青眼白龙」以外怪兽的誓约效果 e2。
	Duel.RegisterEffect(e2,tp)
end
-- 召唤·特殊召唤限制条件：除「青眼白龙」(89631139)外的怪兽一律返回 true（禁止召唤·特殊召唤）。
function c29432790.splimit(e,c)
	return not c:IsCode(89631139)
end
-- 特殊召唤候选怪兽过滤函数：检查该卡是否是「青眼白龙」(89631139)且可以被此效果正常特殊召唤。
function c29432790.spfilter(c,e,tp)
	return c:IsCode(89631139) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标检查函数：获取自己手卡·场上·墓地全部可里侧表示除外的卡，并确认卡组存在可特殊召唤的「青眼白龙」且这些卡除外后怪兽区仍有空位。
function c29432790.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己手卡·场上·墓地中全部能以里侧表示除外的卡片组 g。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,nil,tp,POS_FACEDOWN)
	-- 发动时检查：确认自己卡组中至少存在 1 只符合 spfilter 条件的「青眼白龙」。
	if chk==0 then return Duel.IsExistingMatchingCard(c29432790.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
		-- 发动时检查：确认待除外的卡组 g 非空，且这些卡离开后自己怪兽区至少有 1 个可用空位。
		and g:GetCount()>0 and Duel.GetMZoneCount(tp,g)>0 end
	-- 设置操作信息：预计将卡片组 g（包含自己手卡·场上·墓地的卡）全部除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE)
	-- 设置操作信息：预计从自己卡组特殊召唤至少 1 只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：若本卡仍与效果关联，则将自己手卡·场上·墓地的卡全部里侧表示除外，再从卡组最多特殊召唤 3 只「青眼白龙」。
function c29432790.activate(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsRelateToEffect(e) then return end
	-- 重新获取效果处理时自己手卡·场上·墓地中全部能以里侧表示除外的卡片组 g。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,0,nil,tp,POS_FACEDOWN)
	-- 将卡片组 g 全部以里侧表示、效果原因除外，且确认实际除外数量大于 0 后再继续执行后续特殊召唤。
	if Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)>0 then
		-- 获取当前自己怪兽区可用的空位数量，作为本次最多可特殊召唤数量的上限（后续再与 3 取小，并受「青眼精灵龙」等限制影响）。
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<=0 then return end
		if ft>3 then ft=3 end
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		-- 向玩家 tp 发送选择提示：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家 tp 从卡组中选择 1 至 ft 只符合 spfilter 条件的「青眼白龙」。
		local sg=Duel.SelectMatchingCard(tp,c29432790.spfilter,tp,LOCATION_DECK,0,1,ft,nil,e,tp)
		if sg:GetCount()>0 then
			-- 将选中的「青眼白龙」以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
