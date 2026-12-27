--エレキャッスル
-- 效果：
-- 只要这张卡在场上存在，向名字带有「电气」的怪兽攻击的怪兽的攻击力在那次伤害计算后下降1000。
function c58924378.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 只要这张卡在场上存在，向名字带有「电气」的怪兽攻击的怪兽的攻击力在那次伤害计算后下降1000。（伤害计算后为攻击怪兽施加标记效果；注意 atkop 第38行 RegisterFlagEffect 漏写 RESET_EVENT+ 前缀，属真实脚本缺陷，详见第38行注释）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLED)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCondition(c58924378.atkcon)
	e2:SetOperation(c58924378.atkop)
	c:RegisterEffect(e2)
	-- 只要这张卡在场上存在，向名字带有「电气」的怪兽攻击的怪兽的攻击力在那次伤害计算后下降1000。（场地永续效果，对带有与当前电气城堡场ID匹配标记的怪兽攻击力下降1000）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_FZONE)
	e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e3:SetTarget(c58924378.target)
	e3:SetValue(-1000)
	c:RegisterEffect(e3)
end
-- 目标过滤函数：获取场地卡当前的 FieldID，判定怪兽是否带有本卡的 58924378 标识效果且其 Label 与当前 FieldID 一致（确保只在当前这张电气城堡在场时适用）
function c58924378.target(e,c)
	local fid=e:GetHandler():GetFieldID()
	return c:GetFlagEffect(58924378)~=0 and c:GetFlagEffectLabel(58924378)==fid
end
-- 触发条件函数：在伤害计算后取得攻击怪兽与被攻击怪兽，确认存在被攻击怪兽、其字段包含「电气」（0xe），且攻击怪兽当前尚未受到本卡的减攻适用
function c58924378.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗进行攻击的怪兽
	local a=Duel.GetAttacker()
	-- 获取此次战斗中被攻击的怪兽（若为直接攻击则为 nil）
	local d=Duel.GetAttackTarget()
	return d and d:IsSetCard(0xe) and not c58924378.target(e,a)
end
-- 处理函数：取得攻击怪兽和场地卡当前的 FieldID，为攻击怪兽注册本卡的标识效果（注意第38行漏写 RESET_EVENT+ 前缀，属真实脚本缺陷）
function c58924378.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取此次战斗进行攻击的怪兽
	local a=Duel.GetAttacker()
	local fid=e:GetHandler():GetFieldID()
	-- [真实缺陷/YGO102] RegisterFlagEffect 传入了事件重置子常量 RESETS_STANDARD，但缺少 RESET_EVENT+ 前缀；据 ocgcore effect.h 与 effect.cpp:633-634，RESETS_STANDARD 不含 RESET_EVENT(0x1000)，且 libcard.cpp:1968 不会自动补齐，导致 effect::reset(level, RESET_EVENT) 恒返回 FALSE，该标记在怪兽离场、回手、入墓或盖放后均不会重置，只要本卡仍在场上（FieldID 未变），该怪兽再次登场仍会错误下降 1000 攻击力。应改为 RESET_EVENT+RESETS_STANDARD
	a:RegisterFlagEffect(58924378,RESETS_STANDARD,0,1,fid)
end
