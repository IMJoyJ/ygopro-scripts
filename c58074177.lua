--覇王白竜オッドアイズ・ウィング・ドラゴン
-- 效果：
-- ←10 【灵摆】 10→
-- ①：1回合1次，自己怪兽和对方怪兽进行战斗的伤害计算前才能发动。那只自己怪兽的攻击力直到那次伤害步骤结束时上升那只对方怪兽的攻击力数值。
-- 【怪兽效果】
-- 暗属性调整＋调整以外的「幻透翼」怪兽1只
-- 这个卡名的①②的怪兽效果1回合只能有1次使用其中任意1个。
-- ①：以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
-- ②：同调召唤的这张卡存在的场合，双方的战斗阶段才能发动。对方场上的5星以上的怪兽全部破坏。
-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c58074177.initial_effect(c)
	c:EnableReviveLimit()
	-- 为灵摆怪兽添加灵摆属性（不自动注册灵摆发动效果；注：本卡为同调灵摆怪兽，通过③效果放置到灵摆区域）。
	aux.EnablePendulumAttribute(c,false)
	-- 定义同调召唤素材：暗属性调整＋调整以外的「幻透翼」怪兽1只（min=1, max=1）。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_DARK),aux.NonTuner(Card.IsSetCard,0xff),1,1)
	-- 【灵摆】①：1回合1次，自己怪兽和对方怪兽进行战斗的伤害计算前才能发动。那只自己怪兽的攻击力直到那次伤害步骤结束时上升那只对方怪兽的攻击力数值（注：脚本第17行误将 Category 设为 CATEGORY_TODECK 而非 CATEGORY_ATKCHANGE，且第75行重置时机存在 PHASE_DAMAGE_CAL 泄漏缺陷）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(58074177,0))
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_CONFIRM)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c58074177.atkcon)
	e1:SetOperation(c58074177.atkop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】这个卡名的①②的怪兽效果1回合只能有1次使用其中任意1个。①：以对方场上1只效果怪兽为对象才能发动。那只怪兽的效果直到回合结束时无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(58074177,1))
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,58074177)
	e2:SetTarget(c58074177.distg)
	e2:SetOperation(c58074177.disop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】这个卡名的①②的怪兽效果1回合只能有1次使用其中任意1个。②：同调召唤的这张卡存在的场合，双方的战斗阶段才能发动。对方场上的5星以上的怪兽全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(58074177,2))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,58074177)
	e3:SetCondition(c58074177.descon)
	e3:SetTarget(c58074177.destg)
	e3:SetOperation(c58074177.desop)
	c:RegisterEffect(e3)
	-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(58074177,3))
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_DESTROYED)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCondition(c58074177.pencon)
	e6:SetTarget(c58074177.pentg)
	e6:SetOperation(c58074177.penop)
	c:RegisterEffect(e6)
end
-- 灵摆①效果发动条件：在伤害计算前确认进行战斗的是自己与对方的表侧表示怪兽，且对方怪兽攻击力大于0。
function c58074177.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前正在进行攻击的怪兽。
	local a=Duel.GetAttacker()
	local d=a:GetBattleTarget()
	if a:IsControler(1-tp) then a,d=d,a end
	return a and a:IsFaceup() and a:IsRelateToBattle()
		and d and d:IsFaceup() and d:IsRelateToBattle()
		and d:GetAttack()>0 and a:GetControler()~=d:GetControler()
