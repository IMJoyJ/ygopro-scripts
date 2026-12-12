--白鴉の騎士アン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡给对方观看才能发动。从手卡把「白鸦骑士 阿努」以外的1只「白鸦」怪兽特殊召唤。
-- ②：自己·对方的主要阶段，以自己场上1只「白鸦」怪兽为对象才能发动。那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置，从自己的手卡·墓地把「白鸦骑士 阿努」以外的1只「白鸦」怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：分别注册带卡名1回合各1次限制的①效果（展示手卡自身并从手卡特召其他「白鸦」怪兽）和②效果（主要阶段将场上「白鸦」怪兽置入魔陷区当作永续魔法并从手卡·墓地特召其他「白鸦」怪兽）。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。 ①：把手卡的这张卡给对方观看才能发动。从手卡把「白鸦骑士 阿努」以外的1只「白鸦」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。 ②：自己·对方的主要阶段，以自己场上1只「白鸦」怪兽为对象才能发动。那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置，从自己的手卡·墓地把「白鸦骑士 阿努」以外的1只「白鸦」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价函数：检查手卡的这张卡是否处于非公开状态（以作为发动代价给对方观看）。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- ①效果的特召过滤函数：筛选卡名不为「白鸦骑士 阿努」（id）、属于「白鸦」字段且能被特殊召唤的怪兽。
function s.hspfilter(c,e,tp)
	return not c:IsCode(id) and c:IsSetCard(0x1f1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标检查入口：在检查阶段确认自己怪兽区有空位且手卡中存在可特殊召唤的其他「白鸦」怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在检查阶段（chk==0），确认自己场上至少有1个可用的怪兽区空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并确认自己手卡存在至少1只可特殊召唤的「白鸦骑士 阿努」以外的「白鸦」怪兽。
		and Duel.IsExistingMatchingCard(s.hspfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记从自己手卡特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ①效果的处理函数：确认自己怪兽区仍有空位后，从手卡选择1只「白鸦骑士 阿努」以外的「白鸦」怪兽以表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上主要怪兽区是否仍有至少1个空位。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 向发动玩家发送选择要特殊召唤的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动玩家从手卡选择1只「白鸦骑士 阿努」以外的「白鸦」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.hspfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将所选怪兽以表侧表示（POS_FACEUP）特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ②效果的发动条件判断函数：检查当前是否处于自己或对方的主要阶段。
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于主要阶段。
	return Duel.IsMainPhase()
end
-- ②效果的对象过滤函数：筛选自己场上表侧表示的「白鸦」怪兽，同时确认其原本持有者的魔法与陷阱区域有空位，且该怪兽离开后自己怪兽区有空位可用于特殊召唤。
function s.filter(c,tp)
	local r=LOCATION_REASON_TOFIELD
	if not c:IsControler(c:GetOwner()) then r=LOCATION_REASON_CONTROL end
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x1f1)
		-- 检查该怪兽是否表侧表示（或非里侧）且其原本持有者的魔法与陷阱区域仍有至少1个空位。
		and c:IsFaceupEx() and Duel.GetLocationCount(c:GetOwner(),LOCATION_SZONE,tp,r)>0
		-- 检查该怪兽从怪兽区离开后，自己场上可用的怪兽区空位是否大于0。
		and Duel.GetMZoneCount(tp,c)>0
end
-- ②效果的特召过滤函数：筛选卡名不为「白鸦骑士 阿努」（id）、属于「白鸦」字段且能被特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	return not c:IsCode(id) and c:IsSetCard(0x1f1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标检查入口：处理取对象检查，确认自己场上存在可成为对象的「白鸦」怪兽且手卡或墓地存在可特殊召唤的其他「白鸦」怪兽。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc,tp) and chkc:IsControler(tp) end
	-- 在检查阶段（chk==0），确认自己怪兽区存在至少1只符合放置条件的「白鸦」怪兽对象。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil,tp)
		-- 并确认自己手卡或墓地存在至少1只可特殊召唤的「白鸦骑士 阿努」以外的「白鸦」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家发送选择效果对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动玩家选择自己场上1只符合条件的「白鸦」怪兽作为效果对象。
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 登记从自己手卡·墓地特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- ②效果的处理函数：将对象怪兽当作永续魔法卡表侧表示放置到其原本持有者的魔陷区，随后从手卡·墓地选择1只「白鸦骑士 阿努」以外的「白鸦」怪兽特殊召唤。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果在发动时所指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and not tc:IsImmuneToEffect(e) and tc:IsType(TYPE_MONSTER)
		-- 将对象怪兽表侧表示移动到其原本持有者的魔法与陷阱区域（LOCATION_SZONE）并使其生效。
		and Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置，
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
		-- 若自己场上可用的怪兽区空位不足，则中断后续的特殊召唤处理。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向发动玩家发送选择要特殊召唤的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动玩家从手卡或墓地（同时检查是否受王家长眠之谷影响）选择1只「白鸦骑士 阿努」以外的「白鸦」怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
