--Angelechy Strategy Score
local s,id,o=GetID()
-- 初始化卡片效果函数：注册卡片发动时的卡组检索与额外特召自肃效果，以及墓地除外自身回收魔陷区怪兽并特召的效果。
function s.initial_effect(c)
	-- ①：从卡组把「具象天使」卡名以外的1张「具象天使」魔法·陷阱卡加入手卡。这张卡发动后，直到回合结束时自己不是光·暗属性同调怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动（这张卡送去墓地的回合不能发动）。自己魔法与陷阱区域1张表侧表示的原本持有者是自己的「具象天使」怪兽卡回到额外卡组。那之后，可以把那只怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置发动条件为aux.exccon：这张卡送去墓地的回合不能发动此效果。
	e2:SetCondition(aux.exccon)
	-- 设置发动代价为aux.bfgcost：将墓地的这张卡作为代价表侧除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选除自身（id）以外、可加入手卡的「具象天使」（0x1e2）魔法·陷阱卡。
function s.filter(c)
	return c:IsSetCard(0x1e2) and c:IsType(TYPE_SPELL+TYPE_TRAP) and not c:IsCode(id) and c:IsAbleToHand()
end
-- ①效果目标设定：检查卡组是否存在可检索的「具象天使」魔陷卡，并设置加入手卡的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足s.filter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置本次连锁的加入手卡操作信息（从自己卡组检索1张卡）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果发动处理：从卡组选1张「具象天使」魔陷加入手卡并展示，若以发动形式处理则在回合结束前施加额外卡组特召限制。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送选择要加入手卡的卡的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足s.filter条件的「具象天使」魔陷卡。
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡加入玩家手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家确认（展示）加入手卡的卡。
		Duel.ConfirmCards(1-tp,g)
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡发动后，直到回合结束时自己不是光·暗属性同调怪兽不能从额外卡组特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetTarget(s.splimit)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 为玩家tp注册持续到回合结束的特殊召唤限制效果e1。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 特召限制过滤函数：禁止从额外卡组特殊召唤非光·暗属性同调怪兽的怪兽。
function s.splimit(e,c)
	return not (c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsType(TYPE_SYNCHRO)) and c:IsLocation(LOCATION_EXTRA)
end
-- 过滤函数：筛选自己魔陷区表侧表示、原本持有者为自己且可回到额外卡组的「具象天使」（0x1e2）怪兽卡。
function s.tefilter(c,tp)
	return c:IsSetCard(0x1e2) and c:IsCardType(TYPE_MONSTER)
		and c:IsAbleToExtra() and c:IsFaceup() and c:GetOwner()==tp
end
-- ②效果目标设定：检查自己魔陷区是否存在符合条件的怪兽卡，并设置返回额外卡组的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔陷区是否存在满足s.tefilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tefilter,tp,LOCATION_SZONE,0,1,nil,tp) end
	-- 获取自己魔陷区所有满足s.tefilter条件的卡组成的卡片组。
	local g=Duel.GetMatchingGroup(s.tefilter,tp,LOCATION_SZONE,0,nil,tp)
	-- 设置本次连锁的返回额外卡组操作信息（预计处理1张）。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,1,0,0)
end
-- ②效果处理函数：选自己魔陷区1张合规「具象天使」怪兽卡回到额外卡组，若成功回额外且满足特召条件，可选将其特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送选择要返回卡组的卡的提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己魔陷区选择1张满足s.tefilter条件的「具象天使」怪兽卡。
	local sg=Duel.SelectMatchingCard(tp,s.tefilter,tp,LOCATION_SZONE,0,1,1,nil,tp)
	if sg:GetCount()>0 then
		-- 为选中的卡片组sg显示被选中的高亮提示动画。
		Duel.HintSelection(sg)
		-- 将选中的卡洗回额外卡组，并判断是否成功移动了卡片。
		if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
			local tc=sg:GetFirst()
			if tc:IsLocation(LOCATION_EXTRA)
				and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
				-- 检查自己场上是否有可供该额外卡组怪兽特殊召唤的空位。
				and Duel.GetLocationCountFromEx(tp,tp,nil,tc)>0
				-- 询问玩家是否将该回到额外卡组的怪兽特殊召唤。
				and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				-- 插入效果中断，使特殊召唤视为与返回额外卡组不同时处理。
				Duel.BreakEffect()
				-- 将该怪兽在自己场上表侧表示特殊召唤。
				Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