end
-- 灵摆①效果处理函数：确认这张卡及双方战斗怪兽仍有效且为表侧表示时，给己方战斗怪兽施加攻击力上升效果。
function c58074177.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前正在进行攻击的怪兽。
	local a=Duel.GetAttacker()
	local d=a:GetBattleTarget()
	if a:IsControler(1-tp) then a,d=d,a end
	if e:GetHandler():IsRelateToEffect(e)
		and a:IsFaceup() and a:IsRelateToBattle()
		and d:IsFaceup() and d:IsRelateToBattle() then
		-- 那只自己怪兽的攻击力直到那次伤害步骤结束时上升那只对方怪兽的攻击力数值（注：第75行重置标志错误地只写了裸 PHASE_DAMAGE_CAL，存在永久泄漏风险）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(d:GetAttack())
		-- 【真实脚本缺陷 / YGO334】本效果在 EVENT_BATTLE_CONFIRM（伤害计算前）时点触发，却只设置了裸 PHASE_DAMAGE_CAL 重置。按 ocgcore/processor.cpp:2926/3055，reset_phase(PHASE_DAMAGE_CAL) 仅在进入伤害计算步骤后触发；若攻击被无效、发生回卷或离场导致未进入伤害计算，攻击力上升效果将永久泄漏。且卡文写明「直到那次伤害步骤结束时」，应改为 RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE（或补充 PHASE_DAMAGE/PHASE_BATTLE/PHASE_END）。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE_CAL)
		a:RegisterEffect(e1)
	end
end
-- 怪兽①效果目标函数：校验转移对象（chkc），确认对方怪兽区存在可无效的表侧表示效果怪兽并选择1只作为对象。
function c58074177.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验（chkc）：确保转移后的对象仍是对方怪兽区中可无效的表侧表示效果怪兽。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and aux.NegateEffectMonsterFilter(chkc) end
	-- 发动条件检查（chk==0）：确认对方怪兽区是否存在至少1只满足 aux.NegateEffectMonsterFilter 的怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向操作者发送选择提示信息：请选择要无效的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让操作者在对方怪兽区域选择1只表侧表示效果怪兽作为对象。
	Duel.SelectTarget(tp,aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 怪兽①效果处理函数：确认对象怪兽仍为表侧表示且与效果有联系时，无效其相关连锁及效果直到回合结束时。
function c58074177.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 使与对象怪兽 tc 相关的正在连锁中的效果无效化（里侧表示时重置）。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽的效果直到回合结束时无效（施加 EFFECT_DISABLE 使怪兽效果无效）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 那只怪兽的效果直到回合结束时无效（施加 EFFECT_DISABLE_EFFECT，并正确附带 RESET_TURN_SET 以在里侧表示时重置）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetValue(RESET_TURN_SET)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
	end
end
-- 怪兽②效果发动条件：检查这张卡是以同调召唤方式出场，且当前处于战斗阶段内。
function c58074177.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
		-- 检查当前阶段是否位于战斗阶段（从 PHASE_BATTLE_START 到 PHASE_BATTLE）。
		and (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE)
end
-- 怪兽②效果过滤函数：检查怪兽是否为表侧表示且等级在5星以上。
function c58074177.desfilter(c)
	return c:IsFaceup() and c:IsLevelAbove(5)
end
-- 怪兽②效果目标函数：获取对方场上全部表侧表示5星以上怪兽，确认至少有1只并设置破坏操作信息。
function c58074177.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方怪兽区域中所有表侧表示5星以上的怪兽。
	local g=Duel.GetMatchingGroup(c58074177.desfilter,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 设置连锁操作信息：预计破坏卡片组 g 中的全部怪兽。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 怪兽②效果处理函数：重新获取对方场上全部表侧表示5星以上怪兽并将其破坏。
function c58074177.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取对方怪兽区域中所有表侧表示5星以上的怪兽。
	local g=Duel.GetMatchingGroup(c58074177.desfilter,tp,0,LOCATION_MZONE,nil)
	if g:GetCount()>0 then
		-- 以效果为原因破坏卡片组 g 中的全部怪兽。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- 怪兽③效果发动条件：确认这张卡被破坏前位于怪兽区域且为表侧表示。
function c58074177.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽③效果目标函数：检查自己的灵摆区域是否至少有1个空位。
function c58074177.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己左右灵摆区域（序号0或1）是否至少有一处可用。
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽③效果处理函数：若这张卡仍与效果有联系，则将其放置到自己的灵摆区域。
function c58074177.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡表侧表示移动到自己的灵摆区域并立刻适用灵摆效果。
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
