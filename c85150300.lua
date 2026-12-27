--精霊の狩人
-- 效果：
-- ①：对方准备阶段1次，可以从以下效果选择1个发动。
-- ●从卡组把1只怪兽当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。
-- ●对方可以把自己的魔法与陷阱区域1张怪兽卡在自身场上特殊召唤。那个场合，再让对方支付那个原本攻击力数值的基本分。
-- ②：对方场上有原本持有者是自己的效果怪兽特殊召唤的场合，把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。从卡组把1只4星以下的怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续魔法卡的发动效果e1，以及①的对方准备阶段二选一诱发效果e2和②的从卡组特招4星以下怪兽的诱发效果e3。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：对方准备阶段1次，可以从以下效果选择1个发动。●从卡组把1只怪兽当作永续魔法卡使用在自己的魔法与陷阱区域表侧表示放置。●对方可以把自己的魔法与陷阱区域1张怪兽卡在自身场上特殊召唤。那个场合，再让对方支付那个原本攻击力数值的基本分。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"选择1个效果发动"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
	-- ②：对方场上有原本持有者是自己的效果怪兽特殊召唤的场合，把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。从卡组把1只4星以下的怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- ①效果发动条件：检查当前是否是对方回合（配合EVENT_PHASE+PHASE_STANDBY限定对方准备阶段）。
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（1-tp）。
	return Duel.GetTurnPlayer()==1-tp
end
-- 选项1过滤函数：筛选卡组中可表侧放置到自己魔陷区且不受场上唯一性限制的怪兽。
function s.pfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
end
-- 选项2过滤函数：筛选自己魔陷区原本是怪兽且表侧表示、可由对方特招到对方场上，并且对方LP足够支付其原本攻击力（攻击力非问号）的卡。
function s.sfilter(c,e,tp)
	return c:GetOriginalType()&TYPE_MONSTER>0 and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,1-tp,false,false,POS_FACEUP,1-tp)
		-- 检查对方当前基本分是否大于等于该怪兽的原本攻击力，且印刷攻击力非负（排除原本攻击力为?的怪兽）。
		and Duel.GetLP(1-tp)>=c:GetBaseAttack() and c:GetTextAttack()>=0
end
-- ①效果目标与选项判定：分别计算选项1（放置）与选项2（对方特招）是否可行，至少其一可行时供发动者选择选项并动态更新Category。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ft=0
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then ft=1 end
	-- 判断自己魔陷区可用空位是否大于ft（若是从手卡等非魔陷区发动需额外预留自身1格），作为选项1的前置条件之一。
	local b1=Duel.GetLocationCount(tp,LOCATION_SZONE)>ft
		-- 检查自己卡组中是否存在至少1只符合pfilter条件的怪兽。
		and Duel.IsExistingMatchingCard(s.pfilter,tp,LOCATION_DECK,0,1,nil,tp)
	-- 判断对方主要怪兽区是否有可用空位，作为选项2的前置条件之一。
	local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查自己魔陷区是否存在符合sfilter条件的怪兽卡。【脚本缺陷/YGO301】e2未设置EFFECT_FLAG_CARD_TARGET且卡文不取对象（setop中用Duel.GetMatchingGroup处理），此处却错误调用了Duel.IsExistingTarget，会额外检查目标抗性从而误过滤带有取对象抗性的怪兽卡，导致b2误判为false；应改用Duel.IsExistingMatchingCard(s.sfilter,tp,LOCATION_SZONE,0,1,nil,e,tp)。
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_SZONE,0,1,nil,e,tp)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 or b2 then
		-- 调用aux.SelectFromOptions让发动者tp从可用选项（b1放置怪兽、b2对方特殊召唤）中选择1个。
		op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,2),1},  --"放置怪兽"
			{b2,aux.Stringid(id,3),2})  --"对方特殊召唤"
	end
	e:SetLabel(op)
	if op==1 then
		e:SetCategory(0)
	elseif op==2 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
	end
