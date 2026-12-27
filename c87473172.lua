--火炎鳥
-- 效果：
-- 只要这张卡在场上表侧表示存在，每次自己场上的鸟兽族怪兽被破坏，这张卡攻击力上升500。
function c87473172.initial_effect(c)
	-- 对应效果：只要这张卡在场上表侧表示存在，每次自己场上的鸟兽族怪兽被破坏，这张卡攻击力上升500。（按官方补充说明，本效果为不取对象的诱发效果）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(87473172,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c87473172.atkcon)
	e1:SetOperation(c87473172.atkop)
	c:RegisterEffect(e1)
end
-- 被破坏怪兽过滤：检查其离场前控制者是否为自己、之前位置是否为怪兽区域、之前是否为表侧表示，且之前在场上的种族是否包含鸟兽族（RACE_WINDBEAST）
function c87473172.cfilter(c,tp)
	return c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP)
		and bit.band(c:GetPreviousRaceOnField(),RACE_WINDBEAST)~=0
end
-- 发动条件：检查本次事件组eg（被破坏的卡）中是否存在至少1张满足c87473172.cfilter条件的怪兽
function c87473172.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c87473172.cfilter,1,nil,tp)
end
-- 效果处理：若这张卡仍在场上表侧表示且与本效果有关联，则给自身注册一个攻击力上升500的单一效果（注意：第28行SetReset缺少+RESET_DISABLE，存在真实裁定缺陷，详见第28行注释）
function c87473172.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 对应效果：这张卡攻击力上升500。（注意：第28行SetReset缺少+RESET_DISABLE，被临时无效后攻击力会错误恢复，详见第28行注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真实缺陷 / YGO401】e1:SetReset(RESET_EVENT+RESETS_STANDARD)缺少+RESET_DISABLE。原因：本效果是入连锁的诱发必发效果，且攻守变化仅作用于自身；按官方OCG FAQ 18191，仅适用自身的怪兽攻守变化效果在自身效果被《无限泡影》《效果遮蒙者》等无效时应失效且无效结束后不再恢复。影响：在ocgcore中缺少RESET_DISABLE会导致临时无效期间加攻消失、但无效结束后effect::is_available()重新返回true，攻击力错误回弹+500。正确思路：改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(500)
		c:RegisterEffect(e1)
	end
end
