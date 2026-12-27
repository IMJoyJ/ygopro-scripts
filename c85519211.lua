--岩盤爆破
-- 效果：
-- 自己场上表侧表示存在的「地雷石人」每有1只，给与对方基本分1000分的伤害。之后自己场上表侧表示存在的「地雷石人」全部破坏。
function c85519211.initial_effect(c)
	-- 自己场上表侧表示存在的「地雷石人」每有1只，给与对方基本分1000分的伤害。之后自己场上表侧表示存在的「地雷石人」全部破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c85519211.target)
	e1:SetOperation(c85519211.activate)
	c:RegisterEffect(e1)
end
-- 过滤条件：表侧表示且卡号为「地雷石人」（76321376）的怪兽。
function c85519211.filter(c)
	return c:IsFaceup() and c:IsCode(76321376)
end
-- 定义发动检查与操作信息：检查自己场上是否有表侧「地雷石人」，并登记破坏与伤害两项操作信息。
function c85519211.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只表侧表示的「地雷石人」。
	if chk==0 then return Duel.IsExistingMatchingCard(c85519211.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 获取自己怪兽区所有表侧表示的「地雷石人」怪兽组。
	local g=Duel.GetMatchingGroup(c85519211.filter,tp,LOCATION_MZONE,0,nil)
	-- 登记将这些「地雷石人」破坏的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 登记给与对方基本分（数量×1000）伤害的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,g:GetCount()*1000)
end
-- 效果处理：获取自己场上表侧「地雷石人」，按其数量×1000给与对方伤害，若实际造成伤害则中断效果后将其全部破坏。
function c85519211.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取处理时自己怪兽区所有表侧表示的「地雷石人」怪兽组。
	local g=Duel.GetMatchingGroup(c85519211.filter,tp,LOCATION_MZONE,0,nil)
	-- 按「地雷石人」数量×1000给与对方效果伤害；若实际伤害为0（如伤害被无效或转为回复等）则终止处理，不执行后续破坏。
	if Duel.Damage(1-tp,g:GetCount()*1000,REASON_EFFECT)==0 then return end
	-- 中断当前效果处理，使随后的破坏与前面的伤害视为不同时处理。
	Duel.BreakEffect()
	-- 【真实缺陷 / YGO402】效果处理实际调用了 Duel.Destroy(g,REASON_EFFECT)，且 target 中也登记了 CATEGORY_DESTROY 的 OperationInfo，但第 6 行 SetCategory 仅设置了 CATEGORY_DAMAGE，漏写了 CATEGORY_DESTROY。应改为 e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_DESTROY)，否则依赖 Effect.IsHasCategory(CATEGORY_DESTROY) 的效果判定或 AI/脚本逻辑无法识别该卡包含破坏效果。
	Duel.Destroy(g,REASON_EFFECT)
end
