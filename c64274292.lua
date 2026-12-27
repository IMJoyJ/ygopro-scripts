--メテオ・レイン
-- 效果：
-- 这个回合自己怪兽攻击守备表示的怪兽时，若攻击力超过那个守备力，给与对方那个数值的战斗伤害。
function c64274292.initial_effect(c)
	-- 这个回合自己怪兽攻击守备表示的怪兽时，若攻击力超过那个守备力，给与对方那个数值的战斗伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c64274292.condition)
	e1:SetOperation(c64274292.activate)
	-- [YGO400 真实缺陷] 本卡为通常陷阱，仅施加本回合战阶相关的贯穿伤害临时效果；但 condition 仅检查了 Duel.GetTurnPlayer()==tp，未检测当前阶段及能否进入战斗阶段，导致违反 OCG 裁定在主要阶段2、结束阶段、先攻第1回合及跳过战阶的回合仍可空发。建议在条件中改用或补充 aux.bpcon（同时覆盖主要阶段1与战斗阶段并屏蔽不可进战阶回合）。
	c:RegisterEffect(e1)
end
-- 卡片发动条件函数：仅判定当前是否为自己的回合（存在缺陷：漏检了阶段及能否进入战斗阶段）
function c64274292.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己（缺陷：未检查主要阶段1/战斗阶段及能否进入战斗阶段，见第10行诊断）
	return Duel.GetTurnPlayer()==tp
end
-- 卡片效果处理函数：注册一个持续到回合结束时的全场玩家效果，赋予自己怪兽贯穿伤害能力
function c64274292.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合自己怪兽攻击守备表示的怪兽时，若攻击力超过那个守备力，给与对方那个数值的战斗伤害。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_PIERCE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册该贯穿伤害效果，持续至回合结束
	Duel.RegisterEffect(e1,tp)
end
