--鍵戦士キーマン
-- 效果：
-- 1回合1次，自己的主要阶段时才能发动。直到这个回合的结束阶段时，这张卡的等级变成3星。
function c23168060.initial_effect(c)
	-- 1回合1次，自己的主要阶段时才能发动。直到这个回合的结束阶段时，这张卡的等级变成3星。（注：operation中第25行存在YGO102真缺陷，e1同时设置了EFFECT_FLAG_CANNOT_DISABLE与RESET_DISABLE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(23168060,0))  --"等级变化"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c23168060.condition)
	e1:SetOperation(c23168060.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：只有这张卡当前的等级不是3星时才允许发动（避免等级已是3星时空发）。
function c23168060.condition(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsLevel(3)
end
-- 效果处理：若这张卡仍与效果关联且处于表侧表示，则给自己注册一个持续到回合结束时的单体等级变化效果（等级变为3星）；第21行与第25行存在EFFECT_FLAG_CANNOT_DISABLE与RESET_DISABLE自相矛盾的真缺陷（YGO102）。
function c23168060.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 直到这个回合的结束阶段时，这张卡的等级变成3星。（注：第21行EFFECT_FLAG_CANNOT_DISABLE与第25行RESET_DISABLE自相矛盾，属YGO102真缺陷）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(3)
		-- 【真缺陷/YGO102】与第21行EFFECT_FLAG_CANNOT_DISABLE自相矛盾：在ocgcore的effect.cpp:630-639（effect::reset）中，当owner==handler且卡片进入STATUS_DISABLED状态触发RESET_DISABLE重置时，引擎完全不检查EFFECT_FLAG_CANNOT_DISABLE，会直接清除该效果；在card.cpp:1766-1768（card::add_effect）中同样会拒绝向已处于STATUS_DISABLED状态的自身注册带RESET_DISABLE的EFFECT_TYPE_SINGLE效果。应根据裁定意图二选一：保留RESET_DISABLE并移除多余的EFFECT_FLAG_CANNOT_DISABLE（使自身变星效果在被无效时正常失效），或若确需不被无效清除则移除RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