end
-- ①效果处理：若选1则从卡组选1只怪兽作为永续魔法表侧放置在自己魔陷区；若选2则对方可选择将自己魔陷区1张怪兽卡特招到对方场上并支付其原本攻击力的基本分。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==1 then
		local c=e:GetHandler()
		-- 处理时重新检查自己魔陷区是否仍有空位，没有则中止放置。
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
		-- 向自己玩家显示“请选择要放置到场上的卡”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
		-- 从自己卡组中选择1只符合pfilter条件的怪兽。
		local g=Duel.SelectMatchingCard(tp,s.pfilter,tp,LOCATION_DECK,0,1,1,nil,tp)
		local tc=g:GetFirst()
		if tc then
			-- 将选中的怪兽表侧表示移动到其持有者的魔法与陷阱区域。
			Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true)
			-- 当作永续魔法卡使用（赋予不可无效的EFFECT_CHANGE_TYPE效果使其种类变为永续魔法，直到离场或变为里侧时重置）。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetCode(EFFECT_CHANGE_TYPE)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
			e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
			tc:RegisterEffect(e1)
		end
	elseif e:GetLabel()==2 then
		-- 处理时重新检查对方主要怪兽区是否仍有空位，没有则中止处理。
		if Duel.GetLocationCount(1-tp,LOCATION_MZONE)<=0 then return end
		-- 获取自己魔陷区所有满足sfilter条件（可供对方特招并支付LP）的怪兽卡。
		local sg=Duel.GetMatchingGroup(s.sfilter,tp,LOCATION_SZONE,0,nil,e,tp)
		::cancel::
		-- 若没有符合条件的卡或对方选择“否”（不特殊召唤），则结束本效果处理。
		if sg:GetCount()==0 or not Duel.SelectYesNo(1-tp,aux.Stringid(id,4)) then return false end  --"是否特殊召唤怪兽？"
		-- 向对方玩家显示“是否选择要特殊召唤的卡”的选择提示（实际提示词为“请选择要特殊召唤的卡”）。
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local g=sg:CancelableSelect(1-tp,1,1,nil)
		if g==nil or g:GetCount()==0 then goto cancel end
		local tc=g:GetFirst()
		-- 若对方成功将该怪兽特殊召唤到对方场上，则继续执行支付基本分处理。
		if tc and Duel.SpecialSummon(tc,0,1-tp,1-tp,false,false,POS_FACEUP)~=0 then
			-- 中断效果处理（Duel.BreakEffect），使特殊召唤与随后的支付基本分视为不同时处理。
			Duel.BreakEffect()
			-- 将对方的基本分减去该怪兽的原本攻击力数值（实现支付基本分）。
			Duel.SetLP(1-tp,Duel.GetLP(1-tp)-tc:GetBaseAttack())
		end
	end
end
-- ②效果触发过滤函数：筛选对方控制、原本持有者是自己且为效果怪兽的卡。
function s.spfilter(c,tp)
	return c:IsControler(1-tp) and c:GetOwner()==tp and c:IsType(TYPE_EFFECT)
end
-- ②效果发动条件：检查事件中特殊召唤成功的怪兽群组eg里是否存在符合spfilter条件的怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.spfilter,1,nil,tp)
end
-- ②效果发动代价：确认这张卡处于生效状态且可作为代价送去墓地，然后将其送去墓地。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost() and c:IsStatus(STATUS_EFFECT_ENABLED) end
	-- 将这张表侧表示的魔法与陷阱区域的卡作为效果发动代价送去墓地。
	Duel.SendtoGrave(c,REASON_COST)
end
-- ②效果特招过滤函数：筛选卡组中等级4以下且可被特殊召唤的怪兽。
function s.spfilter1(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果目标判定：检查自己怪兽区有空位且卡组存在4星以下可特招怪兽，并设置操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己主要怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检查（chk==0）：确认自己卡组存在至少1只符合spfilter1条件的4星以下怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter1,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从自己卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理：检查空位后，从自己卡组选择1只4星以下怪兽特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新检查自己主要怪兽区是否仍有空位，没有则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家显示“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组中选择1只符合spfilter1条件的4星以下怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter1,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的4星以下怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
