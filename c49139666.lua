--異星戦隊 ビッグ・バン
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：从额外卡组特殊召唤的怪兽在场上存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：自己主要阶段才能发动。这张卡以外的场上的全部怪兽的等级下降1星。这张卡的等级上升所降的怪兽数量的数值。
-- ③：自己战斗阶段以及对方主要阶段，这张卡的等级是8星以上的场合才能发动。场上1张其他卡破坏，这张卡的等级变成5星。
local s,id,o=GetID()
-- 注册卡片效果：定义①（从手卡特召）、②（降低其他怪兽等级并提升自身等级）与③（破坏其他卡并将自身变为5星）三个效果，均为同名卡各1回合1次。
function s.initial_effect(c)
	-- ①：从额外卡组特殊召唤的怪兽在场上存在的场合才能发动。这张卡从手卡特殊召唤。这个卡名的①②③的效果1回合各能使用1次。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"这张卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段才能发动。这张卡以外的场上的全部怪兽的等级下降1星。这张卡的等级上升所降的怪兽数量的数值。这个卡名的①②③的效果1回合各能使用1次。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"等级上升"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.lvtg)
	e2:SetOperation(s.lvop)
	c:RegisterEffect(e2)
	-- ③：自己战斗阶段以及对方主要阶段，这张卡的等级是8星以上的场合才能发动。场上1张其他卡破坏，这张卡的等级变成5星。这个卡名的①②③的效果1回合各能使用1次。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"卡片破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(TIMING_SPSUMMON,TIMING_BATTLE_START)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- ①效果的条件筛选函数：判断怪兽是否是从额外卡组特殊召唤出场的。
function s.cfilter(c)
	return c:IsSummonLocation(LOCATION_EXTRA)
end
-- ①效果的发动条件函数：检查双方场上是否存在从额外卡组特殊召唤的怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查双方怪兽区是否存在至少1只从额外卡组特殊召唤的怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- ①效果的目标函数：检查己方怪兽区是否有空位且这张卡可以从手卡特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认己方怪兽区有至少1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的操作信息为将这张卡特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：若这张卡仍与效果关联，则将其以表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡从手卡以表侧表示特殊召唤到己方场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的筛选函数：筛选场上表侧表示且等级为1星以上的怪兽。
function s.filter(c)
	return c:IsFaceup() and c:IsLevelAbove(1)
end
-- ②效果的目标函数：检查场上是否存在除自身外等级1星以上的表侧表示怪兽，且自身等级为1星以上。
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认存在其他可降星的表侧表示怪兽，且自身也是等级1星以上的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) and e:GetHandler():IsLevelAbove(1) end
end
-- ②效果处理函数：降低场上这张卡以外的表侧表示怪兽等级各1星，统计实际下降的怪兽数量并让自身等级上升该数值。【真实脚本缺陷 YGO345】第65行直接把 c 传给 Duel.GetMatchingGroup 排除，未用 aux.ExceptThisCard(e)；若连锁中这张卡曾离场再回场，OCG 规则下回场的卡视为别的卡，不应被排除。此外第89行给 c 提升等级前未校验 c:IsRelateToEffect(e) and c:IsFaceup()。
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取双方怪兽区除这张卡外所有表侧表示且等级1星以上的怪兽组。【真实脚本缺陷 YGO345】此处直接传入排除参数 c 且未校验 IsRelateToEffect(e)；若连锁处理期间这张卡离场又回到场上（如暂时除外后回场或苏生），它已视为不同的卡，仍会被错误排除在降星范围外，正确写法应改用 aux.ExceptThisCard(e)。
	local g=Duel.GetMatchingGroup(s.filter,tp,LOCATION_MZONE,LOCATION_MZONE,c)
	local tc=g:GetFirst()
	local count=0
	while tc do
		local lvbf=tc:GetLevel()
		-- 为当前遍历到的怪兽注册单卡效果（不会被无效）：等级下降1星，离场或变为里侧时重置。
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(-1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local lvaf=tc:GetLevel()
		if lvbf>lvaf then
			count=count+1
		end
		tc=g:GetNext()
	end
	if count>0 then
		-- 当实际降星的怪兽数量大于0时，为自身注册单卡效果（不会被无效）：等级上升所降的怪兽数量，离场或变为里侧时重置（建议同时校验 c:IsRelateToEffect(e) and c:IsFaceup()）。
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(count)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- ③效果的发动条件函数：检查这张卡等级是否为8星以上，且当前处于对方主要阶段或己方战斗阶段。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	if not e:GetHandler():IsLevelAbove(8) then return false end
	-- 获取当前所处的决斗阶段。
	local ph=Duel.GetCurrentPhase()
	-- 判断当前是否为对方回合：对方回合仅限主要阶段1/2，己方回合仅限战斗阶段。
	if Duel.GetTurnPlayer()==1-tp then
		return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
	else
		return (ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE)
	end
end
-- ③效果的目标函数：检查场上是否存在除这张卡外的卡，提示对方并登记破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认双方场上存在至少1张除这张卡外的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向对方提示发动了③效果的描述信息。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 获取双方场上除这张卡外的所有卡组，用于登记操作信息。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
	-- 登记当前连锁的操作信息为破坏场上1张其他卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ③效果处理函数：选择场上1张其他卡破坏，若成功破坏且自身表侧表示且等级不是5星，则将自身等级变为5星。（同类注意点：第111行排除参数直接传 e:GetHandler() 而非 aux.ExceptThisCard(e)，第114行也未校验 c:IsRelateToEffect(e)。）
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场上选择1张除这张卡外的卡（建议用 aux.ExceptThisCard(e) 以正确处理连锁中离场再回场的情况）。
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	if g:GetCount()>0 then
		-- 为所选中的卡显示对象选择动画提示。
		Duel.HintSelection(g)
		-- 若成功破坏了选中的卡，且自身等级不是5星并处于表侧表示，则进入等级变更处理（未校验 c:IsRelateToEffect(e)）。
		if Duel.Destroy(g,REASON_EFFECT)>0 and not c:IsLevel(5) and c:IsFaceup() then
			-- 为自身注册单卡效果：等级变成5星，离场或变为里侧时重置。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CHANGE_LEVEL)
			e1:SetValue(5)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			c:RegisterEffect(e1)
		end
	end
end
