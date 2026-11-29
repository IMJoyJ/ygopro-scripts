--Sin パラダイム・ドラゴン
-- 效果：
-- 这张卡不能通常召唤。场上没有「罪 范式龙」存在的场合，从额外卡组把1只「罪」怪兽除外的场合才能特殊召唤。
-- ①：场上没有「罪 世界」存在的场合这张卡破坏。
-- ②：1回合1次，从卡组把1张「罪」卡送去墓地才能发动。除外的1只自己的8星同调怪兽回到额外卡组。那之后，可以把那只怪兽从额外卡组特殊召唤。这个回合，自己不用「罪」怪兽不能攻击。
function c16958382.initial_effect(c)
	-- 在卡片上登记「罪 世界」（27564031）的卡名记述列表。
	aux.AddCodeList(c,27564031)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e0)
	-- 场上没有「罪 范式龙」存在的场合，从额外卡组把1只「罪」怪兽除外的场合才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c16958382.spcon)
	e1:SetTarget(c16958382.sptg)
	e1:SetOperation(c16958382.spop)
	c:RegisterEffect(e1)
	-- ①：场上没有「罪 世界」存在的场合这张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_SELF_DESTROY)
	e2:SetCondition(c16958382.descon)
	c:RegisterEffect(e2)
	-- ②：1回合1次，从卡组把1张「罪」卡送去墓地才能发动。除外的1只自己的8星同调怪兽回到额外卡组。那之后，可以把那只怪兽从额外卡组特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(16958382,0))
	e3:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(c16958382.cost)
	e3:SetTarget(c16958382.target)
	e3:SetOperation(c16958382.operation)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选可作为代价除外的「罪」（0x23）怪兽。
function c16958382.spfilter(c)
	return c:IsSetCard(0x23) and c:IsAbleToRemoveAsCost()
end
-- 过滤函数：筛选场上或墓地中带有「罪 矛盾域」（48829461）替代除外效果、可作为代价除外且离开后能腾出自己怪兽区格子的卡。
function c16958382.spfilter2(c,tp)
	-- 判断卡是否带有48829461替代效果、可作为代价除外且除外后tp怪兽区仍有可用空位。
	return c:IsHasEffect(48829461,tp) and c:IsAbleToRemoveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
-- 过滤函数：判断卡是否为场上表侧表示的「罪 范式龙」（16958382）。
function c16958382.codefilter(c)
	return c:IsCode(16958382) and c:IsFaceup()
