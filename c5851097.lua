--虚無空間
-- 效果：
-- ①：只要这张卡在魔法与陷阱区域存在，双方不能把怪兽特殊召唤。
-- ②：从卡组或者场上有卡被送去自己墓地的场合发动。这张卡破坏。
function c5851097.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，双方不能把怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,1)
	c:RegisterEffect(e2)
	-- ②：从卡组或者场上有卡被送去自己墓地的场合发动。这张卡破坏。（真实缺陷[YGO402]：e3是发动型诱发必发效果且调用了Duel.Destroy、destg也设置了CATEGORY_DESTROY的操作信息，但漏掉了e3:SetCategory(CATEGORY_DESTROY)）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(5851097,0))  --"这张卡破坏"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c5851097.descon)
	e3:SetTarget(c5851097.destg)
	e3:SetOperation(c5851097.desop)
	c:RegisterEffect(e3)
end
-- 筛选之前位于卡组或场上、当前在墓地且控制者为tp的卡
function c5851097.filter(c,tp)
	return c:IsPreviousLocation(LOCATION_DECK+LOCATION_ONFIELD) and c:IsLocation(LOCATION_GRAVE) and c:IsControler(tp)
end
-- ②效果的发动条件检查：本次送去墓地的卡中存在满足filter条件的卡，且这张卡处于效果已生效就绪状态
function c5851097.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c5851097.filter,1,nil,tp) and e:GetHandler():IsStatus(STATUS_EFFECT_ENABLED)
end
-- ②效果发动时的检测与信息设置：确保这张卡不在正在连锁串中，并声明将破坏这张卡自身的操作信息
function c5851097.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsStatus(STATUS_CHAINING) end
	-- 设置当前连锁将破坏这张卡自身的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- ②效果处理函数：若这张卡仍与当前连锁相关联，则将其以效果原因破坏
function c5851097.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以效果原因将这张卡破坏（真实缺陷[YGO402]：e3的Operation调用了Duel.Destroy且destg已设置SetOperationInfo(CATEGORY_DESTROY)，但e3未调用SetCategory(CATEGORY_DESTROY)，应补上e3:SetCategory(CATEGORY_DESTROY)）
		Duel.Destroy(c,REASON_EFFECT)
	end
end
