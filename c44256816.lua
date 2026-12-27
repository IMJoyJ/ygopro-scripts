--独奏の第1楽章
-- 效果：
-- 「独奏的第1乐章」在1回合只能发动1张，这张卡发动的回合，自己不是「幻奏」怪兽不能特殊召唤。
-- ①：自己场上没有怪兽存在的场合才能发动。从手卡·卡组把1只4星以下的「幻奏」怪兽特殊召唤。
function c44256816.initial_effect(c)
	-- 「独奏的第1乐章」在1回合只能发动1张，①：自己场上没有怪兽存在的场合才能发动。从手卡·卡组把1只4星以下的「幻奏」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,44256816+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c44256816.condition)
	e1:SetCost(c44256816.cost)
	e1:SetTarget(c44256816.target)
	e1:SetOperation(c44256816.activate)
	c:RegisterEffect(e1)
	-- 注册自定义操作计数器（44256816），记录自己是否特殊召唤过不满足counterfilter条件的怪兽（Info/YGO346提示：counterfilter未校验c:IsFaceup()，若严格按OCG里侧怪兽无公开字段裁定，建议补充IsFaceup判定，当前属严谨性提示）
	Duel.AddCustomActivityCounter(44256816,ACTIVITY_SPSUMMON,c44256816.counterfilter)
end
-- 计数器过滤函数：判断特殊召唤的怪兽是否属于「幻奏」字段（0x9b）（未校验c:IsFaceup()，若发生里侧表示特殊召唤则无法正确拦截）
function c44256816.counterfilter(c)
	return c:IsSetCard(0x9b)
end
-- 发动条件：检查自己场上是否没有怪兽存在
function c44256816.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己主要与额外怪兽区域的怪兽数量是否为0
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
-- 发动代价函数：校验本回合未曾特殊召唤「幻奏」以外的怪兽，并注册本回合禁止特殊召唤「幻奏」以外怪兽的誓约效果
function c44256816.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自定义计数器44256816的计数是否为0（即本回合未特殊召唤过非「幻奏」怪兽）
	if chk==0 then return Duel.GetCustomActivityCount(44256816,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是「幻奏」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabelObject(e)
	e1:SetTarget(c44256816.splimit)
	-- 向自己注册持续到回合结束时的誓约效果e1（禁止特殊召唤非「幻奏」怪兽）
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制函数：返回true表示禁止特殊召唤（即不是「幻奏」字段的怪兽）
function c44256816.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x9b)
end
-- 过滤函数：筛选4星以下、属于「幻奏」字段且可被本效果特殊召唤的怪兽
function c44256816.filter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsSetCard(0x9b) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标函数：检查自己怪兽区有空位且手卡·卡组存在符合条件的「幻奏」怪兽
function c44256816.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区可用空格数是否大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查手卡·卡组是否存在至少1只满足filter条件的4星以下「幻奏」怪兽
		and Duel.IsExistingMatchingCard(c44256816.filter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置当前连锁的特殊召唤操作信息（预计从手卡·卡组特召1只）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_DECK+LOCATION_HAND)
end
-- 效果处理函数：若怪兽区仍有空位，则从手卡·卡组选择1只4星以下「幻奏」怪兽表侧表示特殊召唤
function c44256816.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查怪兽区是否仍有空位，没有空位则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向控制者发送提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从手卡·卡组选择1只4星以下「幻奏」怪兽
	local g=Duel.SelectMatchingCard(tp,c44256816.filter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
