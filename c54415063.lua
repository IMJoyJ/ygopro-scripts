--ハーピィ・レディ3
-- 效果：
-- 这张卡的卡名当作「鹰身女郎」使用。和这张卡发生战斗的对方怪兽，此怪兽在对方的2个回合内攻击宣言不能。
function c54415063.initial_effect(c)
	-- 和这张卡发生战斗的对方怪兽，此怪兽在对方的2个回合内攻击宣言不能。（注：卡名当作「鹰身女郎」使用的规则效果由数据库/同名卡处理，脚本未写EFFECT_CHANGE_CODE）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLED)
	-- 【真实写法瑕疵/YGO332】单卡连续事件效果e1(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)设置了SetRange(LOCATION_MZONE)但未设置EFFECT_FLAG_SINGLE_RANGE。据ocgcore源码(effect.cpp:64-68)，无EFFECT_FLAG_SINGLE_RANGE时引擎不会检查SetRange，此行属无效冗余代码，应删去。
	e1:SetRange(LOCATION_MZONE)
	e1:SetOperation(c54415063.operation)
	c:RegisterEffect(e1)
end
-- EVENT_BATTLED回调：获取与自身进行战斗的对方怪兽bc，为其施加2个自己回合内不能攻击宣言的单卡效果
function c54415063.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if not bc then return end
	-- 此怪兽在对方的2个回合内攻击宣言不能。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,2)
	bc:RegisterEffect(e1)
end
