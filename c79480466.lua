--魂喰魔獣 バズー
-- 效果：
-- 4星怪兽×3
-- ①：只要这张卡在怪兽区域存在，从怪兽取除的超量素材不去墓地而除外。
-- ②：怪兽卡被送去墓地的场合才能发动（同一连锁上最多1次）。这张卡1个超量素材取除。
-- ③：这张卡的超量素材全部被取除的场合，以自己·对方的墓地的卡合计3张为对象才能发动。那些卡作为这张卡的超量素材。
local s,id,o=GetID()
-- 注册卡片c的全部效果：开启超量素材取除事件全局标记，设置4星怪兽×3的超量召唤手续与苏生限制，并注册①②③三个效果。
function s.initial_effect(c)
	-- 启用全局标记GLOBALFLAG_DETACH_EVENT，使游戏引擎在超量素材取除时触发EVENT_DETACH_MATERIAL事件（供③效果使用）。
	Duel.EnableGlobalFlag(GLOBALFLAG_DETACH_EVENT)
	-- 4星怪兽×3
	aux.AddXyzProcedure(c,nil,4,3)
	c:EnableReviveLimit()
	-- ①：只要这张卡在怪兽区域存在，从怪兽取除的超量素材不去墓地而除外。 [缺陷/YGO394：e1在携带EFFECT_FLAG_IGNORE_RANGE时错误设置了e1:SetTargetRange(0xff,0xff)，在ocgcore field.cpp:3130的is_player_can_discard_deck_as_cost中会不经target过滤直接按s_range/o_range & LOCATION_DECK判定，导致误封双方从卡组送墓作为代价]
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(s.rmtg)
	-- 为①效果e1设置目标范围参数(0xff,0xff)。 [严重真实缺陷/YGO394：e1已携带EFFECT_FLAG_IGNORE_RANGE，SetTargetRange对重定向范围本身无约束作用，但ocgcore/field.cpp:3130的is_player_can_discard_deck_as_cost在检查EFFECT_TO_GRAVE_REDIRECT时完全不调用target函数(s.rmtg)，仅按(s_range & LOCATION_DECK)或(o_range & LOCATION_DECK)判定是否禁止从卡组送墓作为代价。此处填0xff(包含LOCATION_DECK=0x01)会导致巴祖在怪兽区表侧存在时误封双方所有从卡组送墓作为cost的操作；正确思路是直接移除e1:SetTargetRange(0xff,0xff)]
	e1:SetTargetRange(0xff,0xff)
	e1:SetValue(LOCATION_REMOVED)
	c:RegisterEffect(e1)
	-- ②：怪兽卡被送去墓地的场合才能发动（同一连锁上最多1次）。这张卡1个超量素材取除。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"取除超量素材"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(s.ovcon)
	e2:SetTarget(s.ovtg)
	e2:SetOperation(s.ovop)
	c:RegisterEffect(e2)
	-- ③：这张卡的超量素材全部被取除的场合，以自己·对方的墓地的卡合计3张为对象才能发动。那些卡作为这张卡的超量素材。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"获取超量素材"
	e3:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e3:SetCode(EVENT_DETACH_MATERIAL)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(s.matcon)
	e3:SetTarget(s.mattg)
	e3:SetOperation(s.matop)
	c:RegisterEffect(e3)
end
-- 定义①效果的目标过滤函数：匹配当前或之前位置为超量素材区且因代价、特殊召唤或效果原因送去墓地的卡（将其重定向为除外）。
function s.rmtg(e,c)
	return (c:IsLocation(LOCATION_OVERLAY) or c:IsPreviousLocation(LOCATION_OVERLAY))
		and c:IsReason(REASON_COST+REASON_SPSUMMON+REASON_EFFECT)
end
-- ②效果的发动条件函数：检查此次送去墓地的卡片组eg中是否至少存在1张怪兽卡。
function s.ovcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsType,1,nil,TYPE_MONSTER)
end
-- ②效果的目标检查函数：确认这张卡可以以效果原因取除1个超量素材。
function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_EFFECT) end
end
-- ②效果的处理函数：若这张卡仍与效果保持联系，则以效果原因取除其1个超量素材。
function s.ovop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)
	end
end
-- ③效果的发动条件函数：检查这张卡当前的超量素材数量是否为0（即全部被取除）。
function s.matcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayGroup():GetCount()==0
end
-- 定义③效果的对象过滤函数：筛选可以作为超量素材的卡。
function s.mattgfilter(c,sc)
	return c:IsCanOverlay()
end
-- ③效果的目标处理函数：检查并选择自己或对方墓地合计3张可作为超量素材的卡作为对象，并登记涉及墓地的操作信息。
function s.mattg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return false end
	-- 发动条件检查：确认双方墓地合计至少存在3张可作为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(s.mattgfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,3,nil,c) end
	-- 向发动玩家发送选择提示信息：“请选择要作为超量素材的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 让玩家从自己和对方墓地合计选择3张可作为超量素材的卡并将其设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,s.mattgfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,3,3,nil,c)
	-- 登记当前连锁的操作信息：涉及墓地卡片移动（CATEGORY_LEAVE_GRAVE），用于王家长眠之谷等相关判定。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,#g,0,0)
end
-- 定义③效果处理时的过滤函数：筛选不受当前效果免疫且仍可作为超量素材的卡。
function s.mafilter(c,e)
	return not c:IsImmuneToEffect(e) and c:IsCanOverlay()
end
-- ③效果的处理函数：筛选仍与连锁保持联系且不受王家长眠之谷等效果阻碍的对象卡，若自身仍与连锁保持联系且有卡可用则叠放为超量素材。
function s.matop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取仍与连锁保持联系、通过王家长眠之谷过滤且满足mafilter条件的对象卡片组。
	local g=Duel.GetTargetsRelateToChain():Filter(aux.NecroValleyFilter(s.mafilter),nil,e)
	if c:IsRelateToChain() and #g>0 then
		-- 将筛选后的卡片组作为这张卡的超量素材叠放。
		Duel.Overlay(c,g)
	end
end
