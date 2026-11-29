--無垢なる協奏 エルフェンノーツ
local s,id,o=GetID()
-- 初始化卡片效果：设置连接召唤手续与苏生限制，并注册①攻击力增益、②一速或二速送墓除外并弹卡、③墓地特召三个效果。
function s.initial_effect(c)
	-- 设置连接召唤条件：需要包含「エルフェンノーツ」或「耀圣」怪兽在内的怪兽2只作为连接素材。
	aux.AddLinkProcedure(c,nil,2,2,s.lcheck)
	c:EnableReviveLimit()
	-- ①：自己场上的连接状态的怪兽的攻击力上升双方场上的怪兽的种族种类×300。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- ②：从自己场上选1张卡送去墓地或除外（特定效果适用中在对方回合也能发动）。那之后，可以选场上1只怪兽回到手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_TOGRAVE+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.thcon1)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCondition(s.thcon2)
	c:RegisterEffect(e3)
	-- ③：把墓地的这张卡除外才能发动。从手卡把1只「耀圣」怪兽特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCountLimit(1,id+o)
	-- 设置③效果的发动代价：把墓地的这张卡作为代价除外。
	e4:SetCost(aux.bfgcost)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
-- 连接素材过滤条件：筛选属于「エルフェンノーツ」（0x1e6）或「耀圣」（0x1d8）字段的卡。
function s.lfilter(c)
	return c:IsLinkSetCard(0x1e6,0x1d8)
end
-- 连接素材组检查：确认所选连接素材中至少包含1只「エルフェンノーツ」或「耀圣」怪兽。
function s.lcheck(g)
	return g:IsExists(s.lfilter,1,nil)
end
-- ①效果的对象过滤：判定自己场上的怪兽是否处于连接状态。
function s.atktg(e,c)
	return c:IsLinkState()
end
-- 过滤条件：筛选场上表侧表示且拥有种族的怪兽。
function s.atkfilter(c)
	return c:IsFaceup() and c:GetRace()~=0
end
-- ①效果的攻击力增益计算：统计双方场上表侧表示怪兽的种族种类数并乘以300。
function s.atkval(e,c)
	-- 获取双方怪兽区域所有表侧表示且具有种族的怪兽组。
	local g=Duel.GetMatchingGroup(s.atkfilter,e:GetHandlerPlayer(),LOCATION_MZONE,LOCATION_MZONE,nil)
	return g:GetClassCount(Card.GetRace)*300
end
-- ②效果（一速起动版本）的发动条件：判定当前不具备卡号37279096赋予的二速化能力。
function s.thcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 检查此卡当前是否未获得由卡号37279096赋予的诱发即时效果化能力。
	return not aux.IsCanBeQuickEffect(e:GetHandler(),tp,37279096)
end
-- ②效果（二速诱发即时版本）的发动条件：判定当前具备卡号37279096赋予的二速化能力。
function s.thcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查此卡当前是否已获得由卡号37279096赋予的诱发即时效果化能力。
	return aux.IsCanBeQuickEffect(e:GetHandler(),tp,37279096)
end
-- ②效果的目标检查：确认自己场上是否存在至少1张卡。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断自己场上是否存在至少1张卡。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,0,1,nil) end
end
-- ②效果的处理过程：从自己场上选1张卡送去墓地或表侧除外，若成功，可再选双方场上1只怪兽回到手卡。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要操作的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 让玩家从自己场上选择1张卡。
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,0,1,1,nil)
	if g:GetCount()>0 then
		local tc=g:GetFirst()
		local res=false
		-- 对选中的卡显示被选择的动画提示。
		Duel.HintSelection(g)
		-- 判断该卡是否能送去墓地，且无法除外或玩家选择不除外（即执行送去墓地分支）。
		if tc and tc:IsAbleToGrave() and (not tc:IsAbleToRemove() or not Duel.SelectYesNo(tp,aux.Stringid(id,3))) then
			-- 将选中的卡因效果送去墓地，并确认其成功进入墓地。
			res=Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE)
		elseif tc:IsAbleToRemove() then
			-- 将选中的卡因效果表侧除外，并确认其成功进入除外区（或为衍生物离场）。
			res=Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 and (tc:IsLocation(LOCATION_REMOVED) or tc:IsType(TYPE_TOKEN))
		end
		-- 获取双方怪兽区域所有能够回到手卡的怪兽组。
		local hg=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		-- 若前面送墓或除外成功，且场上有可回手怪兽，询问玩家是否追加执行把1只怪兽返回手卡的可选效果。
		if res and #hg>0 and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then
			-- 向自己发送选择提示：请选择要返回手牌的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
			local sg=hg:Select(tp,1,1,nil)
			-- 对选中的要返回手卡的怪兽显示被选择的动画提示。
			Duel.HintSelection(sg)
			-- 插入效果处理分隔，使返回手卡与前面的送墓或除外视为不同时处理。
			Duel.BreakEffect()
			-- 将选中的怪兽因效果返回手卡。
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
		end
	end
end
-- 过滤条件：筛选手卡中可特殊召唤的「耀圣」怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1d8) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标检查：确认自己怪兽区有空位，且手卡存在可特殊召唤的「耀圣」怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断自己怪兽区域是否有可用的空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡是否存在至少1只满足条件的「耀圣」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 声明本次效果将从手卡特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ③效果的处理过程：若自己怪兽区有空位，从手卡选择1只「耀圣」怪兽特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次检查自己怪兽区是否有空位，若无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从手卡选择1只满足条件的「耀圣」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
