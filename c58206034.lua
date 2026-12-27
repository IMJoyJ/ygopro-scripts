--漆黒の魔王 LV8
-- 效果：
-- 用「漆黑之魔王 LV6」的效果特殊召唤的场合，这张卡战斗破坏的对方怪兽的效果无效化，并且从游戏中除外。
function c58206034.initial_effect(c)
	-- 用「漆黑之魔王 LV6」的效果特殊召唤的场合，这张卡战斗破坏的对方怪兽的效果无效化。（注意：e1第8行SetRange缺少EFFECT_FLAG_SINGLE_RANGE，引擎会忽略该范围设置）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLED)
	-- 【真实缺陷/YGO332】单卡连续事件效果e1（EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS）设置了SetRange(LOCATION_MZONE)但未设置EFFECT_FLAG_SINGLE_RANGE；ocgcore（effect.cpp:345）仅在带有EFFECT_FLAG_SINGLE_RANGE时才检查单卡效果的in_range，因此该SetRange完全无效，属冗余死代码，建议删除无效的SetRange或按需补上EFFECT_FLAG_SINGLE_RANGE
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c58206034.discon)
	e1:SetOperation(c58206034.disop)
	c:RegisterEffect(e1)
	-- 用「漆黑之魔王 LV6」的效果特殊召唤的场合，这张卡战斗破坏的对方怪兽从游戏中除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_BATTLE_DESTROY_REDIRECT)
	e2:SetCondition(c58206034.discon)
	e2:SetValue(LOCATION_REMOVED)
	c:RegisterEffect(e2)
end
c58206034.lvup={12817939}
c58206034.lvdn={85313220,12817939}
-- 效果适用条件：判断自身是否以LV怪兽效果特殊召唤方式登场（SUMMON_TYPE_SPECIAL+SUMMON_VALUE_LV）
function c58206034.discon(e)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_LV
end
-- 战斗后连续效果处理：定位本次战斗的对方怪兽，若其为被战斗破坏的效果怪兽且自身未被战破，则赋予其单卡效果无效状态
function c58206034.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次战斗中的攻击对象怪兽
	local d=Duel.GetAttackTarget()
	-- 若攻击对象是这张卡自身（即被动挨打），则将目标d切换为本次战斗的攻击方怪兽
	if d==c then d=Duel.GetAttacker() end
	if d and d:IsStatus(STATUS_BATTLE_DESTROYED) and d:IsType(TYPE_EFFECT) and not c:IsStatus(STATUS_BATTLE_DESTROYED) then
		-- 在被战破的对方效果怪兽d上注册单卡EFFECT_DISABLE效果使其效果无效化，直至离开对应状态（RESET_EVENT+0x17a0000）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		d:RegisterEffect(e1)
	end
end
