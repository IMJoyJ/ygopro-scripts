--悪魂邪苦止
-- 效果：
-- 自己场上存在的这张卡被战斗破坏送去墓地时，可以从自己卡组把「恶魂邪苦止」加入手卡。之后卡组洗切。
function c10456559.initial_effect(c)
	-- 自己场上存在的这张卡被战斗破坏送去墓地时，可以从自己卡组把「恶魂邪苦止」加入手卡。之后卡组洗切。（注：op中Duel.SendtoHand后缺少Duel.ConfirmCards向对手确认检索卡）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetDescription(aux.Stringid(10456559,0))  --"把「恶魂邪苦止」加入手牌"
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetCondition(c10456559.condition)
	e1:SetTarget(c10456559.target)
	e1:SetOperation(c10456559.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：这张卡被战斗破坏送去墓地，且破坏前的控制者为效果发动方tp
function c10456559.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsLocation(LOCATION_GRAVE) and c:IsPreviousControler(tp) and c:IsReason(REASON_BATTLE)
end
-- 过滤条件：卡名为「恶魂邪苦止」(10456559)且能够加入手卡
function c10456559.filter(c)
	return c:IsCode(10456559) and c:IsAbleToHand()
end
-- 效果对象/发动前检查与操作信息设置：检查卡组是否存在可加入手卡的「恶魂邪苦止」，并上报从卡组加入手卡的操作信息
function c10456559.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己卡组中至少存在1张满足filter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c10456559.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组(LOCATION_DECK)将1张卡加入手卡(CATEGORY_TOHAND)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理：提示玩家选择卡，从自己卡组选取1至3张「恶魂邪苦止」加入手卡（缺陷：缺少Duel.ConfirmCards向对手公开确认）
function c10456559.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向tp发送选择提示消息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让tp从自己卡组选择1至3张满足filter条件的卡（官方FAQ确认可同时将多张同名卡加入手卡）
	local g=Duel.SelectMatchingCard(tp,c10456559.filter,tp,LOCATION_DECK,0,1,3,nil)
	-- 将选中的卡以效果原因加入各自持有者手卡（卡组移动后引擎自动洗切）；【缺陷/YGO349】从非公开区域LOCATION_DECK按条件检索后未调用Duel.ConfirmCards(1-tp,g)向对手公开确认所检索卡片，违背OCG规则
	Duel.SendtoHand(g,nil,REASON_EFFECT)
end
