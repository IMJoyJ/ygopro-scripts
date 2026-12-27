--究極宝玉神 レインボー・ドラゴン
-- 效果：
-- 这张卡不能通常召唤。自己的场上·墓地是「宝玉兽」卡7种类存在的场合才能特殊召唤。这张卡特殊召唤的回合，这张卡的①②的效果不能发动。
-- ①：把自己场上的表侧表示的「宝玉兽」怪兽全部送去墓地才能发动。这张卡的攻击力上升送去墓地的怪兽数量×1000。这个效果在对方回合也能发动。
-- ②：从自己墓地把「宝玉兽」怪兽全部除外才能发动。场上的卡全部回到持有者卡组。
function c79856792.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。自己的场上·墓地是「宝玉兽」卡7种类存在的场合才能特殊召唤。（通过不入连锁的特殊召唤程序实现）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c79856792.spcon)
	c:RegisterEffect(e1)
	-- 这张卡不能通常召唤。（限制只能通过自身特殊召唤程序出场，苏生限制不可被无视）
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e2)
	-- ①：把自己场上的表侧表示的「宝玉兽」怪兽全部送去墓地才能发动。这张卡的攻击力上升送去墓地的怪兽数量×1000。这个效果在对方回合也能发动。（注意：atop第80行缺少RESET_DISABLE，存在YGO401缺陷）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetDescription(aux.Stringid(79856792,0))  --"攻击力上升"
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(TIMING_DAMAGE_STEP)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c79856792.atcon)
	e3:SetCost(c79856792.atcost)
	e3:SetOperation(c79856792.atop)
	c:RegisterEffect(e3)
	-- ②：从自己墓地把「宝玉兽」怪兽全部除外才能发动。场上的卡全部回到持有者卡组。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TODECK)
	e4:SetDescription(aux.Stringid(79856792,1))  --"场上的卡全部回到持有者卡组"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c79856792.tdcon)
	e4:SetCost(c79856792.tdcost)
	e4:SetTarget(c79856792.tdtg)
	e4:SetOperation(c79856792.tdop)
	c:RegisterEffect(e4)
	-- 这张卡特殊召唤的回合，这张卡的①②的效果不能发动。（不视为效果，效果被无效时仍会登记标记以限制①②发动）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetCode(EVENT_SPSUMMON_SUCCESS)
	e5:SetOperation(c79856792.spop)
	c:RegisterEffect(e5)
end
-- 特殊召唤条件的过滤函数：筛选「宝玉兽」卡（0x1034），且位于非场上（即墓地）或在场上为表侧表示
function c79856792.spfilter(c)
	return c:IsSetCard(0x1034) and (not c:IsOnField() or c:IsFaceup())
end
-- 特殊召唤程序的条件检查函数：若参数c为nil则默认返回true，否则检查自己怪兽区是否有空位以及场上·墓地是否存在7种不同卡名的符合条件的「宝玉兽」卡
function c79856792.spcon(e,c)
	if c==nil then return true end
	-- 检查自己主要怪兽区是否存在至少1个可用空位，无空位则无法特殊召唤
	if Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)<=0 then return false end
	-- 获取自己场上及墓地中符合spfilter条件的卡片组（用于后续统计不同卡名数量是否恰好为7种）
	local g=Duel.GetMatchingGroup(c79856792.spfilter,c:GetControler(),LOCATION_ONFIELD+LOCATION_GRAVE,0,nil)
	return g:GetClassCount(Card.GetCode)==7
