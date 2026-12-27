--ライトレイ ギア・フリード
-- 效果：
-- 这张卡不能通常召唤。自己墓地的光属性怪兽是5种类以上的场合才能特殊召唤。自己场上表侧表示存在的怪兽只有战士族的场合，可以把自己墓地1只战士族怪兽从游戏中除外，魔法·陷阱卡的发动无效并破坏。这个效果1回合只能使用1次。
function c4722253.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。自己墓地的光属性怪兽是5种类以上的场合才能特殊召唤。（注册手卡特殊召唤手续效果e1）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c4722253.spcon)
	c:RegisterEffect(e1)
	-- 这张卡不能通常召唤。（注册不可复制且不会被无效的特殊召唤条件限制e2，配合EnableReviveLimit使其只能通过e1手续特殊召唤）
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e2)
	-- 自己场上表侧表示存在的怪兽只有战士族的场合，可以把自己墓地1只战士族怪兽从游戏中除外，魔法·陷阱卡的发动无效并破坏。这个效果1回合只能使用1次。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(4722253,0))  --"破坏"
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCode(EVENT_CHAINING)
	e3:SetCondition(c4722253.negcon)
	e3:SetCost(c4722253.negcost)
	e3:SetTarget(c4722253.negtg)
	e3:SetOperation(c4722253.negop)
	c:RegisterEffect(e3)
end
-- e1特殊召唤手续条件函数：检查自己怪兽区是否有空位，且自己墓地中光属性怪兽的种类数（不同卡名数）是否达到5种以上。
function c4722253.spcon(e,c)
	if c==nil then return true end
	-- 检查本卡控制者的怪兽区域是否至少有1个可用空位。
	if Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)<=0 then return false end
	-- 获取本卡控制者墓地中所有光属性怪兽组成卡片组g。
	local g=Duel.GetMatchingGroup(Card.IsAttribute,c:GetControler(),LOCATION_GRAVE,0,nil,ATTRIBUTE_LIGHT)
	local ct=g:GetClassCount(Card.GetCode)
	return ct>4
end
-- 辅助过滤函数：筛选场上表侧表示且不是战士族的怪兽（用于确认自己场上是否存在非战士族怪兽）。
function c4722253.cfilter(c)
	return c:IsFaceup() and not c:IsRace(RACE_WARRIOR)
end
-- e3发动条件函数：确认本卡未被战斗破坏、对方连锁发动的是魔法·陷阱卡（EFFECT_TYPE_ACTIVATE）、该连锁可被无效，且自己场上不存在表侧表示的非战士族怪兽。
function c4722253.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查本卡未处于战破确定状态、触发效果属于魔陷发动（EFFECT_TYPE_ACTIVATE）且该连锁发动可以被无效。
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
		-- 检查自己场上不存在表侧表示的非战士族怪兽。
		and not Duel.IsExistingMatchingCard(c4722253.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- e3代价筛选函数：筛选战士族且可被除外的怪兽。[真实缺陷/YGO352] 此函数专用于REASON_COST除外代价，应使用IsAbleToRemoveAsCost而非IsAbleToRemove。
function c4722253.cfilter2(c)
	-- 检查卡片为战士族且可被除外。[真实缺陷/YGO352] 对应negcost中的Duel.Remove(g,POS_FACEUP,REASON_COST)，使用了非代价谓词IsAbleToRemove()；当受“不能作为代价除外”限制影响时可能误判可支付代价，应改用c:IsAbleToRemoveAsCost()。
	return c:IsRace(RACE_WARRIOR) and c:IsAbleToRemove()
end
-- e3代价支付函数：从自己墓地选择1只符合条件的战士族怪兽并表侧除外作为发动代价。
function c4722253.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己墓地中是否至少存在1只满足cfilter2条件的战士族怪兽可除外作为代价。
	if chk==0 then return Duel.IsExistingMatchingCard(c4722253.cfilter2,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动者tp发送提示，要求选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动者tp从自己墓地中手动选择1只满足cfilter2条件的战士族怪兽。
	local g=Duel.SelectMatchingCard(tp,c4722253.cfilter2,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将所选怪兽表侧表示除外，原因为REASON_COST（发动代价）。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- e3目标设定函数：设置连锁无效操作信息；若对方发动的魔陷卡可被破坏且仍与效果相关联，同时设置破坏操作信息。
function c4722253.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：无效连锁对象eg的发动（CATEGORY_NEGATE）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置当前连锁的操作信息：破坏对象eg（CATEGORY_DESTROY）。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 辅助过滤函数：筛选表侧表示且为战士族的怪兽（用于在效果处理时确认自己场上至少有1只战士族怪兽）。
function c4722253.cfilter3(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR)
end
-- e3效果处理函数：处理时再次确认自己场上表侧表示怪兽只有战士族（无非战士族且至少有1只战士族），满足则无效并破坏该魔陷卡。
function c4722253.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在表侧表示的非战士族怪兽。
	if Duel.IsExistingMatchingCard(c4722253.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 或检查自己场上是否不存在任何表侧表示的战士族怪兽；满足其一则不执行后续无效与破坏。
		or not Duel.IsExistingMatchingCard(c4722253.cfilter3,tp,LOCATION_MZONE,0,1,nil) then return end
	-- 使连锁ev的发动无效，若成功且对方发动的魔陷卡仍与效果相关联则进入破坏分支。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果破坏对象卡片组eg。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
