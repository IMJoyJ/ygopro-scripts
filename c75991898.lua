--ラヴァルバル・ドラゴン
-- 效果：
-- 调整＋调整以外的炎属性怪兽1只以上
-- ①：让自己墓地2只「熔岩」怪兽回到卡组，以对方场上1张卡为对象才能发动。那张卡回到持有者手卡。
function c75991898.initial_effect(c)
	-- 为这张同调怪兽添加同调召唤手续：1只任意调整＋1只以上调整以外的炎属性怪兽
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsAttribute,ATTRIBUTE_FIRE),1)
	c:EnableReviveLimit()
	-- ①：让自己墓地2只「熔岩」怪兽回到卡组，以对方场上1张卡为对象才能发动。那张卡回到持有者手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75991898,0))  --"返回手牌"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c75991898.cost)
	e1:SetTarget(c75991898.target)
	e1:SetOperation(c75991898.operation)
	c:RegisterEffect(e1)
end
-- 定义发动代价过滤函数：筛出墓地中可回卡组作为代价的卡（【缺陷】缺少怪兽卡类型判定，详见第20行诊断）
function c75991898.costfilter(c)
	-- 【真实潜在缺陷/YGO264】卡文限定让墓地2只「熔岩」怪兽回到卡组，但此处仅判定 IsSetCard(0x39) 和 IsAbleToDeckAsCost()，缺少 c:IsType(TYPE_MONSTER)。一旦该字段存在或后续扩充「熔岩」魔法·陷阱卡，将会把墓地魔陷卡也误检允许作为回卡组代价；正确写法应改为 return c:IsSetCard(0x39) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeckAsCost()
	return c:IsSetCard(0x39) and c:IsAbleToDeckAsCost()
end
-- 发动代价函数：检查并选择自己墓地2只满足条件的卡，高亮展示后以代价方式洗回卡组
function c75991898.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己墓地是否至少有2张满足 c75991898.costfilter 条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c75991898.costfilter,tp,LOCATION_GRAVE,0,2,nil) end
	-- 向自己发送选择提示信息：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地选择恰好2张满足 c75991898.costfilter 条件的卡放入卡片组 g
	local g=Duel.SelectMatchingCard(tp,c75991898.costfilter,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 向双方高亮显示被选择作为代价的墓地卡片组 g
	Duel.HintSelection(g)
	-- 以代价为原因将选中的2张卡 g 回到原持有者卡组并洗切
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
-- 发动目标函数：确认并选取对方场上1张可返回手卡的卡作为对象，并登记操作信息
function c75991898.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsAbleToHand() end
	-- 发动前检查（chk==0）：确认对方场上是否至少存在1张可返回手卡且可作为对象的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向自己发送选择提示信息：请选择要返回手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从对方场上选择1张可返回手卡的卡作为本效果的对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：预计将对象卡 g 返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 效果处理：若对象卡仍与当前效果关联，则将其返回持有者手卡
function c75991898.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果在发动时指定的对象卡 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果为原因将对象卡 tc 返回原持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
