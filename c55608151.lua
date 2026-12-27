--グリフォンの翼
-- 效果：
-- ①：对方把「鹰身女妖的羽毛扫」发动时才能发动。那个效果无效，对方场上的魔法·陷阱卡全部破坏。
function c55608151.initial_effect(c)
	-- ①：对方把「鹰身女妖的羽毛扫」发动时才能发动。那个效果无效，对方场上的魔法·陷阱卡全部破坏。（注意：e1:SetCategory漏写了CATEGORY_DESTROY）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c55608151.condition)
	e1:SetTarget(c55608151.target)
	e1:SetOperation(c55608151.activate)
	c:RegisterEffect(e1)
end
-- 卡片发动条件函数：判断连锁发动的是否为对方发动的「鹰身女妖的羽毛扫」的卡片发动，且该连锁效果可以被无效。
function c55608151.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查连锁发动者为对方(1-tp)、效果类型为卡片发动(EFFECT_TYPE_ACTIVATE)、卡号为18144506(鹰身女妖的羽毛扫)且该连锁可以被无效。
	return rp==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsCode(18144506) and Duel.IsChainDisablable(ev)
end
-- 过滤函数：筛选魔法卡或陷阱卡。
function c55608151.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 卡片目标与操作信息函数：检查对方场上存在至少1张魔法·陷阱卡，并分别登记无效与破坏的操作信息。
function c55608151.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上是否存在至少1张魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c55608151.filter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 设置无效连锁效果的操作信息，对象为触发本次连锁的「鹰身女妖的羽毛扫」。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	-- 获取对方场上所有魔法·陷阱卡构成的卡片组。
	local g=Duel.GetMatchingGroup(c55608151.filter,tp,0,LOCATION_ONFIELD,nil)
	-- 设置破坏操作信息，对象为对方场上当前的全部魔法·陷阱卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 效果处理函数：无效对方的「鹰身女妖的羽毛扫」效果，成功后破坏对方场上全部魔法·陷阱卡。
function c55608151.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使对应连锁的效果无效，若成功无效则继续执行后续破坏处理。
	if Duel.NegateEffect(ev) then
		-- 重新获取处理时对方场上所有的魔法·陷阱卡。
		local g=Duel.GetMatchingGroup(c55608151.filter,tp,0,LOCATION_ONFIELD,nil)
		-- 将对方场上的全部魔法·陷阱卡以效果原因破坏。【缺陷 YGO402】target函数已明确调用SetOperationInfo(0,CATEGORY_DESTROY,...)，但e1:SetCategory(CATEGORY_DISABLE)漏写了CATEGORY_DESTROY，导致SetCategory与OperationInfo/实际效果不一致，会导致仅检查e:GetCategory()的效果检测或AI漏判；应改为e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
