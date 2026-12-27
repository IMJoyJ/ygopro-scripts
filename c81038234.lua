--夢魔鏡の夢語らい
-- 效果：
-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「梦魔镜」怪兽为让自身的效果发动而被解放的场合，不去墓地回到持有者卡组。
-- ②：自己·对方的主要阶段，把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。从自己墓地的卡以及除外的自己的卡之中选1张「圣光之梦魔镜」或者「黯黑之梦魔镜」在自己的场地区域表侧表示放置。那之后，可以把有放置的卡的卡名记述的1只怪兽从手卡特殊召唤。
function c81038234.initial_effect(c)
	-- 为本卡登记卡名记述列表（圣光之梦魔镜74665651、黯黑之梦魔镜1050355），用于相关检索与判定。
	aux.AddCodeList(c,74665651,1050355)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「梦魔镜」怪兽为让自身的效果发动而被解放的场合，不去墓地回到持有者卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e2:SetTarget(c81038234.rmtg)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetValue(LOCATION_DECKSHF)
	c:RegisterEffect(e2)
	-- ②：自己·对方的主要阶段，把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。从自己墓地的卡以及除外的自己的卡之中选1张「圣光之梦魔镜」或者「黯黑之梦魔镜」在自己的场地区域表侧表示放置。那之后，可以把有放置的卡的卡名记述的1只怪兽从手卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(81038234,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c81038234.tfcon)
	e3:SetCost(c81038234.tfcost)
	e3:SetTarget(c81038234.tftg)
	e3:SetOperation(c81038234.tfop)
	c:RegisterEffect(e3)
end
-- 永续重定向目标判定：仅当被送去墓地的卡是「梦魔镜」（0x131）怪兽、因自身发动的效果（re:IsActivated()且re:GetHandler()==c）作为代价（REASON_COST）被解放（REASON_RELEASE）时生效。
function c81038234.rmtg(e,c)
	local re=c:GetReasonEffect()
	return c:IsSetCard(0x131) and c:IsReason(REASON_COST) and c:IsReason(REASON_RELEASE) and re and re:IsActivated() and re:GetHandler()==c
end
-- 发动条件：当前阶段必须为自己或对方的主要阶段1或主要阶段2。
function c81038234.tfcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前阶段是否为主要阶段1（PHASE_MAIN1）或主要阶段2（PHASE_MAIN2）。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- 发动代价：检查表侧表示的本卡能否作为代价送去墓地且处于准备就绪状态（STATUS_EFFECT_ENABLED），满足则送去墓地。
function c81038234.tfcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost() and c:IsStatus(STATUS_EFFECT_ENABLED) end
	-- 将本卡作为代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(c,REASON_COST)
end
-- 场地卡筛选：表侧表示（除外区里侧除外不可）或位于墓地，且卡名为「圣光之梦魔镜」或「黯黑之梦魔镜」。
function c81038234.tffilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsCode(74665651,1050355)
end
-- 发动检查：确认自己墓地或除外区至少存在1张满足tffilter条件的「圣光之梦魔镜」或「黯黑之梦魔镜」。
function c81038234.tftg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地和除外区是否存在至少1张满足tffilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c81038234.tffilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
end
-- 特殊召唤怪兽筛选：可以被该效果正常特殊召唤，且卡文记述了所放置场地卡的卡名（aux.IsCodeListed）。
function c81038234.spfilter(c,e,tp,code)
	-- 判断手卡中的怪兽c能否被当前效果特殊召唤，且效果文本上记述了卡号code。
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and aux.IsCodeListed(c,code)
end
-- 效果处理：受王家长眠之谷限制从自己墓地/除外区选1张指定场地卡，若自己已有场地卡则先规则送墓并中断时点，再将其表侧放置于场地区域，随后可选从手卡特殊召唤1只记述了该场地卡卡名的怪兽。
function c81038234.tfop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方玩家发送选择提示信息：“请选择要放置到场上的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 受王家长眠之谷过滤（aux.NecroValleyFilter）影响，从自己墓地和除外区选择1张满足tffilter条件的卡。
	local tg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c81038234.tffilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,tp)
	if #tg==0 then return end
	-- 向双方展示选中的墓地或除外区卡片的提示动画。
	Duel.HintSelection(tg)
	local tc=tg:GetFirst()
	-- 获取自己场地区域（LOCATION_FZONE序号0）当前存在的卡。
	local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
	if fc then
		-- 将自己场地区域原有的场地卡按规则送去墓地（REASON_RULE）。
		Duel.SendtoGrave(fc,REASON_RULE)
		-- 中断当前效果处理（Duel.BreakEffect），使后续放置与送墓视为不同时处理。
		Duel.BreakEffect()
	end
	-- 【脚本缺陷/YGO382】将场外卡tc经Duel.MoveToField表侧放置到自己场地区域；但tffilter及此处均缺少not tc:IsForbidden()（或IsCanBePlacedOnField()）校验。因ocgcore的MoveToField不会自动检查STATUS_FORBIDDEN，若所选场地卡受禁止令等效果宣言禁止，仍会被错误置入场地区域，违背官方裁定（fid=10758）；应在tffilter中补充 and not c:IsForbidden() 并在MoveToField前复检。
	if Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true) then
		-- 获取手卡中所有可以被本效果特殊召唤且记述了刚才放置的场地卡卡名的怪兽。
		local g=Duel.GetMatchingGroup(c81038234.spfilter,tp,LOCATION_HAND,0,nil,e,tp,tc:GetCode())
		-- 若存在可特殊召唤怪兽且自己主要怪兽区有空位，询问己方是否从手卡特殊召唤怪兽。
		if #g>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(81038234,1)) then  --"是否从手卡特殊召唤怪兽？"
			-- 中断当前效果处理，使后续特殊召唤与前面的场地放置视为不同时处理。
			Duel.BreakEffect()
			-- 向己方玩家发送选择提示信息：“请选择要特殊召唤的卡”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选中的怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
