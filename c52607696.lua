--幻惑のバリア －ミラージュフォース－
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：对方怪兽的攻击宣言时才能发动。从自己的手卡·墓地把1只幻想魔族怪兽特殊召唤，那只攻击怪兽回到手卡。
-- ②：这张卡在墓地存在的状态，自己场上的表侧表示的幻想魔族怪兽因对方的效果从场上离开的场合，把这张卡除外才能发动。从自己的手卡·墓地把1只幻想魔族怪兽特殊召唤。
local s,id,o=GetID()
-- 注册卡片「幻惑防护罩 -幻象之力-」的全部效果：e1为对方怪兽攻击宣言时发动的通常陷阱效果，e2为墓地触发的特殊召唤效果（注：e2存在漏写SetCategory的静态诊断问题）。
function s.initial_effect(c)
	-- ①：对方怪兽的攻击宣言时才能发动。从自己的手卡·墓地把1只幻想魔族怪兽特殊召唤，那只攻击怪兽回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡在墓地存在的状态，自己场上的表侧表示的幻想魔族怪兽因对方的效果从场上离开的场合，把这张卡除外才能发动。从自己的手卡·墓地把1只幻想魔族怪兽特殊召唤。（真实脚本缺陷[YGO316]：e2的s.sptg顶层无条件声明了CATEGORY_SPECIAL_SUMMON的SetOperationInfo，但e2注册时完全省略了SetCategory(CATEGORY_SPECIAL_SUMMON)，会导致依赖Effect.IsHasCategory/GetCategory的判定或AI识别遗漏该特殊召唤分类，应补充e2:SetCategory(CATEGORY_SPECIAL_SUMMON)）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	-- 设置②效果的发动代价为将墓地的这张卡表侧表示除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：获取当前攻击怪兽并判定其控制者是否为对方。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗进行攻击的怪兽卡对象。
	local at=Duel.GetAttacker()
	return at:IsControler(1-tp)
end
-- 可特殊召唤怪兽的过滤函数：判定卡片是否为幻想魔族且能被当前效果通常规则特殊召唤。
function s.filter(c,e,tp)
	return c:IsRace(RACE_ILLUSION) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的对象与发动合法性检查：确认攻击怪兽仍与战斗关联、可回到手卡，自己怪兽区有空位，且手卡·墓地存在可特殊召唤的幻想魔族怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取本次战斗进行攻击的怪兽卡对象。
	local at=Duel.GetAttacker()
	if chk==0 then return at:IsRelateToBattle() and at:IsAbleToHand()
		-- 检查自己主要怪兽区是否至少有1个空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡或墓地是否存在至少1只满足s.filter条件的幻想魔族怪兽。
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：预计将攻击怪兽at共1张卡送回手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,at,1,0,0)
	-- 设置操作信息：预计从自己手卡·墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- ①效果的处理函数：检查空位后从手卡·墓地选1只不受王家长眠之谷影响且符合条件的幻想魔族怪兽表侧特殊召唤，若成功特召且攻击怪兽仍与战斗关联，则将该攻击怪兽回到手卡。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区已无空位，则直接结束效果处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从手卡·墓地中恰好选择1只满足s.filter且不受王家长眠之谷影响的幻想魔族怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 若成功选到卡并将其表侧表示特殊召唤到自己场上，则进入后续处理。
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 重新获取本次战斗的攻击怪兽卡对象。
		local at=Duel.GetAttacker()
		if at:IsRelateToBattle() then
			-- 将那只攻击怪兽以效果原因送回其持有者的手卡。
			Duel.SendtoHand(at,nil,REASON_EFFECT)
		end
	end
end
-- ②效果触发条件中单张离场卡的过滤函数：判定该卡离场前是否为自己场上表侧表示的幻想魔族怪兽，且因对方的效果从怪兽区离开。
function s.spcfilter(c,tp)
	return bit.band(c:GetPreviousRaceOnField(),RACE_ILLUSION)~=0 and c:IsPreviousControler(tp)
		and c:IsPreviousPosition(POS_FACEUP) and c:GetReasonPlayer()==1-tp
		and c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_MZONE)
end
-- ②效果的发动条件函数：检查本次离场事件卡片组eg中是否存在至少1张满足s.spcfilter条件的怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spcfilter,1,nil,tp)
end
-- ②效果的发动合法性检查与操作信息设置函数：chk==0时检查自己怪兽区有空位且手卡·墓地存在可特召的幻想魔族怪兽，并设置特殊召唤操作信息。（注：函数内第63行local at=Duel.GetAttacker()为从①效果复制粘贴残留的未使用死变量；第66行触发YGO316警告，因e2漏写SetCategory）。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 无用代码/死变量：获取当前攻击怪兽的局部变量at在s.sptg中完全未被使用，系从①效果的s.target复制粘贴时遗留，建议删除。
	local at=Duel.GetAttacker()
	-- 当检查能否发动时，判定自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且判定自己手卡·墓地是否存在至少1只满足s.filter条件的可特殊召唤幻想魔族怪兽。
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡·墓地特殊召唤1只怪兽。（真实脚本缺陷[YGO316]：此处顶层无条件声明了CATEGORY_SPECIAL_SUMMON，但效果e2注册时漏写了e2:SetCategory(CATEGORY_SPECIAL_SUMMON)，会导致依赖效果静态分类的判定或AI识别失效，应在e2中补上SetCategory）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- ②效果的处理函数：检查怪兽区空位后，从自己手卡·墓地选1只不受王家长眠之谷影响且满足条件的幻想魔族怪兽表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区已无空位，则直接结束效果处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从手卡·墓地中恰好选择1只满足s.filter且不受王家长眠之谷影响的幻想魔族怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
