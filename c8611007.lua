--ラヴァルバル・ドラグーン
-- 效果：
-- 调整＋调整以外的炎属性怪兽1只以上
-- ①：1回合1次，自己主要阶段才能发动。从卡组把1只「熔岩」怪兽加入手卡。那之后，从手卡选1只「熔岩」怪兽送去墓地。
function c8611007.initial_effect(c)
	-- 同调召唤手续：调整怪兽1只＋调整以外的炎属性怪兽1只以上。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsAttribute,ATTRIBUTE_FIRE),1)
	c:EnableReviveLimit()
	-- ①：1回合1次，自己主要阶段才能发动。从卡组把1只「熔岩」怪兽加入手卡。那之后，从手卡选1只「熔岩」怪兽送去墓地。【真实脚本缺陷 / YGO402】e1的SetCategory仅写了CATEGORY_TOHAND+CATEGORY_SEARCH，漏写了CATEGORY_TOGRAVE（与第24行SetOperationInfo及第39行Duel.SendtoGrave不一致）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(8611007,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c8611007.target)
	e1:SetOperation(c8611007.operation)
	c:RegisterEffect(e1)
end
-- 检索过滤函数：筛选卡组中卡名带有「熔岩」且可以加入手卡的怪兽。
function c8611007.filter(c)
	return c:IsSetCard(0x39) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果目标与操作信息设置：检查卡组是否存在可检索的「熔岩」怪兽，并设置从卡组加手与从手卡送墓的操作信息。
function c8611007.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己卡组存在至少1只可以加入手卡的「熔岩」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c8611007.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预计从自己卡组将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 设置连锁操作信息：预计从自己手卡将1张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)
end
-- 送墓过滤函数：筛选手卡中卡名带有「熔岩」的怪兽。
function c8611007.tgfilter(c)
	return c:IsSetCard(0x39) and c:IsType(TYPE_MONSTER)
end
-- ①效果处理：从卡组选1只「熔岩」怪兽加入手卡并给对方确认、洗切手卡，中断效果后从手卡选1只「熔岩」怪兽送去墓地。
function c8611007.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只可加入手卡的「熔岩」怪兽。
	local g=Duel.SelectMatchingCard(tp,c8611007.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()==0 then return end
	-- 将选中的「熔岩」怪兽以效果原因加入其持有者的手卡。
	Duel.SendtoHand(g,nil,REASON_EFFECT)
	-- 向对方(1-tp)确认所检索加入手卡的卡片。
	Duel.ConfirmCards(1-tp,g)
	-- 手动洗切自己(tp)的手卡（重置刚检索卡片的公开状态）。
	Duel.ShuffleHand(tp)
	-- 中断当前效果处理，使检索加入手卡与接下来的从手卡送墓视为不同时处理。
	Duel.BreakEffect()
	-- 提示玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡选择1只「熔岩」怪兽准备送去墓地。
	local dg=Duel.SelectMatchingCard(tp,c8611007.tgfilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 将选中的「熔岩」怪兽以效果原因送去墓地。【真实脚本缺陷 / YGO402】e1仅设置了SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)，漏写了CATEGORY_TOGRAVE，与target中的SetOperationInfo(0,CATEGORY_TOGRAVE,...)及本行Duel.SendtoGrave不一致；正确做法是在e1初始化时补充+CATEGORY_TOGRAVE，以免检查Effect.IsHasCategory/GetCategory的判定遗漏送墓分类。
	Duel.SendtoGrave(dg,REASON_EFFECT)
end
