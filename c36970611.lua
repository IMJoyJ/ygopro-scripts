--PSYフレーム・オーバーロード
-- 效果：
-- ①：1回合1次，从自己手卡以及自己场上的表侧表示怪兽之中把1只「PSY骨架」怪兽除外，以场上1张卡为对象才能把这个效果发动。那张卡里侧表示除外。
-- ②：把墓地的这张卡除外才能发动。从卡组把「PSY骨架超载」以外的1张「PSY骨架」卡加入手卡。这个效果在这张卡送去墓地的回合不能发动。
function c36970611.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- ①：1回合1次，从自己手卡以及自己场上的表侧表示怪兽之中把1只「PSY骨架」怪兽除外，以场上1张卡为对象才能把这个效果发动。那张卡里侧表示除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(36970611,0))  --"除外"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetCost(c36970611.cost)
	e2:SetTarget(c36970611.target)
	e2:SetOperation(c36970611.operation)
	c:RegisterEffect(e2)
	-- ②：把墓地的这张卡除外才能发动。从卡组把「PSY骨架超载」以外的1张「PSY骨架」卡加入手卡。这个效果在这张卡送去墓地的回合不能发动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(36970611,1))  --"加入手牌"
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCode(EVENT_FREE_CHAIN)
	-- 设置发动条件：这张卡送去墓地的回合不能发动（调用aux.exccon检查回合计数）。
	e3:SetCondition(aux.exccon)
	-- 设置发动代价：将墓地的本卡自身作为cost表侧表示除外（调用aux.bfgcost）。
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c36970611.thtg)
	e3:SetOperation(c36970611.thop)
	c:RegisterEffect(e3)
end
-- 对象筛选条件：可以被玩家tp以里侧表示除外且不等于xc（刚翻开发动时的本卡自身）的卡。
function c36970611.tgfilter(c,tp,xc)
	return c:IsAbleToRemove(tp,POS_FACEDOWN) and c~=xc
end
-- 代价筛选条件：手卡或场上表侧表示的「PSY骨架」（0xc1）怪兽、可作为cost除外，且除外该卡后场上仍存在至少1张可被里侧除外的其他卡作为对象。
function c36970611.cfilter(c,tp,xc)
	return c:IsSetCard(0xc1) and c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsAbleToRemoveAsCost()
		-- 在检验cost候选卡时联动检查：排除该候选卡c及xc后，双方场上是否仍至少有1张可被选为对象并里侧除外的卡。
		and Duel.IsExistingTarget(c36970611.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,tp,xc)
end
-- e2的代价函数：若本卡刚发动尚未就绪则标记排除自身，确认存在满足c36970611.cfilter的cost怪兽，选择1只并表侧表示除外作为代价。
function c36970611.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local xc=nil
	if not e:GetHandler():IsStatus(STATUS_EFFECT_ENABLED) then xc=e:GetHandler() end
	-- 发动前提校验：检查自己手卡及怪兽区是否存在满足c36970611.cfilter的「PSY骨架」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c36970611.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil,tp,xc) end
	-- 向发动玩家发送选择提示：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己手卡或怪兽区选择1只满足c36970611.cfilter的「PSY骨架」怪兽。
	local cg=Duel.SelectMatchingCard(tp,c36970611.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil,tp,xc)
	-- 将选中的「PSY骨架」怪兽以表侧表示除外作为发动代价（REASON_COST）。
	Duel.Remove(cg,POS_FACEUP,REASON_COST)
end
-- e2的目标函数：校验转对象合法性（对象需在场且可里侧除外），选定场上1张卡为对象并登记除外操作信息。
function c36970611.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsAbleToRemove(tp,POS_FACEDOWN) end
	if chk==0 then return true end
	local xg=nil
	if not e:GetHandler():IsStatus(STATUS_EFFECT_ENABLED) then xg=e:GetHandler() end
	-- 向发动玩家发送选择提示：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从双方场上（若本卡刚发动尚未就绪则排除本卡自身）选择1张可以里侧表示除外的卡作为对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,xg,tp,POS_FACEDOWN)
	-- 登记当前连锁的除外操作信息：确定要除外的目标为卡片组g中的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- e2的处理函数：取得对象卡，若仍与本效果有联系，则将其里侧表示除外。
function c36970611.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 【真实缺陷/YGO402】以效果（REASON_EFFECT）将对象卡里侧表示除外，但发动型效果 e2 注册时遗漏了 e2:SetCategory(CATEGORY_REMOVE)（仅在 target 中调用了 SetOperationInfo(0,CATEGORY_REMOVE,...)）。虽然通常不影响手动结算，但任何检测效果 Category 是否含 CATEGORY_REMOVE 的卡片/AI/引擎判定将无法识别本效果属于除外效果。建议在 e2 注册时补充 e2:SetCategory(CATEGORY_REMOVE)。
		Duel.Remove(tc,POS_FACEDOWN,REASON_EFFECT)
	end
end
-- 检索筛选条件：「PSY骨架」（0xc1）卡、卡名不是「PSY骨架超载」（36970611）且可以加入手卡。
function c36970611.thfilter(c)
	return c:IsSetCard(0xc1) and not c:IsCode(36970611) and c:IsAbleToHand()
end
-- e3的目标函数：检查卡组中是否存在可检索的「PSY骨架」卡，并登记从卡组加入手卡的操作信息。
function c36970611.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提校验：检查自己卡组是否存在至少1张满足c36970611.thfilter的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c36970611.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁的检索/回手操作信息：预计从自己卡组将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- e3的处理函数：从卡组选择1张满足条件的「PSY骨架」卡加入手卡并给对方确认。
function c36970611.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送选择提示：“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足c36970611.thfilter的卡。
	local g=Duel.SelectMatchingCard(tp,c36970611.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因（REASON_EFFECT）加入发动玩家手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家（1-tp）展示并确认刚加入手卡的卡片。
		Duel.ConfirmCards(1-tp,g)
	end
end