end
-- 特殊召唤条件判定：检查双方场上均不存在表侧「罪 范式龙」，且能从额外卡组或通过替代效果从自己场上/墓地除外1只怪兽来腾出格子。
function c16958382.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己主要怪兽区是否至少有1个空位（用于直接从额外卡组除外时的特召条件b1）。
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且检查自己额外卡组存在可作为代价除外的「罪」怪兽。
		and Duel.IsExistingMatchingCard(c16958382.spfilter,tp,LOCATION_EXTRA,0,1,nil)
	-- 检查自己场上或墓地是否存在可用于替代除外的怪兽（条件b2）。
	local b2=Duel.IsExistingMatchingCard(c16958382.spfilter2,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil,tp)
	-- 返回最终特召条件结果：满足b1或b2之一，且双方场上均不存在表侧表示的「罪 范式龙」。
	return (b1 or b2) and not Duel.IsExistingMatchingCard(c16958382.codefilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
end
-- 特殊召唤手续目标选择：收集所有可作为特召代价除外的卡，让玩家从中选择1张并记录，若使用了替代效果则消耗其次数。
function c16958382.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	local g=Group.CreateGroup()
	-- 若自己主要怪兽区有空位，则允许从额外卡组选择待除外的「罪」怪兽。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 获取自己额外卡组中符合s.spfilter条件的「罪」怪兽卡片组。
		local g1=Duel.GetMatchingGroup(c16958382.spfilter,tp,LOCATION_EXTRA,0,nil)
		g:Merge(g1)
	end
	-- 获取自己怪兽区与墓地中带有替代效果48829461且可除外的卡片组。
	local g2=Duel.GetMatchingGroup(c16958382.spfilter2,tp,LOCATION_MZONE+LOCATION_GRAVE,0,nil,tp)
	g:Merge(g2)
	-- 向玩家发送选择要除外的卡的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		if g2:IsContains(tc) then
			local te=tc:IsHasEffect(48829461,tp)
			te:UseCountLimit(tp)
		end
		return true
	else return false end
end
-- 特殊召唤手续处理：将之前选定并记录的怪兽作为特召代价表侧除外。
function c16958382.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local tc=e:GetLabelObject()
	-- 将记录的卡tc因特殊召唤原因表侧表示除外。
	Duel.Remove(tc,POS_FACEUP,REASON_SPSUMMON)
end
-- 自我破坏条件：检查场上当前是否不存在生效中的「罪 世界」（27564031）。
function c16958382.descon(e)
	-- 判断当前Duel环境中是否不存在卡号为27564031（「罪 世界」）的场地卡。
	return not Duel.IsEnvironment(27564031)
end
-- 过滤函数：筛选卡组中可作为代价送去墓地的「罪」（0x23）卡。
function c16958382.cfilter(c)
	return c:IsSetCard(0x23) and c:IsAbleToGraveAsCost()
end
-- ②效果代价处理：从卡组选择1张「罪」卡送去墓地。
function c16958382.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在可作为代价送去墓地的「罪」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c16958382.cfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向玩家发送选择要送去墓地的卡的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组选择1张满足c16958382.cfilter条件的「罪」卡。
	local g=Duel.SelectMatchingCard(tp,c16958382.cfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选中的卡作为代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 过滤函数：筛选自己除外区表侧表示、可回到额外卡组的8星同调怪兽。
function c16958382.filter(c)
	return c:IsType(TYPE_SYNCHRO) and c:IsLevel(8) and c:IsFaceup() and c:IsAbleToExtra()
end
-- ②效果目标设定：检查自己除外区是否存在符合条件的8星同调怪兽，并设置返回额外卡组的操作信息。
function c16958382.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己除外区是否存在满足c16958382.filter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c16958382.filter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 设置本次连锁的返回额外卡组操作信息（从自己除外区选1张卡）。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,nil,1,tp,LOCATION_REMOVED)
end
-- ②效果处理函数：选自己除外区1只8星同调怪兽回到额外卡组，若满足条件可将其从额外卡组特召，之后施加攻击限制。
function c16958382.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送选择要返回卡组的卡的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己除外区选择1只满足条件的8星同调怪兽。
	local g=Duel.SelectMatchingCard(tp,c16958382.filter,tp,LOCATION_REMOVED,0,1,1,nil)
	local tc=g:GetFirst()
	-- 将选中的怪兽洗回额外卡组，并确认其成功回到额外卡组。
	if tc and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_EXTRA)
		-- 检查自己场上是否有足够空位从额外卡组特召该怪兽，且该怪兽满足特殊召唤条件。
		and Duel.GetLocationCountFromEx(tp,tp,nil,tc)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 询问玩家是否将该回到额外卡组的怪兽特殊召唤。
		and Duel.SelectYesNo(tp,aux.Stringid(16958382,1)) then  --"是否特殊召唤？"
		-- 插入效果中断，使后续特殊召唤视为与返回额外卡组不同时处理。
		Duel.BreakEffect()
		-- 将该怪兽在自己场上表侧表示特殊召唤。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个回合，自己不用「罪」怪兽不能攻击。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c16958382.atktg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册持续到回合结束的攻击限制效果e1。
	Duel.RegisterEffect(e1,tp)
end
-- 攻击限制过滤函数：禁止所有非「罪」（0x23）字段的怪兽进行攻击宣言。
function c16958382.atktg(e,c)
	return not c:IsSetCard(0x23)
end
