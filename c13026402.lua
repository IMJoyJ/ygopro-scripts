--トラップ処理班 Aチーム
-- 效果：
-- 这个效果可以在对方回合使用。对方发动陷阱时，可以把表侧表示的这张卡作祭品，陷阱的发动无效并且破坏。
function c13026402.initial_effect(c)
	-- 这个效果可以在对方回合使用。对方发动陷阱时，可以把表侧表示的这张卡作祭品，陷阱的发动无效并且破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(13026402,0))  --"陷阱无效并破坏"
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_MZONE)
	-- [YGO364 真实脚本缺陷] 诱发即时效果 e1 监听 EVENT_CHAINING 并使陷阱卡的发动无效（Duel.NegateActivation），但未设置 EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL，导致伤害步骤中对方发动陷阱卡时无法连锁发动，违反 OCG 规则（应补充 SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)）
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c13026402.condition)
	e1:SetCost(c13026402.cost)
	e1:SetTarget(c13026402.target)
	e1:SetOperation(c13026402.activate)
	c:RegisterEffect(e1)
end
-- 检查发动条件：自身未处于被战斗破坏状态，且对方发动了可被无效发动的陷阱卡
function c13026402.condition(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and rp==1-tp
		-- 确认当前连锁是陷阱卡的卡的发动（EFFECT_TYPE_ACTIVATE）且该连锁的发动可被无效
		and re:IsActiveType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
end
-- 检查并支付发动代价：将表侧表示的这张卡自身解放
function c13026402.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将这张卡以代价原因解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 登记操作信息：发动无效与（满足条件时）破坏该陷阱卡
function c13026402.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：无效当前连锁陷阱卡的发动
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置操作信息：破坏该陷阱卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果处理：使该陷阱卡的发动无效并破坏
function c13026402.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若成功无效该连锁的发动且对象陷阱卡仍与该连锁相关，则继续执行破坏
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将该陷阱卡以效果原因破坏
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
