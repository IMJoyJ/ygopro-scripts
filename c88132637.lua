--ツインヘッド・ケルベロス
-- 效果：
-- 自己的场上有这张卡以外的其他恶魔族怪兽表侧表示存在的场合，这张卡战斗破坏的反转效果怪兽的效果无效化。
function c88132637.initial_effect(c)
	-- 自己的场上有这张卡以外的其他恶魔族怪兽表侧表示存在的场合，这张卡战斗破坏的反转效果怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLED)
	-- 【真实缺陷 / YGO332】单卡连续事件效果（EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS）设置了SetRange(LOCATION_MZONE)，但未设置EFFECT_FLAG_SINGLE_RANGE。经核实ocgcore/effect.cpp，引擎对EFFECT_TYPE_SINGLE仅在存在EFFECT_FLAG_SINGLE_RANGE时才检查in_range，因此本行SetRange完全被引擎忽略，属于无效死代码。建议直接删除此行（若确需限制仅在怪兽区生效则须配合EFFECT_FLAG_SINGLE_RANGE）。
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c88132637.discon)
	e1:SetOperation(c88132637.disop)
	c:RegisterEffect(e1)
end
-- 过滤辅助函数：判定怪兽是否为表侧表示的恶魔族怪兽。
function c88132637.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_FIEND)
end
-- 无效化效果的Condition回调：检查自己场上除这张卡自身外是否存在其他表侧表示的恶魔族怪兽。
function c88132637.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 在自己怪兽区域中排除自身（e:GetHandler()），判断是否存在至少1只满足filter条件的恶魔族怪兽。
	return Duel.IsExistingMatchingCard(c88132637.filter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
-- 无效化效果的Operation回调：获取与这张卡战斗的对象怪兽bc，若其被战斗破坏确定且为反转效果怪兽，则赋予EFFECT_DISABLE和EFFECT_DISABLE_EFFECT使其效果无效化。
function c88132637.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if bc and bc:IsStatus(STATUS_BATTLE_DESTROYED) and bc:IsType(TYPE_FLIP) then
		-- 将被这张卡战斗破坏的反转效果怪兽的效果无效化（赋予EFFECT_DISABLE，离场即重置）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e1)
		-- 将被这张卡战斗破坏的反转效果怪兽的效果无效化（赋予EFFECT_DISABLE_EFFECT，确保在墓地或离场后该反转效果仍保持无效）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e2)
	end
end
