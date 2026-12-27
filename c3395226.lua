--幻奏の音姫プロディジー・モーツァルト
-- 效果：
-- 这张卡的效果发动的回合，自己不能把光属性以外的怪兽特殊召唤。
-- ①：1回合1次，自己主要阶段才能发动。从手卡把1只天使族·光属性怪兽特殊召唤。
function c3395226.initial_effect(c)
	-- ①：1回合1次，自己主要阶段才能发动。从手卡把1只天使族·光属性怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3395226,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c3395226.spcost)
	e1:SetTarget(c3395226.sptg)
	e1:SetOperation(c3395226.spop)
	c:RegisterEffect(e1)
	-- 注册自定义特殊召唤活动计数器3395226，记录本回合是否特殊召唤过非光属性怪兽。【诊断确认 YGO346 Info】counterfilter仅检查IsAttribute(ATTRIBUTE_LIGHT)未检查IsFaceup()；按OCG裁定里侧特召的怪兽属性不公开，若此前曾里侧特召光属性怪兽会漏判而误允许发动本卡效果，建议补充c:IsFaceup()判定。
	Duel.AddCustomActivityCounter(3395226,ACTIVITY_SPSUMMON,c3395226.counterfilter)
end
-- 计数器过滤函数counterfilter：返回true表示本次特殊召唤符合“光属性”要求，不会触发限制计数。建议补充c:IsFaceup()以正确拦截里侧守备表示特殊召唤。
function c3395226.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT)
end
-- ①效果的代价函数spcost：检查本回合是否未特殊召唤过光属性以外的怪兽，并注册本回合禁止特殊召唤光属性以外怪兽的誓约效果。
function c3395226.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 誓约检查：确认本回合特殊召唤活动计数器3395226计数为0（未曾特殊召唤过非光属性怪兽）。
	if chk==0 then return Duel.GetCustomActivityCount(3395226,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡的效果发动的回合，自己不能把光属性以外的怪兽特殊召唤。【脚本缺陷 YGO392】所调用的splimit使用c:GetAttribute()~=ATTRIBUTE_LIGHT，面对多属性怪兽会错判，应改用c:IsNonAttribute(ATTRIBUTE_LIGHT)。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c3395226.splimit)
	-- 向自己注册本回合生效的禁止特殊召唤光属性以外怪兽的誓约效果。
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制过滤函数splimit：返回true表示禁止特殊召唤该怪兽。【脚本缺陷 YGO392】使用c:GetAttribute()~=ATTRIBUTE_LIGHT在面对同时具备光属性与其他属性的多属性怪兽时返回值不是单一ATTRIBUTE_LIGHT，会错误禁止其特殊召唤，应改用c:IsNonAttribute(ATTRIBUTE_LIGHT)。
function c3395226.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 判断怪兽是否为非光属性以决定是否禁止特殊召唤。【脚本缺陷 YGO392】此处使用了c:GetAttribute()~=ATTRIBUTE_LIGHT，面对多属性怪兽（例如同时拥有光属性和其他属性的怪兽，位组合值不等于单一ATTRIBUTE_LIGHT）会错判为“光属性以外”并错误封锁其特殊召唤（官方FAQ fid=23509）；应改用c:IsNonAttribute(ATTRIBUTE_LIGHT)或c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_LIGHT)。
	return c:GetAttribute()~=ATTRIBUTE_LIGHT
end
-- 过滤函数filter：判断卡片是否为可由本效果正规特殊召唤的天使族·光属性怪兽。
function c3395226.filter(c,e,tp)
	return c:IsRace(RACE_FAIRY) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标函数sptg：检查自己怪兽区有空位且手卡有满足filter条件的怪兽，并登记特殊召唤操作信息。
function c3395226.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己主要怪兽区有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认手卡中存在可特殊召唤的天使族·光属性怪兽。
		and Duel.IsExistingMatchingCard(c3395226.filter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记操作信息：预计从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ①效果的处理函数spop：再次确认空位后，从手卡选择1只天使族·光属性怪兽表侧表示特殊召唤。
function c3395226.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己怪兽区有空位，否则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在手卡中选择1只符合filter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c3395226.filter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
