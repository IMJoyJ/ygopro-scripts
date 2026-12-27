--魔導人形の夜
-- 效果：
-- 自己墓地没有怪兽存在的场合才能发动。效果怪兽的效果的发动无效。自己场上有「魔偶甜点·布丁公主」存在的场合，再让对方手卡随机1张回到卡组。
function c79759367.initial_effect(c)
	-- 自己墓地没有怪兽存在的场合才能发动。效果怪兽的效果的发动无效。自己场上有「魔偶甜点·布丁公主」存在的场合，再让对方手卡随机1张回到卡组。【脚本缺陷】e1 的 SetCategory 仅写了 CATEGORY_NEGATE，漏写追加回卡组处理对应的 CATEGORY_TODECK。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c79759367.condition)
	e1:SetTarget(c79759367.target)
	e1:SetOperation(c79759367.activate)
	c:RegisterEffect(e1)
end
-- 发动条件：检查当前连锁为怪兽效果的发动、该发动可被无效，且自己墓地不存在怪兽卡。
function c79759367.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前连锁为怪兽效果的发动且可以被无效。
	return re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
		-- 确认自己墓地没有任何怪兽卡存在。
		and not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_MONSTER)
end
-- 发动检查与信息登记：无需额外发动前校验，登记使连锁发动无效的操作信息。
function c79759367.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎登记使对象连锁发动无效（CATEGORY_NEGATE）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 筛选函数：判断卡片是否为表侧表示的「魔偶甜点·布丁公主」（74641045）。
function c79759367.cfilter(c)
	return c:IsFaceup() and c:IsCode(74641045)
end
-- 效果结算：使怪兽效果的发动无效；若无效成功、自己场上有表侧表示的「魔偶甜点·布丁公主」且对方有手卡，则从对方手卡随机选1张回到卡组洗切。
function c79759367.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效该连锁的发动；仅当无效成功且自己场上存在表侧表示的「魔偶甜点·布丁公主」时才继续执行追加处理。
	if Duel.NegateActivation(ev) and Duel.IsExistingMatchingCard(c79759367.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 确认对方当前至少有1张手卡可供随机返回卡组。
		and Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 then
		-- 从对方手卡中随机选取1张卡组成卡片组g。
		local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND):RandomSelect(tp,1)
		-- 以效果原因将随机选中的对方手卡加入持有者卡组并洗切。【脚本缺陷 YGO402】发动型效果 e1 的 SetCategory 仅包含 CATEGORY_NEGATE，漏写了 CATEGORY_TODECK，会导致依赖效果分类判定的卡片漏判其回卡组效果；应改为 e1:SetCategory(CATEGORY_NEGATE+CATEGORY_TODECK)。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
