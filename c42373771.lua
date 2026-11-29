--白鴉の森の罪宝
local s,id,o=GetID()
-- 注册这张卡的①（从手卡特殊召唤的规则效果）和②（对方发动效果时把怪兽当作永续魔法放置的诱发即时效果）两个效果。
function s.initial_effect(c)
	-- 这张卡可以把自己的场上（表侧表示）·墓地1张1星·炎属性怪兽卡回到卡组最下面，从手卡特殊召唤。这个卡名的作为这个方法的特殊召唤1回合只能有1次。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：对方把效果发动时，把场上的这张卡回到手卡，以自己或对方的场上（表侧表示）·墓地1只怪兽为对象才能发动。那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.mvcon)
	e2:SetCost(s.mvcost)
	e2:SetTarget(s.mvtg)
	e2:SetOperation(s.mvop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选自己场上（表侧表示）或墓地中原本为1星·炎属性的怪兽卡（含在魔法与陷阱区域当作永续魔法等使用的怪兽卡），且可作为代价回到卡组并能腾出怪兽区空位。
function s.spfilter(c,tp)
	return c:IsFaceup()
		and c:IsCardType(TYPE_MONSTER)
		-- 检查该卡能否作为代价回到卡组，且其离开后自己场上至少有1个可用的怪兽区空位。
		and c:IsAbleToDeckAsCost() and Duel.GetMZoneCount(tp,c)>0
		and (c:IsType(TYPE_MONSTER) and c:IsLevel(1) and c:IsAttribute(ATTRIBUTE_FIRE)
			or not c:IsType(TYPE_MONSTER) and c:GetOriginalLevel()==1 and c:GetOriginalAttribute()&ATTRIBUTE_FIRE==ATTRIBUTE_FIRE)
end
-- 特殊召唤手续的条件检查函数，确认自己场上（表侧表示）或墓地存在满足条件的1星·炎属性怪兽卡。
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上或墓地是否存在满足s.spfilter条件的怪兽卡。
	return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil,tp)
end
-- 特殊召唤手续的处理函数：选择1张满足条件的怪兽卡展示并回到持有者卡组最下面。
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 向自己玩家发送「请选择要返回卡组的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己场上或墓地选择1张满足s.spfilter条件的卡。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,nil,tp)
	-- 为选中的卡显示被选择的提示动画。
	Duel.HintSelection(g)
	-- 将选中的卡以特殊召唤手续的理由放回原本持有者卡组最下面。
	Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_SPSUMMON)
end
-- ②效果的发动条件函数：判断当前连锁发动的效果是否由对方发动。
function s.mvcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- ②效果的发动代价函数：检查并把场上的这张卡回到手卡作为发动代价。
function s.mvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHandAsCost() end
	-- 将这张卡作为发动代价回到持有者手卡。
	Duel.SendtoHand(e:GetHandler(),nil,REASON_COST)
end
-- ②效果的取对象过滤函数：筛选双方怪兽区表侧表示的怪兽或墓地中的怪兽，且原本持有者的魔法与陷阱区域有空位且不违反唯一性等放置限制。
function s.filter(c,tp)
	local r=LOCATION_REASON_TOFIELD
	if not c:IsControler(c:GetOwner()) then r=LOCATION_REASON_CONTROL end
	return (c:IsLocation(LOCATION_MZONE) or c:IsType(TYPE_MONSTER) and not c:IsForbidden() and c:CheckUniqueOnField(c:GetOwner()))
		-- 检查卡片是否为公开状态（场上表侧表示或墓地），且其原本持有者的魔法与陷阱区域存在可用空位。
		and c:IsFaceupEx() and Duel.GetLocationCount(c:GetOwner(),LOCATION_SZONE,tp,r)>0
end
-- ②效果的目标设定函数：检查并选择场上（优先）或墓地1只符合条件的怪兽作为对象，若选了墓地怪兽则登记涉及墓地离开的操作信息。
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_MZONE) and s.filter(chkc,tp) end
	-- 发动可行性检查：确认双方怪兽区或墓地是否存在至少1只除自身外满足s.filter条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE+LOCATION_MZONE,LOCATION_GRAVE+LOCATION_MZONE,1,e:GetHandler(),tp) end
	-- 向自己玩家发送「请选择效果的对象」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 优先从双方场上、其次从双方墓地选择1只除自身外满足s.filter条件的怪兽作为取对象目标。
	local g=aux.SelectTargetFromFieldFirst(tp,s.filter,tp,LOCATION_GRAVE+LOCATION_MZONE,LOCATION_GRAVE+LOCATION_MZONE,1,1,e:GetHandler(),tp)
	if g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 若对象卡位于墓地，设置涉及离开墓地的操作信息（用于王家长眠之谷等判定）。
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
	end
end
-- ②效果的处理函数：若对象怪兽仍与连锁相关且不受王家长眠之谷及本效果影响，将其表侧表示放置到原本持有者的魔法与陷阱区域并视为永续魔法卡。
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果选取的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 检查对象卡是否仍与当前连锁相关，并且不受王家长眠之谷效果的限制。
	if tc:IsRelateToChain() and aux.NecroValleyFilter()(tc)
		and tc:IsType(TYPE_MONSTER) and not tc:IsImmuneToEffect(e)
		-- 将对象怪兽表侧表示移动到原本持有者的魔法与陷阱区域，并立刻适用其后续状态变更。
		and Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 放置在魔法与陷阱区域的怪兽当作永续魔法卡使用。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
	end
end
