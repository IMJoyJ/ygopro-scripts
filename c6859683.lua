--成功確率0％
-- 效果：
-- 从对方额外卡组随机选择2张融合怪兽送去墓地。
function c6859683.initial_effect(c)
	-- 从对方额外卡组随机选择2张融合怪兽送去墓地。（【真实脚本缺陷 / YGO402】e1:SetCategory(CATEGORY_REMOVE) 不仅漏写了 CATEGORY_TOGRAVE，还误写成了 CATEGORY_REMOVE（除外），与卡文及实际调用 Duel.SendtoGrave 完全矛盾，应改为 e1:SetCategory(CATEGORY_TOGRAVE)。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c6859683.target)
	e1:SetOperation(c6859683.operation)
	c:RegisterEffect(e1)
end
-- 发动检查过滤函数：因为对方额外卡组里侧卡信息不可公开确认，按规则只要是里侧表示的卡或表侧融合怪兽且能送去墓地即计入候选
function c6859683.filter(c)
	return (c:IsFacedown() or c:IsType(TYPE_FUSION)) and c:IsAbleToGrave()
end
-- 发动校验函数：获取对方额外卡组所有卡，检查其中满足 filter 的卡是否至少有2张（且未声明 CATEGORY_TOGRAVE 的 SetOperationInfo）
function c6859683.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方（1-tp）额外卡组中的全部卡片组
	local g=Duel.GetFieldGroup(tp,0,LOCATION_EXTRA)
	if chk==0 then return g:FilterCount(c6859683.filter,nil)>=2 end
end
-- 效果处理函数：筛选对方额外卡组中的融合怪兽，若至少有2张则随机选择2张送去墓地
function c6859683.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方额外卡组中全部融合怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(Card.IsType,1-tp,LOCATION_EXTRA,0,nil,TYPE_FUSION)
	if g:GetCount()<2 then return end
	local rg=g:RandomSelect(tp,2)
	-- 【真实脚本缺陷 / YGO402】以效果原因（REASON_EFFECT）将随机选择的2张融合怪兽送去墓地；但效果 e1 的 SetCategory 误写为 CATEGORY_REMOVE（除外），完全漏写了 CATEGORY_TOGRAVE。影响：依赖 IsHasCategory 检测“送去墓地”或“除外”效果的规则判定/AI 都会得出错误结论。正确做法：将 e1:SetCategory(CATEGORY_REMOVE) 修正为 e1:SetCategory(CATEGORY_TOGRAVE)。
	Duel.SendtoGrave(rg,REASON_EFFECT)
end
