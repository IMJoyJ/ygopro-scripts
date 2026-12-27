--百鬼羅刹大参上
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1只「哥布林」怪兽加入手卡。那之后，以下效果可以适用。
-- ●场上1个超量素材取除，从手卡把1只4星以下的「哥布林」怪兽特殊召唤。
-- ②：把墓地的这张卡除外才能发动。场上1个超量素材取除。那之后，可以从自己墓地把1只「哥布林」怪兽加入手卡。
local s,id,o=GetID()
-- 注册卡片的两个效果：e1为通常魔法的卡组检索及可选特召效果，e2为墓地除外发动的取除超量素材及可选墓地回收效果，各1回合1次。
function s.initial_effect(c)
	-- ①：从卡组把1只「哥布林」怪兽加入手卡。那之后，以下效果可以适用。●场上1个超量素材取除，从手卡把1只4星以下的「哥布林」怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"卡组检索"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。场上1个超量素材取除。那之后，可以从自己墓地把1只「哥布林」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"取除超量素材"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价为将墓地的这张卡自身除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.dtg)
	e2:SetOperation(s.dop)
	c:RegisterEffect(e2)
end
-- 定义过滤函数s.filter：筛选可加入手卡的「哥布林」怪兽。
function s.filter(c)
	return c:IsSetCard(0xac) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 定义手卡特召过滤函数s.spfilter：筛选4星以下且可被特殊召唤的「哥布林」怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xac) and c:IsType(TYPE_MONSTER) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果的发动目标函数：检查卡组是否存在可检索的「哥布林」怪兽，并声明从卡组加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件：自己卡组是否存在至少1只满足s.filter条件的「哥布林」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置①效果的操作信息：预计从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的结算操作函数：检索1只「哥布林」怪兽加入手卡并给对方确认，随后在条件满足且玩家选择适用时中断效果、取除场上1个超量素材并从手卡特召1只4星以下「哥布林」怪兽。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发出选择提示，要求选择要从卡组加入手卡的「哥布林」怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只「哥布林」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「哥布林」怪兽以效果原因加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认刚刚加入手卡的卡。
		Duel.ConfirmCards(1-tp,g)
		-- 检查自己场上是否有可用怪兽区域且手卡是否存在可特召的4星以下「哥布林」怪兽。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
			-- 检查双方场上是否存在至少1个可以因效果取除的超量素材。
			and Duel.CheckRemoveOverlayCard(tp,1,1,1,REASON_EFFECT)
			-- 询问玩家是否适用后续效果（取除超量素材并从手卡特殊召唤）。
			and Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,2)) then  --"是否取除超量素材特殊召唤？"
			-- 中断当前效果，使检索与随后的取除超量素材及特殊召唤视为不同时处理。
			Duel.BreakEffect()
			-- 从双方场上选择并取除1个超量素材，原因标记为效果。
			Duel.RemoveOverlayCard(tp,1,1,1,1,REASON_EFFECT)
			-- 从自己手卡选择1只4星以下且可特召的「哥布林」怪兽。
			local sg=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
			-- 将选中的「哥布林」怪兽以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 定义②效果的发动目标函数：仅检查双方场上是否存在至少1个可因效果取除的超量素材（由于墓地回收属于可选后半段，此处未设置LOCATION_GRAVE的SetOperationInfo以避免王谷disop错误地连前半段一并无效）。
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件：双方场上是否存在至少1个可因效果取除的超量素材。
	if chk==0 then return Duel.CheckRemoveOverlayCard(tp,1,1,1,REASON_EFFECT) end
end
-- 定义②效果的结算操作函数：先从场上取除1个超量素材并中断效果，再在自己墓地有符合条件的「哥布林」怪兽时允许玩家选择将其加入手卡并给对方确认。
function s.dop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次检查双方场上是否仍存在可因效果取除的超量素材。
	if Duel.CheckRemoveOverlayCard(tp,1,1,1,REASON_EFFECT) then
		-- 从双方场上选择并取除1个超量素材，原因标记为效果。
		Duel.RemoveOverlayCard(tp,1,1,1,1,REASON_EFFECT)
		-- 中断当前效果，使取除超量素材与随后的可选墓地回收视为不同时处理。
		Duel.BreakEffect()
		-- 检查自己墓地是否存在满足s.filter条件的「哥布林」怪兽。
		if Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) then
			-- 询问玩家是否从自己墓地选1只「哥布林」怪兽加入手卡。
			if Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,3)) then  --"是否选墓地的怪兽加入手卡？"
				-- 从自己墓地选择1只「哥布林」怪兽。（真实缺陷[YGO384]：s.dtg因墓地回收属可选后半段而未设LOCATION_GRAVE操作信息本身合理，但结算处s.dop漏用了aux.NecroValleyFilter(s.filter)且未做NecroValleyNegateCheck，导致王家长眠之谷适用中仍能将墓地怪兽加入手卡，违反王谷裁定；应改为用aux.NecroValleyFilter(s.filter)过滤选择）
				local cg=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
				-- 将选中的墓地「哥布林」怪兽以效果原因加入手卡。
				Duel.SendtoHand(cg,nil,REASON_EFFECT)
				-- 向对方确认从墓地加入手卡的卡。
				Duel.ConfirmCards(1-tp,cg)
			end
		end
	end
end
