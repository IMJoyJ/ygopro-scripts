--機動砦のギア・ゴーレム
-- 效果：
-- 这个效果在主要阶段一才能发动。支付800基本分。本回合这张卡可以对对方进行直接攻击。
function c30190809.initial_effect(c)
	-- 这个效果在主要阶段一才能发动。支付800基本分。本回合这张卡可以对对方进行直接攻击。【缺陷提示】condition 未校验先攻第1回合及无法进入战斗阶段（YGO400）；且官方基础裁定明确此效果1回合只能发动1次，脚本改用 GetEffectCount(EFFECT_DIRECT_ATTACK)==0 替代 SetCountLimit(1) 会导致已有其他直接攻击效果时无法发动，盖放重置后又可重复发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(30190809,0))  --"直接攻击"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c30190809.condition)
	e1:SetCost(c30190809.cost)
	e1:SetOperation(c30190809.operation)
	-- 【真实缺陷 / YGO400】本起动效果仅在 condition 中检查 Duel.GetCurrentPhase()==PHASE_MAIN1，未校验先攻第1回合（非 DUEL_ATTACK_FIRST_TURN）及受 EFFECT_CANNOT_BP 影响无法进入战斗阶段的情况（ocgcore processor.cpp:2083、field.cpp:3671-3675）。按 OCG 裁定，先攻第1回合等无法进战阶时不能发动此纯战阶直接攻击效果支付800LP。正确思路：在 condition 中补充 Duel.IsAbleToEnterBP()（并保留 PHASE_MAIN1 判定）。
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查当前处于主要阶段1且自身尚未持有直接攻击效果。【缺陷】缺少无法进入战斗阶段的校验（YGO400），且未按官方1回合1次裁定使用 SetCountLimit(1)。
function c30190809.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 仅校验当前阶段为主要阶段1且自身 EFFECT_DIRECT_ATTACK 效果数为0。【真实缺陷 / YGO400】漏检 Duel.IsAbleToEnterBP()，导致先攻第1回合或无法进战阶时仍可发动；另用 GetEffectCount 代替 SetCountLimit(1) 与1回合1次裁定不符（若已有装备赋予直接攻击则无法发动，里侧重置后可再次发动）。
	return Duel.GetCurrentPhase()==PHASE_MAIN1 and e:GetHandler():GetEffectCount(EFFECT_DIRECT_ATTACK)==0
end
-- 发动代价函数：检查并支付800基本分。
function c30190809.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己基本分足够支付800点代价。
	if chk==0 then return Duel.CheckLPCost(tp,800) end
	-- 实际支付800基本分作为发动代价。
	Duel.PayLPCost(tp,800)
end
-- 效果处理函数：为自身赋予直到回合结束可直接攻击的单体效果，且标记为不会被效果无效。
function c30190809.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 本回合这张卡可以对对方进行直接攻击。（注：EFFECT_FLAG_CANNOT_DISABLE 符合官方 FAQ 9059 裁定，效果适用后再开技能抽取等无效卡仍可直接攻击。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DIRECT_ATTACK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e:GetHandler():RegisterEffect(e1)
end
