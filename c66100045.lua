--転生断絶
-- 效果：
-- 从墓地回到卡组的卡不回到卡组从游戏中除外。
function c66100045.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 从墓地回到卡组的卡不回到卡组从游戏中除外。【问题】e2未设置EFFECT_FLAG_IGNORE_IMMUNE，受ocgcore的filter_effect免疫过滤影响，带效果抗性的卡在从墓地回卡组时可能无法被正确重定向除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_GRAVE,LOCATION_GRAVE)
	-- 【确认真实缺陷 / YGO343】全场去向重定向效果e2缺少e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。原因：ocgcore的card::destination_redirect通过filter_effect(EFFECT_TO_DECK_REDIRECT)收集效果，未带IGNORE_IMMUNE时会被卡片自身的效果抗性过滤；影响：拥有“不受效果影响”抗性的卡从墓地回卡组时不会被转生断绝改写为除外，违背全场去向改写裁定；修正思路：补加e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)。
	e2:SetCode(EFFECT_TO_DECK_REDIRECT)
	e2:SetValue(LOCATION_REMOVED)
	c:RegisterEffect(e2)
end
