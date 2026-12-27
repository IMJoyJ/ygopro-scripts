--エクシーズ・パニッシュ
-- 效果：
-- 1回合1次，自己场上有超量怪兽存在，5星以上的效果怪兽的效果发动时，可以通过丢弃1张手卡，那个效果无效并破坏。
function c99064191.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 1回合1次，自己场上有超量怪兽存在，5星以上的效果怪兽的效果发动时，可以通过丢弃1张手卡，那个效果无效并破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(99064191,0))  --"无效并破坏"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(1)
	e2:SetCondition(c99064191.condition)
	e2:SetCost(c99064191.cost)
	e2:SetTarget(c99064191.target)
	e2:SetOperation(c99064191.activate)
	c:RegisterEffect(e2)
end
-- 定义过滤函数，判断卡c是否为表侧表示的超量怪兽
function c99064191.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_XYZ)
end
-- 效果e2的发动条件检查函数：自己场上有超量怪兽且触发连锁的是5星以上效果怪兽的可被无效效果
function c99064191.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只表侧表示的超量怪兽
	return Duel.IsExistingMatchingCard(c99064191.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查触发连锁的效果re是否为效果怪兽发动的效果、发动者是否为5星以上且该连锁效果可以被无效
		and re:IsActiveType(TYPE_EFFECT) and re:GetHandler():IsLevelAbove(5) and Duel.IsChainDisablable(ev)
end
-- 效果e2的发动代价函数：检查并丢弃1张手卡
function c99064191.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张可被丢弃的卡片
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让己方玩家选择并丢弃1张手卡作为发动代价
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 效果e2的目标判定函数：声明效果无效及（若可破坏且仍关联时）破坏的操作信息
function c99064191.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- [真实缺陷/YGO316] 声明当前连锁将使发动效果的连锁eg无效（CATEGORY_DISABLE）；但效果 e2 注册时完全省略了 SetCategory，未声明 CATEGORY_DISABLE（影响依赖 e:IsHasCategory 的引擎/卡片判定）。正确思路是在 e2 上补充 `e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)`。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 在发动效果的怪兽仍与连锁关联且可被破坏时，声明当前连锁将破坏该怪兽（CATEGORY_DESTROY）
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果e2的处理函数：无效触发连锁的效果并破坏该卡
function c99064191.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使触发连锁ev的效果无效，若成功且发动该效果的卡仍与该连锁关联则进入破坏处理
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- [真实缺陷/YGO402] 以效果原因破坏触发连锁的怪兽eg；但效果 e2 注册时完全省略了 SetCategory，缺少 CATEGORY_DESTROY（影响依赖 e:IsHasCategory 的引擎/卡片判定）。正确思路是在 e2 上补充 `e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)`。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