end
-- 特殊召唤成功时的处理函数：为自身注册持续到当前回合结束、不会被效果无效重置的标记79856792（用于封锁特召当回合①②效果的发动）
function c79856792.spop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(79856792,RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
end
-- ①效果的发动条件函数：需满足伤害步骤条件限制（非伤害计算阶段或未进行伤害计算）且自身没有特召当回合的限制标记79856792
function c79856792.atcon(e,tp,eg,ep,ev,re,r,rp)
	-- 校验aux.dscon伤害步骤条件（仅允许在伤害计算前或非伤害步骤发动）且检查自身特召回合限制标记是否为0
	return aux.dscon(e,tp,eg,ep,ev,re,r,rp) and e:GetHandler():GetFlagEffect(79856792)==0
end
-- ①效果代价的过滤函数：筛选自己场上表侧表示且可以作为代价送去墓地的「宝玉兽」怪兽
function c79856792.afilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1034) and c:IsAbleToGraveAsCost()
end
-- ①效果的代价函数：检查是否存在至少1只符合条件的「宝玉兽」怪兽，实际支付时将其全部送去墓地并把送墓数量存入e:SetLabel
function c79856792.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己怪兽区至少存在1只可作为代价送墓的表侧表示「宝玉兽」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c79856792.afilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 获取自己怪兽区所有表侧表示且可作为代价送墓的「宝玉兽」怪兽卡片组
	local g=Duel.GetMatchingGroup(c79856792.afilter,tp,LOCATION_MZONE,0,nil)
	-- 将获取到的「宝玉兽」怪兽组全部作为代价（REASON_COST）送去墓地
	Duel.SendtoGrave(g,REASON_COST)
	e:SetLabel(g:GetCount())
end
-- ①效果的处理函数：若自身仍在场上表侧表示且与效果有联系，则赋予自身攻击力上升（送墓数量×1000）的单一效果（注意：第80行缺少RESET_DISABLE，存在YGO401缺陷）
function c79856792.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力上升送去墓地的怪兽数量×1000。（注意：第80行SetReset缺少RESET_DISABLE，按官方FAQ 18191会导致临时无效结束后攻击力错误回弹）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(e:GetLabel()*1000)
		-- 【真实缺陷 / YGO401】①效果为自身发动的效果并给自身（owner==handler==c）赋予EFFECT_UPDATE_ATTACK，既无EFFECT_FLAG_SINGLE_RANGE也无EFFECT_FLAG_CANNOT_DISABLE，但SetReset缺少RESET_DISABLE。按官方FAQ 18191，在无限泡影/效果遮蒙者等临时无效期间失效的自身攻击力加成不应在无效结束后恢复；在ocgcore（effect.cpp:76、card.cpp:2166）中缺少RESET_DISABLE会导致无效解除后e1重新生效、攻击力错误回弹。正确写法：e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- ②效果的发动条件函数：检查自身没有特召当回合的限制标记79856792
function c79856792.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(79856792)==0
end
-- ②效果代价的过滤函数：筛选自己墓地中可以作为代价除外的「宝玉兽」怪兽
function c79856792.cfilter(c)
	return c:IsSetCard(0x1034) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- ②效果的代价函数：检查墓地是否存在至少1只符合条件的「宝玉兽」怪兽，实际支付时将其全部表侧除外
function c79856792.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己墓地至少存在1只可作为代价除外的「宝玉兽」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c79856792.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 获取自己墓地中所有可作为代价除外的「宝玉兽」怪兽卡片组
	local g=Duel.GetMatchingGroup(c79856792.cfilter,tp,LOCATION_GRAVE,0,nil)
	-- 将获取到的「宝玉兽」怪兽组全部以表侧表示作为代价（REASON_COST）除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果的目标函数：检查双方场上是否存在至少1张可返回卡组的卡，并设置CATEGORY_TODECK操作信息
function c79856792.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认双方场上至少存在1张可以返回卡组的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 获取双方场上所有可以返回卡组的卡片组
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 登记CATEGORY_TODECK的操作信息，目标为获取到的场上全部可回卡组的卡及其数量
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- ②效果的处理函数：获取双方场上全部可返回卡组的卡并洗回各自持有者的卡组
function c79856792.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取处理时双方场上所有可以返回卡组的卡片组
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 将获取到的卡组全部以效果原因（REASON_EFFECT）洗回各自持有者的卡组
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
