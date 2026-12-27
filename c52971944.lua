--火遁封印式
-- 效果：
-- 1回合1次，可以把自己墓地1只炎属性怪兽从游戏中除外，选择对方墓地1张卡从游戏中除外。
function c52971944.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- 1回合1次，可以把自己墓地1只炎属性怪兽从游戏中除外，选择对方墓地1张卡从游戏中除外。【缺陷/YGO402】效果 e2 未调用 SetCategory(CATEGORY_REMOVE)，虽在 target 中设置了 OperationInfo，但效果自身缺少 CATEGORY_REMOVE 分类元数据，影响依赖 IsHasCategory 的判定（如 AI/过滤）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(52971944,1))  --"除外"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetCost(c52971944.cost)
	e2:SetTarget(c52971944.target)
	e2:SetOperation(c52971944.operation)
	c:RegisterEffect(e2)
end
-- 过滤条件：检查卡片是否为炎属性且可以作为代价除外
function c52971944.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsAbleToRemoveAsCost()
end
-- 发动代价函数：检查并从自己墓地选择1只炎属性怪兽作为代价除外
function c52971944.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只满足条件（炎属性且可作为代价除外）的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c52971944.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己提示「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只炎属性且可作为代价除外的怪兽
	local cg=Duel.SelectMatchingCard(tp,c52971944.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的自己墓地1只炎属性怪兽以表侧表示作为代价除外
	Duel.Remove(cg,POS_FACEUP,REASON_COST)
end
-- 发动目标检查与取对象函数：确认对方墓地有可除外的卡，选择1张作为对象并登记除外操作信息
function c52971944.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	-- 检查对方墓地是否存在至少1张可以成为对象且可除外的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向自己提示「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 选择对方墓地1张可除外的卡作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 登记当前连锁的操作信息：预计将选中的对方墓地1张卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,1-tp,LOCATION_GRAVE)
end
-- 效果处理函数：获取对象卡，若仍与效果关联则将其除外
function c52971944.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的第1张对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象卡以表侧表示作为效果除外；【真实缺陷/YGO402】所属效果 e2 缺少 e2:SetCategory(CATEGORY_REMOVE) 分类声明（尽管 target 已调用 Duel.SetOperationInfo），会导致 Effect.IsHasCategory(CATEGORY_REMOVE) 返回 false，应为 e2 补上 e2:SetCategory(CATEGORY_REMOVE)。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
