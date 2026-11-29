--鬼神 夜魅
local s,id,o=GetID()
-- 初始化卡片效果：设置同调召唤手续与苏生限制，并注册①效果（特殊召唤成功及从场上送墓两个触发点）与②效果。
function s.initial_effect(c)
	-- 设置同调召唤条件：需要1只调整和1只以上调整以外的怪兽。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合，或者场上的这张卡被送去墓地的场合才能发动。从卡组选1张「艮神鬼」陷阱卡加入手卡或在自己场上盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(s.thcon)
	c:RegisterEffect(e2)
	-- ②：自己墓地有陷阱卡存在的场合才能发动。场上的里侧表示的卡全部回到手卡。自己墓地有陷阱卡5张以上存在的场合，可以再让对方场上的卡全部回到手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.rthcon)
	e3:SetTarget(s.rthtg)
	e3:SetOperation(s.rthop)
	c:RegisterEffect(e3)
end
-- ①效果（送墓触发分支）的发动条件：检查这张卡送去墓地前是否位于场上。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 过滤条件：筛选「艮神鬼」陷阱卡，且满足能够加入手卡或能够盖放到场上之一。
function s.thfilter(c)
	if not (c:IsSetCard(0x1e4) and c:IsType(TYPE_TRAP)) then return false end
	return c:IsAbleToHand() or c:IsSSetable()
end
-- ①效果的目标检查：确认卡组存在满足条件的「艮神鬼」陷阱卡，并向对方提示已选择发动该效果。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断卡组是否存在至少1张可检索或可盖放的「艮神鬼」陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向对方发送本效果已选择发动的提示信息。
	Duel.Hint(HINT_OPSELECTED,1-tp,aux.Stringid(id,0))
end
-- ①效果的处理过程：从卡组选1张「艮神鬼」陷阱卡，根据可操作性与玩家选择将其加入手卡（并展示）或盖放到场上。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要操作的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 让玩家从卡组选择1张满足条件的「艮神鬼」陷阱卡。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if tc then
		-- 判断该卡是否可加入手卡，且无法盖放或玩家选择了加入手卡选项。
		if tc:IsAbleToHand() and (not tc:IsSSetable() or Duel.SelectOption(tp,1190,1153)==0) then
			-- 将选中的卡加入玩家手卡。
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方玩家公开确认加入手卡的卡片。
			Duel.ConfirmCards(1-tp,tc)
		elseif tc:IsSSetable() then
			-- 将选中的卡盖放到自己场上。
			Duel.SSet(tp,tc)
		end
	end
end
-- ②效果的发动条件：检查自己墓地是否存在陷阱卡。
function s.rthcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己墓地是否有至少1张陷阱卡。
	return Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_TRAP)
end
-- 过滤条件：筛选场上里侧表示且能回到手卡的卡。
function s.rthfilter(c)
	return c:IsFacedown() and c:IsAbleToHand()
end
-- ②效果的目标检查与信息设置：确认双方场上存在里侧表示且能回手卡的卡，并设置返回手卡的操作信息。
function s.rthtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断双方场上是否存在至少1张里侧表示且能回到手卡的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.rthfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 获取双方场上所有里侧表示且能回到手卡的卡片组。
	local sg=Duel.GetMatchingGroup(s.rthfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 声明本次效果将把筛选出的场上里侧表示卡返回手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,sg,sg:GetCount(),0,0)
end
-- ②效果的处理过程：将场上里侧表示卡全部回到手卡；若成功回手且自己墓地有5张以上陷阱卡，可再把对方场上的卡全部回到手卡。
function s.rthop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前双方场上所有里侧表示且能回到手卡的卡片组。
	local sg=Duel.GetMatchingGroup(s.rthfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 执行将里侧表示卡全部返回手卡，并检查实际返回数量是否不为0。
	if Duel.SendtoHand(sg,nil,REASON_EFFECT)~=0
		and sg:IsExists(Card.IsLocation,1,nil,LOCATION_HAND)
		-- 检查自己墓地是否存在至少5张陷阱卡。
		and Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,5,nil,TYPE_TRAP)
		-- 检查对方场上是否存在至少1张能够回到手卡的卡。
		and Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil)
		-- 询问玩家是否追加执行把对方场上卡片全部返回手卡的可选效果。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 插入效果处理分隔，使后续对方场上的卡片回手与前面的操作视为不同时处理。
		Duel.BreakEffect()
		-- 获取对方场上所有能够回到手卡的卡片组。
		local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,nil)
		-- 将获取到的对方场上所有卡片返回手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
