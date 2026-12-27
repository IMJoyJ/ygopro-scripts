--ニードル・ギルマン
-- 效果：
-- ①：只要这张卡在怪兽区域存在，自己场上的鱼族·海龙族·水族怪兽的攻击力上升400。
-- 【诊断核实·静态误报/可读性问题】YGO251 提示缺少 RACE_FISH、RACE_SEASERPENT、RACE_AQUA 常量，但经核实 ocgcore/common.h 中 RACE_AQUA=0x40、RACE_FISH=0x20000、RACE_SEASERPENT=0x40000，脚本第15行直接使用了按位或后的十六进制掩码 0x60040，功能上完全等价正确，仅建议改写为具名常量以提升可读性
function c42463414.initial_effect(c)
	-- ①：只要这张卡在怪兽区域存在，自己场上的鱼族·海龙族·水族怪兽的攻击力上升400。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c42463414.atktg)
	e1:SetValue(400)
	c:RegisterEffect(e1)
end
-- 判断受影响的怪兽是否属于鱼族·海龙族·水族（掩码 0x60040 = RACE_FISH(0x20000) | RACE_SEASERPENT(0x40000) | RACE_AQUA(0x40)）
function c42463414.atktg(e,c)
	return c:IsRace(0x60040)
end
