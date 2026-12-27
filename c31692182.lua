--コアキメイル・フルバリア
-- 效果：
-- 从手卡让1张「核成兽的钢核」回到卡组最上面发动。直到下次的自己回合的准备阶段时，名字带有「核成」的怪兽以外的场上表侧表示存在的效果怪兽的效果无效化。
function c31692182.initial_effect(c)
	-- 记录这张卡的卡文记载了「核成兽的钢核」（36623431）的卡名
	aux.AddCodeList(c,36623431)
	-- 从手卡让1张「核成兽的钢核」回到卡组最上面发动。直到下次的自己回合的准备阶段时，名字带有「核成」的怪兽以外的场上表侧表示存在的效果怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(31692182,0))  --"效果无效"
	-- 【脚本缺陷/YGO402】此处错误设置了CATEGORY_DESTROY（破坏效果分类），但本卡效果及Operation仅施加EFFECT_DISABLE效果无效，完全不涉及任何破坏操作（疑似复制模板残留）。可能导致依赖Category检测破坏效果的卡片或AI误判此效果；应移除CATEGORY_DESTROY（或改为CATEGORY_DISABLE）。
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c31692182.cost)
	e1:SetOperation(c31692182.operation)
	c:RegisterEffect(e1)
end
-- Cost过滤条件：筛选卡号为36623431（「核成兽的钢核」）且可以作为Cost返回卡组的卡
function c31692182.cfilter(c)
	return c:IsCode(36623431) and c:IsAbleToDeckAsCost()
end
-- 发动代价（Cost）：从自己手卡选1张「核成兽的钢核」返回卡组最上面
function c31692182.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价可行性检查：确认自己手卡存在至少1张满足cfilter条件的「核成兽的钢核」
	if chk==0 then return Duel.IsExistingMatchingCard(c31692182.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 向发动玩家tp提示“请选择要返回卡组的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家tp从自己手卡选择1张「核成兽的钢核」
	local g=Duel.SelectMatchingCard(tp,c31692182.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 作为发动代价（REASON_COST），将选中的卡返回持有者卡组最上方（SEQ_DECKTOP）
	Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_COST)
end
-- 效果适用对象过滤：筛选卡类型为效果怪兽（TYPE_EFFECT）且卡名不带有「核成」（0x1d）字段的怪兽
function c31692182.filter(e,c)
	return c:IsType(TYPE_EFFECT) and not c:IsSetCard(0x1d)
end
-- 效果处理：创建并注册一个直到下次自己回合准备阶段为止的全场怪兽效果无效化效果
function c31692182.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 直到下次的自己回合的准备阶段时，名字带有「核成」的怪兽以外的场上表侧表示存在的效果怪兽的效果无效化。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetTarget(c31692182.filter)
	e1:SetCode(EFFECT_DISABLE)
	e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN)
	-- 将创建的全局效果e1注册到决斗中，持续适用直到重置条件满足（下一个自己回合准备阶段）
	Duel.RegisterEffect(e1,tp)
end
