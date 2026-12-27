--繋がり－Ai－
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把手卡1只电子界族怪兽给对方观看才能发动。给人观看的怪兽属性的以下效果适用。这张卡的发动后，直到回合结束时自己不是电子界族怪兽不能特殊召唤。
-- ●暗：给人观看的怪兽特殊召唤，从卡组把1只暗属性以外而4星以下的电子界族怪兽加入手卡。
-- ●暗以外：给人观看的怪兽回到卡组，和回去的怪兽属性不同的1只「@火灵天星」怪兽从卡组加入手卡。
local s,id,o=GetID()
-- 卡片初始化函数：注册本卡的发动效果e1，并配置1回合1张的誓约次数限制。
function s.initial_effect(c)
	-- 对应效果原文：这个卡名的卡在1回合只能发动1张。①：把手卡1只电子界族怪兽给对方观看才能发动。给人观看的怪兽属性的以下效果适用。●暗：给人观看的怪兽特殊召唤，从卡组把1只暗属性以外而4星以下的电子界族怪兽加入手卡。●暗以外：给人观看的怪兽回到卡组，和回去的怪兽属性不同的1只「@火灵天星」怪兽从卡组加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TODECK|CATEGORY_SEARCH|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 发动代价标记函数（cost）：将e的Label置为1，用于通知target函数本卡正在执行正规发动流程。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	if chk==0 then return true end
end
-- 暗属性分支的检索过滤条件：可加入手卡、暗属性以外、4星以下的电子界族怪兽。【严重真实缺陷】第26行RACE_CYBERS拼写错误（少写E），应为RACE_CYBERSE；Lua中nil值会导致暗属性分支检索完全失效。
function s.thdfilter(c)
	-- 【真实缺陷/YGO392】卡文提及「暗属性以外」，但使用not c:IsAttribute(ATTRIBUTE_DARK)在面对同时具有暗属性与其他属性的多属性怪兽时会返回false而漏判（多属性怪兽同时视作暗属性以外）；应改用c:IsNonAttribute(ATTRIBUTE_DARK)或c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_DARK)。
	return c:IsAbleToHand() and not c:IsAttribute(ATTRIBUTE_DARK)
		and c:IsLevelBelow(4) and c:IsRace(RACE_CYBERS)
end
-- 暗以外分支的检索过滤条件：可加入手卡、属性与回卡组怪兽不同且字段为0x135（@火灵天星）的卡。
function s.thndfilter(c,att)
	return c:IsAbleToHand() and not c:IsAttribute(att) and c:IsSetCard(0x135)
end
-- 展示代价怪兽的过滤条件：未公开的电子界族怪兽，且按其暗属性/暗以外分支分别满足后续特召+检索或回卡组+检索的成立条件。
function s.cfilter(c,e,tp)
	return c:IsRace(RACE_CYBERSE) and not c:IsPublic()
		and (c:IsAttribute(ATTRIBUTE_DARK)
		-- 检查该暗属性怪兽能否被特殊召唤，且自己怪兽区有空位。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组中是否存在满足thdfilter（暗属性以外、4星以下电子界族）的卡。
		and Duel.IsExistingMatchingCard(s.thdfilter,tp,LOCATION_DECK,0,1,nil)
		-- 【真实缺陷/YGO392】判定「●暗以外」分支使用了not c:IsAttribute(ATTRIBUTE_DARK)，面对同时具有暗属性及其他属性的多属性怪兽时会漏判（无法将其视为暗以外怪兽展示并回卡组）；应改用c:IsNonAttribute(ATTRIBUTE_DARK)或c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_DARK)。
		or not c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToDeck()
		-- 检查自己卡组中是否存在属性与该怪兽不同、且字段为「@火灵天星」的可加入手卡怪兽。
		and Duel.IsExistingMatchingCard(s.thndfilter,tp,LOCATION_DECK,0,1,nil,c:GetAttribute()))
