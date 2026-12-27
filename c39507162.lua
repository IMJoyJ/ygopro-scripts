--ブレイドナイト
-- 效果：
-- ①：只要自己手卡是1张以下，这张卡的攻击力上升400。
-- ②：自己场上没有这张卡以外的怪兽存在的场合，这张卡战斗破坏的反转怪兽的效果无效化。
function c39507162.initial_effect(c)
	-- 对应效果原文：「①：只要自己手卡是1张以下，这张卡的攻击力上升400。」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(400)
	e1:SetCondition(c39507162.atkcon)
	c:RegisterEffect(e1)
	-- 对应效果原文：「②：自己场上没有这张卡以外的怪兽存在的场合，这张卡战斗破坏的反转怪兽的效果无效化。」（通过伤害计算后EVENT_BATTLED的不入连锁单卡永续/连续事件效果实现）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLED)
	-- 【真实脚本缺陷 / YGO332】e2 的类型为 EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS，未设置 EFFECT_FLAG_SINGLE_RANGE 却调用了 e2:SetRange(LOCATION_MZONE)。经核查 ocgcore 源码（effect.cpp），引擎仅在带有 EFFECT_FLAG_SINGLE_RANGE 标志时才会对单卡效果检查 in_range(phandler)，因此此处的 SetRange 属于完全无效的死代码。若无特殊范围限制需求应删除此行；若意图明确限定场上生效则应补充 EFFECT_FLAG_SINGLE_RANGE（但需留意伤害计算后自身若被战破时的位置判定）。
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c39507162.discon)
	e2:SetOperation(c39507162.disop)
	c:RegisterEffect(e2)
end
-- ①效果的适用条件函数：检查自己当前手卡数量是否小于等于1张。
function c39507162.atkcon(e)
	-- 获取这张卡控制者（e:GetHandlerPlayer()）的手卡（LOCATION_HAND, 0）数量并判断是否<=1。
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_HAND,0)<=1
end
-- ②效果的适用条件函数：检查自己怪兽区域中是否存在除这张卡以外的怪兽，不存在时返回true。
function c39507162.discon(e)
	-- 判断自己怪兽区域（LOCATION_MZONE, 0）除这张卡自身外是否不存在任何怪兽。
	return not Duel.IsExistingMatchingCard(nil,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,e:GetHandler())
end
-- ②效果的处理函数：获取与这张卡战斗的怪兽bc，若其已确定被战斗破坏（STATUS_BATTLE_DESTROYED）且属于反转怪兽（TYPE_FLIP），则对其赋予EFFECT_DISABLE与EFFECT_DISABLE_EFFECT（使用RESET_EVENT+0x17a0000，确保送去墓地后仍维持无效状态）。
function c39507162.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if bc and bc:IsStatus(STATUS_BATTLE_DESTROYED) and bc:IsType(TYPE_FLIP) then
		-- 对应效果原文：「（这张卡战斗破坏的反转怪兽的）效果无效化。」（通过EFFECT_DISABLE无效化该反转怪兽的怪兽效果，RESET_EVENT+0x17a0000不含RESET_TOGRAVE使其入墓后仍有效）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e1)
		-- 对应效果原文：「（这张卡战斗破坏的反转怪兽的）效果无效化。」（通过EFFECT_DISABLE_EFFECT无效化该反转怪兽的发动效果，RESET_EVENT+0x17a0000使其在墓地处理时依然被无效）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e2)
	end
end
