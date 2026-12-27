--豪雨の結界像
-- 效果：
-- 只要这张卡在场上表侧表示存在，双方不能把水属性以外的怪兽特殊召唤。
function c10963799.initial_effect(c)
	-- 只要这张卡在场上表侧表示存在，双方不能把水属性以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,1)
	e1:SetTarget(c10963799.sumlimit)
	c:RegisterEffect(e1)
end
-- 特殊召唤限制判定函数：判断待特殊召唤的怪兽c是否属于禁止范围（水属性以外）
function c10963799.sumlimit(e,c,sump,sumtype,sumpos,targetp)
	-- 若怪兽属性不等于水属性(ATTRIBUTE_WATER)则返回true以禁止特召（说明/YGO392误报核实：官方FAQ fid=23509明确含水属性及其他属性的多属性怪兽同时视为水属性与水属性以外，ocgcore中IsNonAttribute(ATTRIBUTE_WATER)检查get_attribute()&(ATTRIBUTE_ALL&~ATTRIBUTE_WATER)，对纯水属性返回false、对非水及多属性含他属性均返回true，与~=ATTRIBUTE_WATER在正常属性判定下等价）
	return c:GetAttribute()~=ATTRIBUTE_WATER
end
