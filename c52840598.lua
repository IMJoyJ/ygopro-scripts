--ブライ・シンクロン
-- 效果：
-- 这张卡作为同调召唤的素材送去墓地的场合，直到这个回合的结束阶段时，这张卡为同调素材的同调怪兽攻击力上升600，效果无效化。
function c52840598.initial_effect(c)
	-- 这张卡作为同调召唤的素材送去墓地的场合，直到这个回合的结束阶段时，这张卡为同调素材的同调怪兽攻击力上升600，效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BE_MATERIAL)
	e1:SetCondition(c52840598.con)
	e1:SetOperation(c52840598.op)
	c:RegisterEffect(e1)
end
-- 检查发动条件：这张卡是否在墓地，且送去墓地的原因是否为同调召唤（作为同调素材送去墓地）
function c52840598.con(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_SYNCHRO
end
-- 不入连锁的诱发适用处理：获取以这张卡为素材的同调怪兽，给其施加直到回合结束阶段的攻击力上升600以及效果无效化效果
function c52840598.op(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sync=c:GetReasonCard()
	-- 直到这个回合的结束阶段时，这张卡为同调素材的同调怪兽攻击力上升600
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(600)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sync:RegisterEffect(e1,true)
	-- 直到这个回合的结束阶段时，这张卡为同调素材的同调怪兽效果无效化（单卡层面无效其永续等效果）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DISABLE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sync:RegisterEffect(e2,true)
	-- 直到这个回合的结束阶段时，这张卡为同调素材的同调怪兽效果无效化（使发动的效果无效）；【缺陷/YGO307】此处缺少 e3:SetValue(RESET_TURN_SET)，怪兽在连锁中变为里侧表示时，由引擎生成的 EFFECT_DISABLE_CHAIN 不会随 RESET_TURN_SET 重置，详见诊断项
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	-- 【真实脚本缺陷/YGO307】e3 设置 EFFECT_DISABLE_EFFECT 但缺少 e3:SetValue(RESET_TURN_SET)。根据 ocgcore processor.cpp（2060-2068、4109-4115 行），发动效果时生成的 EFFECT_DISABLE_CHAIN 其 reset_flag 为 [RESET_CHAIN|]RESET_EVENT|deffect->get_value()，未设 Value 时 get_value() 返回 0；若该同调怪兽发动效果时被连锁盖成里侧表示，其已发动的效果无法正确随 RESET_TURN_SET 解除无效。应在注册前补上 e3:SetValue(RESET_TURN_SET)。
	e3:SetCode(EFFECT_DISABLE_EFFECT)
	e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	sync:RegisterEffect(e3,true)
end
