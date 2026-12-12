--バニリン：モカMOD
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：从卡组把1只攻击力2000以下的通常怪兽送去墓地才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡召唤·特殊召唤的场合才能发动。从自己的卡组·墓地把1张「香兰兔」永续魔法·永续陷阱卡在自己场上表侧表示放置。
-- ③：这张卡在怪兽区域存在的状态，对方把效果怪兽特殊召唤的场合，把这张卡解放才能发动。从自己墓地把1只通常怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡牌效果：注册①从手卡特殊召唤、②召唤·特殊召唤时表侧放置「香兰兔」永续魔陷、以及③对方特殊召唤效果怪兽时解放自身从墓地特召通常怪兽的效果。
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：从卡组把1只攻击力2000以下的通常怪兽送去墓地才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost1)
	e1:SetTarget(s.sptg1)
	e1:SetOperation(s.spop1)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡召唤·特殊召唤的场合才能发动。从自己的卡组·墓地把1张「香兰兔」永续魔法·永续陷阱卡在自己场上表侧表示放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"放置"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.mvtg)
	e2:SetOperation(s.mvop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- 这个卡名的③的效果1回合只能使用1次。③：这张卡在怪兽区域存在的状态，对方把效果怪兽特殊召唤的场合，把这张卡解放才能发动。从自己墓地把1只通常怪兽特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"特殊召唤通常怪兽"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id+o*2)
	e4:SetCondition(s.spcon)
	e4:SetCost(s.spcost2)
	e4:SetTarget(s.sptg2)
	e4:SetOperation(s.spop2)
	c:RegisterEffect(e4)
end
-- 过滤可作为①效果代价送去墓地的卡：必须是攻击力2000以下的通常怪兽且可以作为代价送去墓地。
function s.costfilter1(c)
	return c:IsType(TYPE_NORMAL) and c:IsAttackBelow(2000) and c:IsAbleToGraveAsCost()
end
-- ①效果的发动代价函数：检查己方卡组是否存在符合条件的怪兽，并选择其中1只作为代价送去墓地。
function s.spcost1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在确认是否可发动时，检查己方卡组中是否存在至少1只攻击力2000以下且可作为代价送去墓地的通常怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter1,tp,LOCATION_DECK,0,1,nil) end
	-- 向自己发送选择提示，指示玩家选择要从卡组送去墓地的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己在己方卡组中选择1只攻击力2000以下且可作为代价送去墓地的通常怪兽。
	local g=Duel.SelectMatchingCard(tp,s.costfilter1,tp,LOCATION_DECK,0,1,1,nil)
	-- 将选中的通常怪兽作为发动代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①效果的目标检查函数：检查己方怪兽区域有空位且手卡的这张卡可以特殊召唤。
function s.sptg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在确认是否可发动时，检查己方怪兽区域是否至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记①效果的操作信息：将自身1只怪兽特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若自身仍与当前连锁关联，则从手卡将自身以表侧表示特殊召唤。
function s.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将自身以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤可被②效果放置的卡：必须是「香兰兔」永续魔法或永续陷阱卡，未被禁止且满足己方场上唯一性限制。
function s.mvfilter(c,tp)
	return c:IsSetCard(0x1f2) and c:IsType(TYPE_CONTINUOUS) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
-- ②效果的目标检查函数：检查己方魔法与陷阱区域有空位且卡组·墓地中存在可表侧放置的「香兰兔」永续魔法·陷阱卡。
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在确认是否可发动时，检查己方魔法与陷阱区域有空位且己方卡组或墓地存在至少1张符合条件的「香兰兔」永续魔法·永续陷阱卡。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.mvfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp) end
end
-- ②效果的处理函数：确认魔法与陷阱区域有空位后，从己方卡组·墓地选择1张不受王家长眠之谷影响的「香兰兔」永续魔法·陷阱卡表侧放置到自己场上。
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时若己方魔法与陷阱区域没有可用空位，则直接终止后续处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向自己发送选择提示，指示玩家选择要放置到场上的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 从己方卡组或墓地中结合王家长眠之谷过滤选择1张符合条件的「香兰兔」永续魔法·永续陷阱卡。
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.mvfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
	if tc then
		-- 将选中的卡以表侧表示移动到自己场上的魔法与陷阱区域，并立刻适用其效果。
		Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
	end
end
-- 过滤触发③效果的怪兽：必须是由对方玩家特殊召唤的表侧表示效果怪兽。
function s.spfilter1(c,tp)
	return c:IsType(TYPE_EFFECT) and c:IsSummonPlayer(1-tp) and c:IsFaceup()
end
-- ③效果的发动条件函数：确认本次特殊召唤的怪兽中存在对方表侧表示特召的效果怪兽，且触发该事件时不包含这张卡自身（即这张卡已存在于怪兽区）。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spfilter1,1,nil,tp) and not eg:IsContains(e:GetHandler())
end
-- ③效果的发动代价函数：检查这张卡是否可以解放，并将其作为发动代价解放。
function s.spcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将怪兽区域的这张卡作为发动代价解放。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 过滤③效果要特殊召唤的怪兽：必须是墓地中的通常怪兽且可以被自己特殊召唤。
function s.spfilter2(c,e,tp)
	return c:IsType(TYPE_NORMAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标检查函数：检查解放这张卡后己方怪兽区域是否有空位，且己方墓地存在可特殊召唤的通常怪兽。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在确认是否可发动时，计算将这张卡解放离开怪兽区后自己场上可用的怪兽区域空位数是否大于0。
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>0
		-- 同时检查己方墓地中是否存在至少1只可以被自己特殊召唤的通常怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记③效果的操作信息：预计从自己墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ③效果的处理函数：若己方怪兽区域有空位，从自己墓地选择1只不受王家长眠之谷影响的通常怪兽特殊召唤到自己场上。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时检查己方怪兽区域是否至少有1个可用空位。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向自己发送选择提示，指示玩家选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从己方墓地中结合王家长眠之谷过滤选择1只可特殊召唤的通常怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter2),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的通常怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
