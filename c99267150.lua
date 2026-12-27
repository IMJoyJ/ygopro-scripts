--F・G・D
-- 效果：
-- 龙族怪兽×5
-- 这张卡不用融合召唤不能特殊召唤。
-- ①：这张卡不会被和暗·地·水·炎·风属性怪兽的战斗破坏。
-- 【误报/硬编码位掩码】YGO252 提示未出现常量 ATTRIBUTE_WIND，实际为静态误报：脚本在 c99267150.batfilter 中直接使用了十六进制属性位掩码 0x2f；按 ocgcore/common.h 定义，ATTRIBUTE_EARTH(0x01)+ATTRIBUTE_WATER(0x02)+ATTRIBUTE_FIRE(0x04)+ATTRIBUTE_WIND(0x08)+ATTRIBUTE_DARK(0x20)=0x2f，已完整覆盖暗·地·水·炎·风五属性（不含光 0x10 与神 0x40），仅可读性不如符号常量。
function c99267150.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张卡添加融合召唤手续：指定需要 5 只龙族怪兽作为融合素材（insf=true 允许使用融合召唤效果）。
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsRace,RACE_DRAGON),5,true)
	-- ①：这张卡不会被和暗·地·水·炎·风属性怪兽的战斗破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(c99267150.batfilter)
	c:RegisterEffect(e2)
	-- 这张卡不用融合召唤不能特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设定特殊召唤条件的值函数为 aux.fuslimit，限定仅当召唤类型为融合召唤（SUMMON_TYPE_FUSION）时才允许特殊召唤这张卡。
	e3:SetValue(aux.fuslimit)
	c:RegisterEffect(e3)
end
-- 定义战斗破坏耐性过滤函数 c99267150.batfilter：判定与这张卡进行战斗的对方怪兽 c 是否属于暗·地·水·炎·风属性之一（位掩码 0x2f = 0x20|0x01|0x02|0x04|0x08）。
function c99267150.batfilter(e,c)
	return c:IsAttribute(0x2f)
end
