--ハーピィ・レディ2
-- 效果：
-- 这张卡的卡名当作「鹰身女郎」使用。这只怪兽战斗破坏的反转效果怪兽的效果无效化。
function c27927359.initial_effect(c)
	-- 这只怪兽战斗破坏的反转效果怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLED)
	-- 【真实脚本缺陷/YGO332】单卡连续事件效果 `e1`（EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS）设置了 `SetRange(LOCATION_MZONE)` 但未设置 `EFFECT_FLAG_SINGLE_RANGE`。据 `ocgcore/effect.cpp:345`，仅当同时具有 `EFFECT_FLAG_SINGLE_RANGE` 时引擎才会调用 `in_range(phandler)` 校验范围，因此本行 `SetRange` 完全无效、不会被引擎检查。若无特殊范围限制需求，应删除此行无效的 `SetRange`。
	e1:SetRange(LOCATION_MZONE)
	e1:SetOperation(c27927359.operation)
	c:RegisterEffect(e1)
end
-- 伤害计算后处理函数：若本卡战斗破坏的怪兽是反转效果怪兽，则对其施加效果无效状态
function c27927359.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if bc and bc:IsStatus(STATUS_BATTLE_DESTROYED) and bc:IsType(TYPE_FLIP) then
		-- 这只怪兽战斗破坏的反转效果怪兽的效果无效化。（施加EFFECT_DISABLE使怪兽本体效果无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e1)
		-- 这只怪兽战斗破坏的反转效果怪兽的效果无效化。（施加EFFECT_DISABLE_EFFECT使该卡已发动或后续发动的效果无效，离场后仍维持至重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e2)
	end
end