end
-- target函数：确认由正规cost进入发动，从手卡选择1只满足cfilter的电子界族怪兽展示给对方并洗切手卡，随后按其属性设置对应的操作信息与效果分类，并将其设为效果关联目标。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if e:GetLabel()==0 then return false end
		e:SetLabel(0)
		-- 检查自己手卡是否存在至少1只满足cfilter的可展示电子界族怪兽。
		return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
	end
	e:SetLabel(0)
	-- 向发动玩家提示选择给对方确认的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让发动玩家从自己手卡选择1只满足cfilter的电子界族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	-- 将选择的怪兽g给对方确认观看。
	Duel.ConfirmCards(1-tp,g)
	-- 手动洗切发动玩家的手卡。
	Duel.ShuffleHand(tp)
	local gc=g:GetFirst()
	if gc:IsAttribute(ATTRIBUTE_DARK) then
		-- 设置暗属性分支的操作信息：预计特殊召唤展示的怪兽gc。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,gc,1,0,0)
		e:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_SEARCH|CATEGORY_TOHAND)
	else
		-- 设置暗以外分支的操作信息：预计将展示的怪兽gc返回卡组。
		Duel.SetOperationInfo(0,CATEGORY_TODECK,gc,1,0,0)
		e:SetCategory(CATEGORY_TODECK|CATEGORY_SEARCH|CATEGORY_TOHAND)
	end
	-- 将展示的怪兽g设置为与当前效果关联的对象卡（不取对象）。
	Duel.SetTargetCard(g)
end
-- 效果处理函数（activate）：若展示的怪兽仍与效果有联系，按其属性分别执行「特殊召唤并检索暗以外4星以下电子界族」或「回卡组并检索属性不同的@火灵天星」；处理末尾施加电子界族特召自肃。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时通过SetTargetCard关联的展示怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		if tc:IsAttribute(ATTRIBUTE_DARK) then
			-- 将暗属性怪兽tc表侧表示特殊召唤到自己场上，若特召成功则继续检索。
			if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0
				-- 检查自己卡组是否存在满足thdfilter的可检索怪兽。
				and Duel.IsExistingMatchingCard(s.thdfilter,tp,LOCATION_DECK,0,1,nil) then
				-- 向发动玩家提示选择要加入手卡的卡。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
				-- 从自己卡组选择1只满足thdfilter的怪兽。
				local g=Duel.SelectMatchingCard(tp,s.thdfilter,tp,LOCATION_DECK,0,1,1,nil)
				if g:GetCount()>0 then
					-- 将选中的卡g加入持有者手卡。
					Duel.SendtoHand(g,nil,REASON_EFFECT)
					-- 将加入手卡的卡g给对方确认。
					Duel.ConfirmCards(1-tp,g)
				end
			end
		else
			local att=tc:GetAttribute()
			-- 将暗以外的怪兽tc返回卡组洗切，若成功返回卡组则继续检索。
			if Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_DECK)
				-- 检查自己卡组是否存在满足thndfilter（属性与att不同的「@火灵天星」）的可检索怪兽。
				and Duel.IsExistingMatchingCard(s.thndfilter,tp,LOCATION_DECK,0,1,nil,att) then
				-- 向发动玩家提示选择要加入手卡的卡。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
				-- 从自己卡组选择1只满足thndfilter的怪兽。
				local g=Duel.SelectMatchingCard(tp,s.thndfilter,tp,LOCATION_DECK,0,1,1,nil,att)
				if g:GetCount()>0 then
					-- 将选中的卡g加入持有者手卡。
					Duel.SendtoHand(g,nil,REASON_EFFECT)
					-- 将加入手卡的卡g给对方确认。
					Duel.ConfirmCards(1-tp,g)
				end
			end
		end
	end
	-- 对应效果原文：这张卡的发动后，直到回合结束时自己不是电子界族怪兽不能特殊召唤。（注意注册自肃前缺少IsHasType(EFFECT_TYPE_ACTIVATE)守卫）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTarget(s.splimit)
	-- 【真实缺陷/YGO393】将电子界族特召自肃效果注册给玩家tp。但卡文明写「这张卡的发动后」，此处缺少if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end守卫；若本卡效果被其他卡复制适用（非卡的发动），会错误施加自肃。
	Duel.RegisterEffect(e1,tp)
end
-- 特召自肃的限制目标函数：禁止特殊召唤电子界族以外的怪兽。
function s.splimit(e,c)
	return not c:IsRace(RACE_CYBERSE)
end
