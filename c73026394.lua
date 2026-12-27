--フュージョン・ガード
-- 效果：
-- 给与伤害的效果发动时才能发动。那个发动和效果无效，从自己融合卡组随机把1只融合怪兽送去墓地。
function c73026394.initial_effect(c)
	-- ①：给与自己或对方伤害的怪兽的效果·魔法·陷阱卡发动时才能发动。那个发动无效，从自己的额外卡组随机把1只融合怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c73026394.condition)
	e1:SetTarget(c73026394.target)
	e1:SetOperation(c73026394.activate)
	c:RegisterEffect(e1)
end
-- ①效果的发动条件：检查连锁ev是否包含给与伤害的操作信息(CATEGORY_DAMAGE)，是否为怪兽效果发动或魔法·陷阱卡的发动(EFFECT_TYPE_ACTIVATE)，且能否被无效
function c73026394.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁ev的操作信息中读取是否包含CATEGORY_DAMAGE（伤害效果）
	local ex=Duel.GetOperationInfo(ev,CATEGORY_DAMAGE)
	-- 综合判断连锁ev包含伤害效果、是怪兽效果或魔陷卡的发动，且可被无效(Duel.IsChainNegatable)
	return ex and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE)) and Duel.IsChainNegatable(ev)
end
-- 筛选额外卡组中可送去墓地的融合怪兽
function c73026394.filter(c)
	return c:IsType(TYPE_FUSION) and c:IsAbleToGrave()
end
-- ①效果的目标检查：确认自己额外卡组存在至少1只可送去墓地的融合怪兽，并设置无效发动与送去墓地的操作信息
function c73026394.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己额外卡组是否存在至少1只满足filter条件的融合怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c73026394.filter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置当前连锁的操作信息：预计使eg对应的连锁发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 设置当前连锁的操作信息：预计从自己额外卡组把1只卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的结算处理：尝试无效连锁ev的发动，然后洗切额外卡组并随机选1只融合怪兽送去墓地（注意第27行存在未检查NegateActivation返回值的真实缺陷）
function c73026394.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷 YGO310】Duel.NegateActivation(ev)返回值被直接丢弃后仍无条件执行后续洗切额外卡组与随机送墓。按官方裁定，无效发动与额外卡组送墓视为同时处理，若该发动因故无法被无效，不应继续执行送墓；应改为if Duel.NegateActivation(ev) then ... end包裹后续处理
	Duel.NegateActivation(ev)
	-- 手动洗切自己的额外卡组（配合后续随机选择融合怪兽送去墓地）
	Duel.ShuffleExtra(tp)
	-- 从自己额外卡组中所有可送墓的融合怪兽里随机选取1只
	local g=Duel.GetMatchingGroup(c73026394.filter,tp,LOCATION_EXTRA,0,nil):RandomSelect(tp,1)
	-- 将随机选中的融合怪兽作为效果送去墓地
	Duel.SendtoGrave(g,REASON_EFFECT)
end
