--アマゾネスの鎖使い
-- 效果：
-- ①：这张卡被战斗破坏送去墓地时，支付1500基本分才能发动。把对方手卡确认，从那之中选1只怪兽加入自己手卡。
function c29654737.initial_effect(c)
	-- ①：这张卡被战斗破坏送去墓地时，支付1500基本分才能发动。把对方手卡确认，从那之中选1只怪兽加入自己手卡。存在真实缺陷(YGO402)：e1 未调用 SetCategory(CATEGORY_TOHAND)，导致依赖检查效果 Category 的逻辑无法识别此效果包含加入手卡处理。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(29654737,0))  --"手牌夺取"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DESTROYED)
	e1:SetCondition(c29654737.condition)
	e1:SetCost(c29654737.cost)
	e1:SetOperation(c29654737.operation)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查本卡是否在墓地、因战斗破坏送去墓地，且对方手卡至少有 1 张。
function c29654737.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and e:GetHandler():IsReason(REASON_BATTLE)
		-- 检查对方(1-tp)当前手卡数量不为 0。
		and Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)~=0
end
-- 发动代价函数：检查玩家是否能支付 1500 基本分，并在发动时支付。
function c29654737.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查：确认玩家 tp 可以支付 1500 基本分。
	if chk==0 then return Duel.CheckLPCost(tp,1500) end
	-- 让玩家 tp 支付 1500 基本分作为发动代价。
	Duel.PayLPCost(tp,1500)
end
-- 效果处理函数：获取并确认对方手卡，若有怪兽则让玩家选 1 只加入自己手卡，最后洗切对方手卡。
function c29654737.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方(1-tp)当前的手卡卡片组 g。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g:GetCount()>0 then
		-- 将对方手卡卡片组 g 展示给玩家 tp 确认。
		Duel.ConfirmCards(tp,g)
		local tg=g:Filter(Card.IsType,nil,TYPE_MONSTER)
		if tg:GetCount()>0 then
			-- 向玩家 tp 发送选择提示：请选择要加入手牌的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local sg=tg:Select(tp,1,1,nil)
			-- 将选中的对方手卡怪兽 sg 以效果原因(REASON_EFFECT)加入玩家 tp 的手卡。真实缺陷(YGO402)：发动型效果 e1 的 operation 调用了 Duel.SendtoHand，但 e1 未设置 SetCategory（缺少 CATEGORY_TOHAND），导致依赖检查效果 Category 的判定或 AI 逻辑无法识别其含加入手卡效果，应在 e1 初始化时补充 e1:SetCategory(CATEGORY_TOHAND)。
			Duel.SendtoHand(sg,tp,REASON_EFFECT)
		end
		-- 洗切对方(1-tp)剩余的手卡。
		Duel.ShuffleHand(1-tp)
	end
end
