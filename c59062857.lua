--Angelechy Brilliant Move
local s,id,o=GetID()
-- 初始化卡片效果，注册将魔法与陷阱区域的「具象天使」怪兽卡回额外卡组并特召的①效果与墓地除外并送墓特召额外怪兽的②效果。
function s.initial_effect(c)
	-- ①：这个卡名的①②的效果1回合各能使用1次。选自己的魔法与陷阱区域1张原本持有者是自己的表侧表示「具象天使」怪兽卡回到额外卡组。那之后，可以把那只怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，从手卡以及自己场上的表侧表示卡之中把1张「具象天使」卡送去墓地才能发动。从额外卡组把1只「具象天使」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 过滤条件：原本持有者为自己、表侧表示且可回到额外卡组的「具象天使」怪兽卡。
function s.tefilter(c,tp)
	return c:IsSetCard(0x1e2) and c:IsCardType(TYPE_MONSTER)
		and c:IsAbleToExtra() and c:IsFaceup() and c:GetOwner()==tp
end
-- 定义①效果的目标设定函数，检查魔法与陷阱区域是否存在符合条件的卡并设置操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：检查自己魔法与陷阱区域是否存在可回到额外卡组的「具象天使」怪兽卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tefilter,tp,LOCATION_SZONE,0,1,nil,tp) end
	-- 获取自己魔法与陷阱区域所有满足条件的「具象天使」怪兽卡。
	local g=Duel.GetMatchingGroup(s.tefilter,tp,LOCATION_SZONE,0,nil,tp)
	-- 设置操作信息，声明将把魔法与陷阱区域的1张卡送回额外卡组。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,1,0,0)
end
-- 定义①效果的处理函数：选1张符合条件的卡回额外卡组，并可随后将其从额外卡组特殊召唤。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己魔法与陷阱区域选择1张符合条件的「具象天使」怪兽卡。
	local sg=Duel.SelectMatchingCard(tp,s.tefilter,tp,LOCATION_SZONE,0,1,1,nil,tp)
	if sg:GetCount()>0 then
		-- 向双方玩家显示被选中的卡片动画。
		Duel.HintSelection(sg)
		-- 将选中的卡送回持有者的额外卡组并判断是否成功离开原位置。
		if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
			local tc=sg:GetFirst()
			if tc:IsLocation(LOCATION_EXTRA)
				and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
				-- 检查自己场上是否有足够供该怪兽从额外卡组出场的怪兽区空位。
				and Duel.GetLocationCountFromEx(tp,tp,nil,tc)>0
				-- 询问玩家是否将该怪兽特殊召唤。
				and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				-- 插入效果中断，使之后的特殊召唤视为不同时处理。
				Duel.BreakEffect()
				-- 将回到额外卡组的那只怪兽在自己场上表侧表示特殊召唤。
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
-- 过滤条件：手卡或场上表侧表示且可作为代价送墓的「具象天使」卡，并确保其离场后能从额外卡组特召。
function s.costfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsSetCard(0x1e2) and c:IsAbleToGraveAsCost()
		-- 检查该卡送去墓地后，额外卡组是否存在可特殊召唤的「具象天使」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c)
end
-- 定义②效果的代价函数：将墓地的这张卡除外，并从手卡或场上表侧表示的卡中送1张「具象天使」卡去墓地。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检测：检查墓地的这张卡能否除外，且手卡及场上是否存在满足条件的「具象天使」卡。
	if chk==0 then return aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk) and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,nil,e,tp) end
	-- 将墓地的这张卡作为代价除外。
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 提示玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从手卡或自己场上表侧表示的卡中选择1张满足条件的「具象天使」卡。
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil,e,tp)
	-- 将选择的「具象天使」卡作为代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 过滤条件：额外卡组中可特殊召唤且场上存在对应空位的「具象天使」怪兽。
function s.spfilter(c,e,tp,ec)
	return c:IsSetCard(0x1e2)
		-- 检查该额外怪兽是否可被特殊召唤，且自己场上是否有可使其从额外卡组出场的空位。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,ec,c)>0
end
-- 定义②效果的目标设定函数，声明将从额外卡组特殊召唤怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息，声明将从自己额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 定义②效果的处理函数：从自己额外卡组选择1只「具象天使」怪兽特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组选择1只满足空位条件的「具象天使」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,nil)
	if g:GetCount()>0 then
		-- 将选择的怪兽在自己场上表侧表示特殊召唤。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
