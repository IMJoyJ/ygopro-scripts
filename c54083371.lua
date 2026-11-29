--ゴーストリック・マスター アルカード
local s,id,o=GetID()
-- 初始化卡片效果，登记「鬼计妖魔·阿鲁卡德」卡名列表、设定6星怪兽×3及叠放超量召唤手续与苏生限制，并注册不能作为超量素材(e0)、不会被效果变为里侧守备表示(e1)、1回合1次取除1素材破坏对方场上全部里侧卡(e2)以及取除2素材无效魔陷发动并使其盖放(e3)。
function s.initial_effect(c)
	-- 记录这张卡的卡名文本中记载了「鬼计妖魔·阿鲁卡德」(75367227)。
	aux.AddCodeList(c,75367227)
	aux.AddXyzProcedure(c,nil,6,3,s.ovfilter,aux.Stringid(id,3),3,s.xyzop)
	c:EnableReviveLimit()
	-- 场上的这张卡不能作为超量召唤的素材。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_CANNOT_BE_XYZ_MATERIAL)
	e0:SetValue(1)
	c:RegisterEffect(e0)
	-- ①：只要这张卡在怪兽区域存在，这张卡不会被卡的效果变成里侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CANNOT_CHANGE_POS_E)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(POS_FACEDOWN_DEFENSE)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合1次，把这张卡1个超量素材取除才能发动。对方场上里侧表示的卡全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCost(s.descost)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	-- ③：魔法·陷阱卡发动时，把这张卡2个超量素材取除才能发动。那个发动无效，那张卡是灵摆卡以外的场合不送去墓地并直接盖放。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_SSET)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.negcon)
	e3:SetCost(s.negcost)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
end
-- 叠放超量召唤代用的丢弃手卡过滤函数：筛选「鬼计」字段且可因特殊召唤原因丢弃的卡。
function s.cfilter(c)
	return c:IsSetCard(0x8d) and c:IsDiscardable(REASON_SPSUMMON)
end
-- 叠放超量召唤目标怪兽过滤函数：筛选自己场上表侧表示的「鬼计妖魔·阿鲁卡德」(75367227)。
function s.ovfilter(c)
	return c:IsFaceup() and c:IsCode(75367227)
end
-- 叠放超量召唤额外代价处理函数：检查并从手卡丢弃1张「鬼计」卡。
function s.xyzop(e,tp,chk)
	-- 检查手卡中是否存在可因特殊召唤而丢弃的「鬼计」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让己方从手卡选择1张「鬼计」卡作为特殊召唤代价丢弃。
	Duel.DiscardHand(tp,s.cfilter,1,1,REASON_SPSUMMON+REASON_DISCARD)
end
-- e2的发动代价函数：检查并取除这张卡的1个超量素材。
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- e2的发动条件与操作信息设置函数：检查对方场上是否存在里侧表示的卡，向对方提示所选效果并登记破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查时，确认对方场上存在至少1张里侧表示的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFacedown,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上全部里侧表示的卡组成卡片组sg。
	local sg=Duel.GetMatchingGroup(Card.IsFacedown,tp,0,LOCATION_ONFIELD,nil)
	-- 向对方发送当前发动的效果描述提示。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置当前连锁的操作信息：将破坏对方场上全部里侧表示的卡sg。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- e2的效果处理函数：获取对方场上全部里侧表示的卡并以效果破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上全部里侧表示的卡组成卡片组sg。
	local sg=Duel.GetMatchingGroup(Card.IsFacedown,tp,0,LOCATION_ONFIELD,nil)
	-- 将卡片组sg中的全部卡以效果破坏。
	Duel.Destroy(sg,REASON_EFFECT)
end
-- e3的发动条件检查：确认这张卡未被战斗破坏，当前发动的是魔法或陷阱卡的卡片发动且该发动可以被无效。
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	return  re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		-- 同时检查当前连锁ev的发动能否被无效。
		and Duel.IsChainNegatable(ev)
end
-- e3的发动代价函数：检查并取除这张卡的2个超量素材。
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end
-- e3的发动目标与信息设置函数：向对方发送效果选择提示并登记无效发动的操作信息。
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向对方发送当前发动的效果描述提示。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置当前连锁的操作信息：使触发连锁的1张卡的发动无效。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- e3的效果处理函数：使该魔法·陷阱卡的发动无效，若其仍与连锁关联、可变为里侧且不是灵摆卡，则取消送墓并将其盖放同时触发盖放事件。
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 尝试无效连锁ev的发动，若成功且该卡仍与连锁关联、能转为里侧表示且非灵摆卡，则执行盖放处理。
	if Duel.NegateActivation(ev) and rc:IsRelateToChain(ev) and rc:IsCanTurnSet() and not rc:IsType(TYPE_PENDULUM) then
		rc:CancelToGrave()
		-- 将被无效发动的魔法·陷阱卡rc变为里侧表示盖放。
		Duel.ChangePosition(rc,POS_FACEDOWN)
		-- 手动触发被效果盖放卡的EVENT_SSET（魔法·陷阱盖放）事件。
		Duel.RaiseEvent(rc,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
	end
end
