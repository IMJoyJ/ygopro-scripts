--幻影の騎士－ミラージュ・ナイト－
-- 效果：
-- 这张卡不能通常召唤，用「黑炎之骑士」的效果才能特殊召唤。
-- ①：这张卡的攻击力只在和对方怪兽进行战斗的伤害计算时上升那只对方怪兽的原本攻击力数值。
-- ②：这张卡进行战斗的回合的结束阶段发动。这张卡除外。
function c49217579.initial_effect(c)
	c:EnableReviveLimit()
	-- ①：这张卡的攻击力只在和对方怪兽进行战斗的伤害计算时上升那只对方怪兽的原本攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c49217579.atkcon)
	e1:SetValue(c49217579.atkval)
	c:RegisterEffect(e1)
	-- ②：这张卡进行战斗的回合的结束阶段发动。这张卡除外。【真实脚本缺陷 YGO402】e2 为强制诱发效果（EFFECT_TYPE_TRIGGER_F）且 Operation 第42行调用了 Duel.Remove，但未调用 e2:SetCategory(CATEGORY_REMOVE) 也未设置 target 登记操作信息；应补充 e2:SetCategory(CATEGORY_REMOVE) 及相应的 SetOperationInfo。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c49217579.rmcon)
	e2:SetOperation(c49217579.rmop)
	c:RegisterEffect(e2)
	-- 这张卡不能通常召唤，用「黑炎之骑士」的效果才能特殊召唤（配合 EnableReviveLimit 与恒返回 false 的特殊召唤条件限制）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 将特殊召唤条件限制值设为 aux.FALSE，表示除了无视召唤条件的特定效果（即「黑炎之骑士」的效果）外不能以任何方式特殊召唤。
	e3:SetValue(aux.FALSE)
	c:RegisterEffect(e3)
end
-- ①效果的适用条件函数：当前处于伤害计算时（PHASE_DAMAGE_CAL）且这张卡存在战斗对象。
function c49217579.atkcon(e)
	-- 检查当前阶段是否为伤害计算时，并且获取到了与自身进行战斗的对方怪兽。
	return Duel.GetCurrentPhase()==PHASE_DAMAGE_CAL and e:GetHandler():GetBattleTarget()
end
-- ①效果的攻击力增加值计算函数：返回与这张卡战斗的对方怪兽的原本攻击力。
function c49217579.atkval(e,c)
	return e:GetHandler():GetBattleTarget():GetBaseAttack()
end
-- ②效果的发动条件函数：检查这张卡本回合是否进行过战斗（GetBattledGroupCount>0）。
function c49217579.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetBattledGroupCount()>0
end
-- ②效果的处理函数：若这张卡仍与效果关联，则将其以表侧表示除外。【真实脚本缺陷 YGO402】e2 未设置 CATEGORY_REMOVE 分类及操作信息，建议补全 e2:SetCategory(CATEGORY_REMOVE) 并在 target 中声明 SetOperationInfo。
function c49217579.rmop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡以表侧表示通过效果除外。【真实脚本缺陷 YGO402】发动型效果 e2 的 Operation 调用了 Duel.Remove，但未调用 SetCategory（缺少 CATEGORY_REMOVE）；这会导致依赖效果分类检测的效果无法识别 e2 为除外效果，应为 e2 补上 SetCategory(CATEGORY_REMOVE) 及 SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)。
		Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
	end
end
