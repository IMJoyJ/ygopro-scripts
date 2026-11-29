--六花深聖ストレナエ
local s,id,o=GetID()
-- 初始化卡片效果：设置超量召唤手续与苏生限制，并注册①②效果。
function s.initial_effect(c)
	-- 设置超量召唤条件：需要2只6星植物族怪兽作为超量素材。
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_PLANT),6,2)
	c:EnableReviveLimit()
	-- ①：把这张卡2个超量素材取除才能发动。从额外卡组把「六花深聖ストレナエ」以外的1只植物族超量怪兽守备表示特殊召唤。这个效果把「六花」怪兽特殊召唤的场合，可以再从卡组选1只「六花」怪兽作为那只怪兽的超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡在怪兽区域存在的状态，这张卡以外的怪兽被解放的场合才能发动。从自己的卡组·墓地选1张「六花」陷阱卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_RELEASE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价检查与支付：确认并从这张卡取除2个超量素材。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end
-- 过滤条件：筛选卡名不为自身、可守备表示特殊召唤且额外怪兽区或主要怪兽区有空位的植物族超量怪兽。
function s.spfilter(c,e,tp)
	return not c:IsCode(id) and c:IsRace(RACE_PLANT) and c:IsType(TYPE_XYZ)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 检查自己场上是否有可供该额外卡组怪兽特殊召唤的空位。
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ①效果的目标检查与信息设置：确认额外卡组是否存在满足条件的怪兽，并设置特殊召唤的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断额外卡组是否存在至少1只符合条件的植物族超量怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 声明本次效果将从自己额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 过滤条件：筛选卡组中「六花」字段、可作为超量素材且不受此效果影响的怪兽。
function s.mtfilter(c,e)
	return c:IsSetCard(0x141) and c:IsType(TYPE_MONSTER) and c:IsCanOverlay() and not (e and c:IsImmuneToEffect(e))
end
-- ①效果的处理过程：从额外卡组守备表示特召1只植物族超量怪兽，若为「六花」怪兽则可追加从卡组把1只「六花」怪兽叠放为其超量素材。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从额外卡组选择1只满足条件的植物族超量怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	-- 若成功选中并把该怪兽表侧守备表示特殊召唤到自己场上。
	if tc and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)~=0
		and tc:IsSetCard(0x141) and not tc:IsImmuneToEffect(e)
		-- 检查自己卡组是否存在可作为超量素材且不受此效果影响的「六花」怪兽。
		and Duel.IsExistingMatchingCard(s.mtfilter,tp,LOCATION_DECK,0,1,nil,e)
		-- 询问玩家是否追加执行把「六花」怪兽叠放为超量素材的可选效果。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 插入效果处理分隔，使后续叠放素材与前面的特殊召唤视为不同时处理。
		Duel.BreakEffect()
		-- 向自己发送选择提示：请选择要作为超量素材的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
		-- 让玩家从卡组选择1只满足条件的「六花」怪兽作为超量素材。
		local mg=Duel.SelectMatchingCard(tp,s.mtfilter,tp,LOCATION_DECK,0,1,1,nil,e)
		if mg:GetCount()>0 then
			-- 把选中的卡叠放到特殊召唤出的「六花」超量怪兽下面作为超量素材。
			Duel.Overlay(tc,mg)
		end
	end
end
-- 过滤条件：判定被解放的卡是否为怪兽（非魔陷区解放）或原本位于怪兽区的卡。
function s.cfilter(c)
	return (c:IsType(TYPE_MONSTER) and not c:IsPreviousLocation(LOCATION_SZONE)) or c:IsPreviousLocation(LOCATION_MZONE)
end
-- ②效果的发动条件：被解放的卡组中存在符合条件的怪兽，且不包含这张卡自身。
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil) and not eg:IsContains(e:GetHandler())
end
-- 过滤条件：筛选可盖放的「六花」陷阱卡。
function s.setfilter(c)
	return c:IsSetCard(0x141) and c:IsType(TYPE_TRAP) and c:IsSSetable()
end
-- ②效果的目标检查：确认自己卡组或墓地是否存在可盖放的「六花」陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断卡组·墓地是否有至少1张满足条件的「六花」陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
end
-- ②效果的处理过程：从自己卡组或墓地选择1张「六花」陷阱卡并盖放到自己场上。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要盖放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从卡组·墓地选择1张不受「王家长眠之谷」影响的「六花」陷阱卡。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.setfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 把选中的陷阱卡盖放到自己的魔法与陷阱区域。
		Duel.SSet(tp,g:GetFirst())
	end
end
