--ガガガの脱出劇
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有「我我我」怪兽存在，对方把怪兽的效果发动时才能发动。那个发动无效。那之后，以下效果可以适用。
-- ●选自己1张手卡丢弃，从卡组把1只「我我我」怪兽特殊召唤。
-- ②：把墓地的这张卡除外才能发动。自己场上的「我我我」怪兽全部变成守备表示，这个回合中，自己场上的「我我我」怪兽不会被战斗·效果破坏。
local s,id,o=GetID()
-- 定义卡片的初始效果注册函数initial_effect，注册反击陷阱发动效果①（无效对方怪兽效果发动并可选丢1手卡特召卡组「我我我」）以及墓地除外效果②（将「我我我」怪兽全部变为守备表示并赋予本回合战效免破）。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上有「我我我」怪兽存在，对方把怪兽的效果发动时才能发动。那个发动无效。那之后，以下效果可以适用。●选自己1张手卡丢弃，从卡组把1只「我我我」怪兽特殊召唤。（注：e1未声明CATEGORY_DECKDES且target未登记LOCATION_DECK，详见第61行诊断注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动无效"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_HANDES_SELF+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。自己场上的「我我我」怪兽全部变成守备表示，这个回合中，自己场上的「我我我」怪兽不会被战斗·效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"改变表示形式"
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置发动②效果的代价：将墓地中的这张卡除外（使用aux.bfgcost快捷函数）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.postg)
	e2:SetOperation(s.posop)
	c:RegisterEffect(e2)
end
-- 定义筛选函数cfilter：检查卡片是否为表侧表示的「我我我」字段（0x54）怪兽。
function s.cfilter(c)
	return c:IsSetCard(0x54) and c:IsFaceup()
end
-- 定义①效果的发动条件condition：检查自己怪兽区域是否有表侧表示的「我我我」怪兽，且对方发动了可以被无效的怪兽效果。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否存在至少1只表侧表示的「我我我」怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查触发连锁是否为怪兽效果、该发动能否被无效，且发动者为对方。
		and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev) and rp==1-tp
end
-- 定义①效果的目标与操作信息设置函数target：登记无效发动的操作信息（注：未登记从卡组特殊召唤的LOCATION_DECK操作信息，会导致《灰流丽》无法连锁）。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置本次连锁的操作信息：预计无效引发连锁的对方效果发动（数量1）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 定义特殊召唤筛选函数spfilter：检查卡片是否为「我我我」字段（0x54）怪兽，且能被本效果特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x54) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果的处理函数activate：先无效对方怪兽效果的发动；若无效成功，且满足有可丢弃手卡、怪兽区域有空位、卡组存在可特殊召唤的「我我我」怪兽，则可选择中断时点后丢弃1张手卡并从卡组特殊召唤1只「我我我」怪兽。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效对应连锁的发动，仅在无效成功时执行后续可选处理。
	if Duel.NegateActivation(ev) then
		-- 获取自己手卡中可因效果丢弃的卡片组sg。
		local sg=Duel.GetMatchingGroup(Card.IsDiscardable,tp,LOCATION_HAND,0,nil,REASON_EFFECT+REASON_DISCARD)
		if sg:GetCount()>0
			-- 检查自己怪兽区域的可用空位数是否大于0。
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 检查自己卡组是否存在至少1只符合spfilter条件的「我我我」怪兽。
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
			-- 询问控制者是否适用可选的后续效果（丢弃1张手卡并从卡组特殊召唤「我我我」怪兽）。
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否特殊召唤？"
			-- 调用Duel.BreakEffect()中断当前效果，使发动无效与后续「●」处理视为不同时处理（符合官方FAQ裁定）。
			Duel.BreakEffect()
			-- 向控制者发送选择提示信息：“请选择要丢弃的手牌”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
			local dg=sg:Select(tp,1,1,nil)
			-- 洗切控制者的手卡（防止对方通过手卡位置追踪其他手卡信息）。
			Duel.ShuffleHand(tp)
			-- 将选中的1张手卡因效果丢弃送去墓地（边界说明：官方FAQ裁定须在丢弃成功后才进行特殊召唤，脚本此处未检查Duel.SendtoGrave(...)>0返回值）。
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
			-- 向控制者发送选择提示信息：“请选择要特殊召唤的卡”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 让控制者从自己卡组选择1只符合spfilter条件的「我我我」怪兽。
			local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
			if g:GetCount()>0 then
				-- 将选中的「我我我」怪兽以表侧表示特殊召唤到自己场上。【真实脚本缺陷 / YGO266】效果处理中包含从卡组特殊召唤怪兽，但第11行e1:SetCategory未声明CATEGORY_DECKDES，且target（第39-42行）未调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)，会导致《灰流丽》等效果无法正常连锁。正确思路：在e1:SetCategory补充CATEGORY_DECKDES并在target中登记LOCATION_DECK的特殊召唤操作信息。
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
-- 定义②效果的筛选函数posfilter：检查卡片是否为表侧攻击表示、属于「我我我」字段（0x54）且可以改变表示形式的怪兽。
function s.posfilter(c)
	return c:IsPosition(POS_FACEUP_ATTACK) and c:IsSetCard(0x54) and c:IsCanChangePosition()
end
-- 定义②效果的目标检查函数postg：确认自己怪兽区域存在至少1只符合posfilter条件的怪兽，并登记改变表示形式的操作信息。
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区域存在至少1只表侧攻击表示且可改变表示形式的「我我我」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.posfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 获取自己怪兽区域所有符合posfilter条件的怪兽卡片组。
	local g=Duel.GetMatchingGroup(s.posfilter,tp,LOCATION_MZONE,0,nil)
	-- 设置本次连锁的改变表示形式操作信息，目标为这些怪兽及其数量。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- 定义②效果的处理函数posop：将符合条件的「我我我」怪兽全部变为守备表示；若成功改变了至少1只怪兽的表示形式，则注册玩家持续效果，使自己场上表侧表示的「我我我」怪兽直到回合结束不会被战斗或效果破坏。
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己怪兽区域所有符合posfilter条件的怪兽卡片组。
	local g=Duel.GetMatchingGroup(s.posfilter,tp,LOCATION_MZONE,0,nil)
	-- 将符合条件的怪兽全部变为守备表示（表侧攻击变表侧守备、里侧攻击变里侧守备），并检查是否至少改变了1只。
	if Duel.ChangePosition(g,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE,0,0)>0 then
		-- 这个回合中，自己场上的「我我我」怪兽不会被战斗·效果破坏。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetTarget(s.etarget)
		e1:SetValue(1)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向控制者tp注册持续到本回合结束的战斗破坏免疫效果e1。
		Duel.RegisterEffect(e1,tp)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		-- 向控制者tp注册持续到本回合结束的效果破坏免疫效果e2。
		Duel.RegisterEffect(e2,tp)
	end
end
-- 定义免疫效果的适用范围函数etarget：检查卡片是否为自己场上表侧表示的「我我我」字段（0x54）怪兽（包括效果适用后才表侧表示存在于自己场上的怪兽，符合官方FAQ裁定）。
function s.etarget(e,c)
	return c:IsFaceup() and c:IsSetCard(0x54)
end
