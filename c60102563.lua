--本気ギレパンダ
-- 效果：
-- 只要这张卡在自己场上表侧表示存在，每次场上的兽族怪兽被破坏，这张卡攻击力上升500。
function c60102563.initial_effect(c)
	-- 只要这张卡在自己场上表侧表示存在，每次场上的兽族怪兽被破坏，这张卡攻击力上升500。（注意官方 FAQ 明确其为诱发效果，而非永续效果；且 atkop 第27行漏写 RESET_DISABLE，属真实缺陷）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(60102563,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c60102563.atkcon)
	e1:SetOperation(c60102563.atkop)
	c:RegisterEffect(e1)
end
-- 触发事件过滤函数：检查被破坏卡片离场前是否在怪兽区、是否为表侧表示，且原种族包含兽族（RACE_BEAST）
function c60102563.cfilter(c)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP) and bit.band(c:GetPreviousRaceOnField(),RACE_BEAST)~=0
end
-- 发动条件函数：检查本次破坏事件组 eg 中是否存在至少 1 只满足 cfilter 的原表侧兽族怪兽
function c60102563.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c60102563.cfilter,1,nil)
end
-- 处理函数：若本卡仍表侧表示且与本效果有联系，则给自身注册一个攻击力上升 500 的单卡效果（注意第27行 SetReset 漏写 RESET_DISABLE，属真实缺陷）
function c60102563.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡攻击力上升500。（给自身注册攻击力永久上升 500 的单卡效果，直到离场或盖放；因缺 RESET_DISABLE 存在临时无效结束后攻击力错误回弹的缺陷）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- [真实缺陷/YGO401] 仅作用于自身的攻击力变化效果未在 SetReset 中包含 RESET_DISABLE；按官方 OCG FAQ 18191，自身诱发效果赋予自身的攻守变化在被无限泡影/效果遮蒙者等临时无效后应永久消失，且据 ocgcore card.cpp:1750 与 effect.cpp:635-638，仅当包含 RESET_DISABLE 时才会在无效时重置该效果，缺失会导致临时无效结束后攻击力错误回弹 +500。应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(500)
		c:RegisterEffect(e1)
	end
end
