--ドラゴンの宝珠
-- 效果：
-- 丢弃1张手卡。以1只表侧表示的龙族怪兽作对象的陷阱卡的效果无效并破坏。
function c92408984.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 丢弃1张手卡。以1只表侧表示的龙族怪兽作对象的陷阱卡的效果无效并破坏。［缺陷(YGO347/YGO316/YGO402)：①condition 误用 Duel.IsChainNegatable(ev) 检查发动可否被无效，但结算执行 Duel.NegateEffect(ev)（无效效果），应改为 Duel.IsChainDisablable(ev)；②e2 完全省略了 SetCategory，缺少 CATEGORY_DISABLE（target 顶层无条件声明）与 CATEGORY_DESTROY（operation 执行破坏），应补充 e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)］
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92408984,0))  --"效果无效并破坏"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCondition(c92408984.condition)
	e2:SetCost(c92408984.cost)
	e2:SetTarget(c92408984.target)
	e2:SetOperation(c92408984.operation)
	c:RegisterEffect(e2)
end
-- 龙族怪兽过滤函数：检查卡片是否位于怪兽区、为表侧表示且种族为龙族(RACE_DRAGON)
function c92408984.cfilter(c)
	return c:IsLocation(LOCATION_MZONE) and c:IsFaceup() and c:IsRace(RACE_DRAGON)
end
-- e2的发动条件：连锁效果需具有取对象标志、为陷阱卡的发动且对象中包含至少1只自己/对方场上的表侧表示龙族怪兽，并检查能否无效。［缺陷(YGO347)：末尾误用了 Duel.IsChainNegatable(ev) 而结算执行的是 Duel.NegateEffect(ev)，应改用 Duel.IsChainDisablable(ev)］
function c92408984.condition(e,tp,eg,ep,ev,re,r,rp)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return end
	if not re:IsHasType(EFFECT_TYPE_ACTIVATE) or not re:IsActiveType(TYPE_TRAP) then return false end
	-- 获取连锁ev的所有取对象卡片组(CHAININFO_TARGET_CARDS)
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	if not tg or not tg:IsExists(c92408984.cfilter,1,nil) then return false end
	-- 检查连锁ev的发动是否可被无效。［缺陷(YGO347)：与卡文“陷阱卡的效果无效”及 operation 中实际调用的 Duel.NegateEffect(ev)（检查 EFFECT_CANNOT_DISEFFECT）不匹配！这会导致面对“发动不能被无效但效果可被无效”的卡时无法误判发动，或面对“效果不能被无效但发动可被无效”的卡时错误发动却无法无效，应改用 Duel.IsChainDisablable(ev)］
	return Duel.IsChainNegatable(ev)
end
-- e2的发动代价函数：检查手卡是否有除自身以外可丢弃的卡，并丢弃1张手卡作为代价
function c92408984.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件(chk==0)：自己手卡中是否存在除本卡(e:GetHandler())以外可以丢弃的卡片
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 从自己手卡选择1张可丢弃的卡片，以代价和丢弃原因(REASON_COST+REASON_DISCARD)丢弃
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- e2的目标与操作信息函数：无条件可发动，声明无效分类；若对方陷阱卡仍在场上则建立效果联系并声明破坏分类。［缺陷(YGO316)：顶层无条件声明了 CATEGORY_DISABLE 但 e2 省略了 SetCategory］
function c92408984.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：声明将无效对方发动的连锁卡(eg)的效果(CATEGORY_DISABLE)。［缺陷(YGO316)：此处顶层无条件声明了 CATEGORY_DISABLE，但 e2 初始化时完全省略了 SetCategory，应补充 e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)］
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if eg:GetFirst():IsLocation(LOCATION_ONFIELD) then
		eg:GetFirst():CreateEffectRelation(e)
		-- 设置当前连锁的操作信息：当对方陷阱卡在场上时，声明将破坏该卡(eg)(CATEGORY_DESTROY)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- e2的效果处理：无效连锁ev的效果，若该陷阱卡仍与自身连锁相关则将其破坏。［缺陷(YGO402)：e2 未设置 CATEGORY_DESTROY］
function c92408984.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 执行无效连锁ev的效果(Duel.NegateEffect)，并确认发动效果的卡片是否仍与连锁ev保持联系(IsRelateToEffect)
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因(REASON_EFFECT)破坏连锁ev对应的陷阱卡(eg)。［缺陷(YGO402)：e2 完全省略了 SetCategory，缺少 CATEGORY_DESTROY，应补充 e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)］
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
