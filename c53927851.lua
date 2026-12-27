--絢嵐渦麗ヴァルルーン
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：速攻魔法卡发动的场合才能发动。这张卡从手卡特殊召唤。
-- ②：自己墓地有「旋风」存在，对方把怪兽的效果发动时才能发动。那个效果无效。自己墓地有「旋风」2张以上存在的场合，可以再把那只怪兽破坏。
-- ③：这张卡在墓地存在的状态，「旋风」发动的场合才能发动。这张卡特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：登记关联卡「旋风」（5318639），并注册①手卡特召、②怪兽效果无效并可选破坏、③墓地特召三个效果。
function s.initial_effect(c)
	-- 记录此卡卡文记载了「旋风」（5318639）的卡名。
	aux.AddCodeList(c,5318639)
	-- 这个卡名的①的效果1回合能使用1次。①：速攻魔法卡发动的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合能使用1次。②：自己墓地有「旋风」存在，对方把怪兽的效果发动时才能发动。那个效果无效。自己墓地有「旋风」2张以上存在的场合，可以再把那只怪兽破坏。（注：SetCategory 漏写 CATEGORY_DESTROY，见第87行）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.discon)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合能使用1次。③：这张卡在墓地存在的状态，「旋风」发动的场合才能发动。这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.spcon2)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：判断触发连锁的效果是否为魔法·陷阱卡的卡片发动且属于速攻魔法。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_QUICKPLAY)
end
-- ③效果的发动条件函数：判断触发连锁的效果是否为卡片发动且发动的卡是「旋风」（5318639）。
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsCode(5318639)
end
-- ①③效果共用的目标函数：检查己方怪兽区是否有空位且这张卡能否特殊召唤，并设置特召操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查自己场上怪兽区是否有至少1个可用格子。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置特殊召唤操作信息：目标为这张卡本身，数量1。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：确认这张卡仍与当前连锁关联后，从手卡表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果的处理函数：确认这张卡仍与当前连锁关联且不受王家长眠之谷影响后，从墓地表侧表示特殊召唤到自己场上。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 校验自身仍与当前连锁关联，并通过 aux.NecroValleyFilter 确认不会因王家长眠之谷等效果无法从墓地移动。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将这张卡从墓地表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义墓地计数过滤函数，筛选表侧表示且卡名为「旋风」（5318639）的卡。
function s.confilter(c)
	return c:IsFaceup() and c:IsCode(5318639)
end
-- ②效果的发动条件函数：检查自己墓地有至少1张「旋风」，且对方发动的怪兽效果可以被无效。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地是否存在至少1张「旋风」（5318639）。
	if not Duel.IsExistingMatchingCard(s.confilter,tp,LOCATION_GRAVE,0,1,nil) then return end
	-- 判断发动效果的玩家是否为对方、该效果是否为怪兽效果，以及该连锁效果是否可被无效。
	return ep==1-tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainDisablable(ev)
end
-- ②效果的目标函数：直接允许发动，并设置无效效果的操作信息（未按条件补充可选破坏信息）。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置无效效果的操作信息：目标为触发连锁的怪兽卡eg，数量1。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ②效果的处理函数：先使对方的怪兽效果无效，若成功且自己墓地有2张以上「旋风」、该怪兽仍与原连锁关联且可破坏，则询问玩家是否破坏该怪兽。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 执行无效连锁ev的效果，若无效失败则提前结束后续破坏流程。
	if not Duel.NegateEffect(ev) then return end
	-- 检查自己墓地是否存在至少2张「旋风」（5318639）。
	if Duel.IsExistingMatchingCard(s.confilter,tp,LOCATION_GRAVE,0,2,nil)
		and rc:IsRelateToChain(ev) and rc:IsType(TYPE_MONSTER) and rc:IsDestructable()
		-- 询问己方玩家是否选择将那只怪兽破坏。
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否把卡破坏？"
		-- 插入效果中断，使「无效」与随后的「破坏」视为不同时处理。
		Duel.BreakEffect()
		-- [真实缺陷 / YGO402] e2 的 disop 在墓地有2张以上「旋风」且玩家选「是」时会调用 Duel.Destroy(rc,REASON_EFFECT) 破坏怪兽，但第24行 e2:SetCategory(CATEGORY_DISABLE) 漏写了 +CATEGORY_DESTROY。虽然因属可选追加破坏，未必影响基本结算，但静态效果分类不完整，应改为 e2:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)（并视裁定确认 distg 是否需要相应设置可选操作信息）。
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
