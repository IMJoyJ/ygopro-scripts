--六花双精プリムローズ
local s,id,o=GetID()
-- 注册这张卡的①（解放怪兽时手卡与卡组特召两只）、②（调整自己场上植物族怪兽等级）、③（对方主要阶段进行植物族XYZ召唤）三个效果。
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：怪兽被解放的场合才能发动。从手卡把这张卡、从卡组把「六花双精 报春花」以外的1只「六花」怪兽守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_RELEASE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：以自己场上1只植物族怪兽为对象才能发动。那只怪兽的等级上升或下降2星。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.lvtg)
	e2:SetOperation(s.lvop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：对方的主要阶段才能发动。用自己场上的怪兽为素材进行1只植物族XYZ怪兽的XYZ召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.xyzcon)
	e3:SetTarget(s.xyztg)
	e3:SetOperation(s.xyzop)
	c:RegisterEffect(e3)
end
-- 过滤函数：判断被解放的卡原本是否为怪兽（或从怪兽区域被解放）。
function s.cfilter(c)
	return (c:IsType(TYPE_MONSTER) and not c:IsPreviousLocation(LOCATION_SZONE)) or c:IsPreviousLocation(LOCATION_MZONE)
end
-- ①效果的发动条件函数：检查本次被解放的卡片组中是否存在怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil)
end
-- 过滤函数：筛选卡组中除自身卡名外可表侧守备表示特殊召唤的「六花」怪兽。
function s.spfilter(c,e,tp)
	return not c:IsCode(id) and c:IsSetCard(0x141) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的目标设定函数（可行性检查部分）：确认未受「青眼精灵龙」限制、自己怪兽区有至少2个空位、自身及卡组中1只其他「六花」怪兽均可守备表示特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区域是否有至少2个可用空位（需同时特殊召唤2只怪兽）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 检查卡组中是否存在满足s.spfilter条件的可特殊召唤「六花」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置本次效果从手卡和卡组特殊召唤共2只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_DECK+LOCATION_HAND)
end
-- ①效果的处理函数（特殊召唤部分）：再次确认满足召唤条件后，从卡组选1只其他「六花」怪兽与手卡的这张卡一起守备表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if c:IsRelateToChain() and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 处理时再次检查自己怪兽区是否有至少2个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1 then
		-- 向自己玩家发送「请选择要特殊召唤的卡」的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从卡组选择1只满足s.spfilter条件的「六花」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			g:AddCard(c)
			-- 将卡组选出的怪兽与手卡的这张卡同时表侧守备表示特殊召唤。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		end
	end
	-- 那之后，直到回合结束时自己不是植物族怪兽不能特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetTargetRange(1,0)
	e2:SetTarget(s.splimit)
	-- 将植物族特殊召唤限制效果e2注册到自己玩家身上。
	Duel.RegisterEffect(e2,tp)
end
-- 特殊召唤限制的过滤函数：限制所有非植物族怪兽均不能特殊召唤。
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_PLANT)
end
-- 过滤函数：筛选场上表侧表示、持有1星以上等级的植物族怪兽。
function s.filter(c)
	return c:IsFaceup() and c:IsLevelAbove(1) and c:IsRace(RACE_PLANT)
end
-- ②效果的目标设定函数：检查并选择自己怪兽区1只表侧表示的植物族怪兽作为对象。
function s.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc) end
	-- 发动可行性检查：确认自己怪兽区是否存在至少1只满足s.filter条件的植物族怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送「请选择表侧表示的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择自己怪兽区1只满足s.filter条件的怪兽作为取对象目标。
	Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果的处理函数：若对象植物族怪兽仍在场上且表侧表示，根据其当前等级选择上升或下降2星（2星以下时只能上升2星）。
function s.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次效果选取的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsType(TYPE_MONSTER) and tc:IsRelateToChain() then
		local op=0
		if tc:IsLevelBelow(2) then op=2
		-- 当对象怪兽等级高于2星时，让玩家在「等级上升2星」和「等级下降2星」两个选项中选择其一。
		else op=aux.SelectFromOptions(tp,
			{true,aux.Stringid(id,3),2},
			{true,aux.Stringid(id,4),-2})
		end
		-- 那只怪兽的等级上升或下降2星。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(op)
		tc:RegisterEffect(e1)
	end
end
-- ③效果的发动条件函数：检查当前是否为对方的主要阶段。
function s.xyzcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家不是自己且处于主要阶段。
	return Duel.GetTurnPlayer()~=tp and Duel.IsMainPhase()
end
-- 过滤函数：筛选额外卡组中当前可用自己场上怪兽进行XYZ召唤的植物族XYZ怪兽。
function s.xyzfilter(c)
	return c:IsRace(RACE_PLANT) and c:IsXyzSummonable(nil)
end
-- ③效果的目标设定函数：检查额外卡组是否存在可XYZ召唤的植物族怪兽，设置操作信息并向对方提示所选效果。
function s.xyztg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认额外卡组中是否存在至少1只当前可XYZ召唤的植物族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置本次效果从额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 向对方玩家发送自己已选择发动该效果的提示。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ③效果的处理函数：获取额外卡组中可XYZ召唤的植物族怪兽，由玩家选择1只并执行XYZ召唤手续。
function s.xyzop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取额外卡组中所有满足s.xyzfilter条件、当前可XYZ召唤的植物族怪兽。
	local g=Duel.GetMatchingGroup(s.xyzfilter,tp,LOCATION_EXTRA,0,nil)
	if g:GetCount()>0 then
		-- 向自己玩家发送「请选择要特殊召唤的卡」的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=g:Select(tp,1,1,nil)
		-- 让玩家用场上的素材对选中的植物族XYZ怪兽执行XYZ召唤。
		Duel.XyzSummon(tp,tg:GetFirst(),nil)
	end
end
