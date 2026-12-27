--水遁封印式
-- 效果：
-- 1回合1次，可以把手卡1只水属性怪兽送去墓地，选择对方墓地存在的1张卡从游戏中除外。
function c81443745.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- 1回合1次，可以把手卡1只水属性怪兽送去墓地，选择对方墓地存在的1张卡从游戏中除外。注：e2漏写了SetCategory(CATEGORY_REMOVE)，见第43行缺陷说明。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(81443745,0))  --"除外"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetCost(c81443745.cost)
	e2:SetTarget(c81443745.target)
	e2:SetOperation(c81443745.operation)
	c:RegisterEffect(e2)
end
-- 代价怪兽筛选：属性为水属性且可以作为代价送去墓地。
function c81443745.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsAbleToGraveAsCost()
end
-- 发动代价：检查手卡是否存在符合条件的水属性怪兽，选择1只并作为代价送去墓地。
function c81443745.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1只满足cfilter条件的水属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c81443745.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 向己方玩家发送选择提示信息：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让己方从手卡中选择1只水属性怪兽作为代价。
	local cg=Duel.SelectMatchingCard(tp,c81443745.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 将选中的手卡水属性怪兽作为代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(cg,REASON_COST)
end
-- 发动时检查与对象处理：验证转对象合法性、确认对方墓地至少有1张可除外的卡，选择1张作为对象并登记除外操作信息。
function c81443745.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	-- 检查对方墓地是否至少存在1张可被除外的卡作为对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向己方玩家发送选择提示信息：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从对方墓地选择1张可被除外的卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 设置当前连锁的操作信息：类型为除外（CATEGORY_REMOVE），目标为g，数量为1，控制者为对方，位置为墓地。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,1-tp,LOCATION_GRAVE)
end
-- 效果处理：获取目标卡，若其仍与本效果保持联系则以表侧表示从游戏中除外。
function c81443745.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象卡。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 【脚本缺陷/YGO402】将该对象卡以表侧表示用效果（REASON_EFFECT）除外；但initial_effect中发动型效果e2虽在target调用了SetOperationInfo(0,CATEGORY_REMOVE,...)且此处调用了Duel.Remove，却漏写了e2:SetCategory(CATEGORY_REMOVE)。实际影响是依赖效果分类（Category）判定“包含除外效果”的卡片（如王家长眠之谷、铁壁等或AI/检索逻辑）可能无法正确识别e2为除外效果，应在e2注册前补上e2:SetCategory(CATEGORY_REMOVE)。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
