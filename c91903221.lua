--エヴォルド・エルギネル
-- 效果：
-- 场上的这张卡被解放送去墓地时，从卡组抽1张卡。那之后，可以让手卡1只恐龙族怪兽回到卡组，从卡组把1只名字带有「进化虫」的怪兽加入手卡。
function c91903221.initial_effect(c)
	-- 场上的这张卡被解放送去墓地时，从卡组抽1张卡。那之后，可以让手卡1只恐龙族怪兽回到卡组，从卡组把1只名字带有「进化虫」的怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91903221,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_SINGLE)
	e1:SetCode(EVENT_RELEASE)
	e1:SetCondition(c91903221.condition)
	e1:SetTarget(c91903221.target)
	e1:SetOperation(c91903221.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：检查这张卡被解放前是否在场上，以及当前是否在墓地。
function c91903221.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) and e:GetHandler():IsLocation(LOCATION_GRAVE)
end
-- 过滤函数：筛选手卡中可以返回卡组的恐龙族怪兽。
function c91903221.filter1(c)
	return c:IsRace(RACE_DINOSAUR) and c:IsAbleToDeck()
end
-- 过滤函数：筛选卡组中可以加入手卡的「进化虫」怪兽。
function c91903221.filter2(c)
	return c:IsSetCard(0x304e) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 目标函数：作为诱发必发效果，chk==0 时始终返回 true，并登记抽1张卡的操作信息。
function c91903221.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计玩家 tp 从卡组抽1张卡（CATEGORY_DRAW）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理函数：先抽1张卡，再判断是否能且愿意将手卡1只恐龙族怪兽返回卡组并检索1只「进化虫」怪兽加入手卡。
function c91903221.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因让玩家 tp 从卡组抽1张卡。
	Duel.Draw(tp,1,REASON_EFFECT)
	-- 获取玩家 tp 手卡中所有可返回卡组的恐龙族怪兽。
	local g1=Duel.GetMatchingGroup(c91903221.filter1,tp,LOCATION_HAND,0,nil)
	-- 获取玩家 tp 卡组中所有可加入手卡的「进化虫」怪兽。
	local g2=Duel.GetMatchingGroup(c91903221.filter2,tp,LOCATION_DECK,0,nil)
	-- 若同时存在可回卡组的恐龙族手卡与可检索的「进化虫」怪兽，则询问玩家 tp 是否发动后续可选效果。
	if g1:GetCount()>0 and g2:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(91903221,1)) then  --"是否要把1只名字带有「进化虫」的怪兽加入手卡？"
		-- 中断效果处理，使之后的“回卡组并检索”视为与前面的“抽卡”不同时处理。
		Duel.BreakEffect()
		-- 向玩家 tp 发送选择提示：请选择要返回卡组的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local tg1=g1:Select(tp,1,1,nil)
		-- 向对方（1-tp）展示选中的要返回卡组的恐龙族怪兽。
		Duel.ConfirmCards(1-tp,tg1)
		-- 【脚本缺陷/YGO402】以效果原因将选中的恐龙族怪兽返回持有者卡组并洗牌。但 e1:SetCategory 仅设置了 CATEGORY_DRAW+CATEGORY_SEARCH，漏写了 CATEGORY_TODECK（尽管同为可选后续分支的检索已标注 CATEGORY_SEARCH）；会导致检测 CATEGORY_TODECK 的效果或连锁判定漏判，应补写 CATEGORY_TODECK。
		Duel.SendtoDeck(tg1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		-- 向玩家 tp 发送选择提示：请选择要加入手牌的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local tg2=g2:Select(tp,1,1,nil)
		-- 以效果原因将选中的「进化虫」怪兽从卡组加入手卡。
		Duel.SendtoHand(tg2,nil,REASON_EFFECT)
		-- 向对方（1-tp）展示加入手卡的「进化虫」怪兽。
		Duel.ConfirmCards(1-tp,tg2)
	end
end
