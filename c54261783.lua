--ゴーストリック・フリーズ
local s,id,o=GetID()
-- 初始化卡片效果，注册永续魔陷的发动效果(e1)、己方场上无非「鬼计」表侧卡时封锁对方盖放魔陷发动的永续效果(e2)、双方回合1次回收墓地·除外区最多5张「鬼计」卡回卡组(e3)以及因对方送去墓地时将对方怪兽全盖放并禁止其变更表示形式(e4)。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要自己场上没有「鬼计」卡以外的表侧表示卡存在，对方盖放的卡直到下个回合的结束时不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SSET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.nacon)
	e2:SetOperation(s.naop)
	c:RegisterEffect(e2)
	-- ②：1回合1次，自己·对方回合才能发动。选自己的墓地·除外状态的1～5张「鬼计」卡回到卡组。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_SZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.tdtg)
	e3:SetOperation(s.tdop)
	c:RegisterEffect(e3)
	-- ③：这张卡因对方被送去墓地的场合才能发动。对方场上的表侧表示怪兽全部变成里侧守备表示。这个效果变成里侧守备表示的怪兽不能把表示形式变更。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(s.setcon)
	e4:SetTarget(s.settg)
	e4:SetOperation(s.setop)
	c:RegisterEffect(e4)
end
-- e2己方场上限制检查的过滤函数：筛选表侧表示且不属于「鬼计」字段的卡。
function s.nafilter(c)
	return c:IsFaceup() and not c:IsSetCard(0x8d)
end
-- e2的触发条件检查：确认自己场上不存在非「鬼计」的表侧表示卡，且本次盖放事件中包含对方控制的卡。
function s.nacon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己场上是否不存在「鬼计」卡以外的表侧表示卡。
	return not Duel.IsExistingMatchingCard(s.nafilter,tp,LOCATION_ONFIELD,0,1,nil)
		and eg:IsExists(Card.IsControler,1,nil,1-tp)
end
-- e2的事件处理函数：筛选出对方盖放的卡，显示卡图提示并逐一赋予其直到下个回合结束为止不能发动效果的限制。
function s.naop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(Card.IsControler,nil,1-tp)
	-- 在客户端显示这张卡的卡图提示，表明效果生效。
	Duel.Hint(HINT_CARD,0,id)
	-- 遍历对方本次盖放的所有卡片tc。
	for tc in aux.Next(g) do
		-- 这张卡直到下个回合的结束时不能发动。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,3))
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e1)
	end
end
-- e3的回卡组过滤函数：筛选表侧表示（含墓地）且属于「鬼计」字段并能够返回卡组的卡。
function s.tdfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x8d) and c:IsAbleToDeck()
end
-- e3的发动条件与操作信息设置函数：检查自己墓地·除外状态是否存在可回卡组的「鬼计」卡，并登记回卡组操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查时，确认自己墓地和除外状态中存在至少1张可返回卡组的「鬼计」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 设置当前连锁的操作信息：将从自己墓地·除外状态把卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- e3的效果处理函数：从自己墓地·除外状态选择1至5张不受「王家长眠之谷」影响的「鬼计」卡，提示对方后返回卡组并洗切。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送“请选择要返回卡组的卡”的选择提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己墓地和除外状态中选择1至5张不受「王家长眠之谷」影响的「鬼计」卡组成卡片组g。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,5,nil)
	if #g>0 then
		-- 为选中的卡g显示被选中的动画提示。
		Duel.HintSelection(g)
		-- 将选中的卡g返回持有者卡组并洗切。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- e4的发动条件检查：确认这张卡原本由自己控制，且是因对方玩家的原因被送去墓地。
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp)
end
-- e4的盖放过滤函数：筛选表侧表示且能够变成里侧表示的怪兽。
function s.setfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
-- e4的发动条件与操作信息设置函数：获取对方场上所有符合条件的表侧表示怪兽，检查数量大于0并登记改变表示形式的操作信息。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取对方怪兽区域所有表侧表示且可变成里侧的怪兽组成卡片组g。
	local g=Duel.GetMatchingGroup(s.setfilter,tp,0,LOCATION_MZONE,nil)
	if chk==0 then return #g>0 end
	-- 设置当前连锁的操作信息：将对方场上所有符合条件的怪兽改变表示形式。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- e4的效果处理函数：将对方场上符合条件的表侧表示怪兽全部变成里侧守备表示，并为实际变成里侧守备表示的怪兽附加不能变更表示形式的限制。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方怪兽区域所有表侧表示且可变成里侧的怪兽组成卡片组g。
	local g=Duel.GetMatchingGroup(s.setfilter,tp,0,LOCATION_MZONE,nil)
	-- 若存在符合条件的怪兽且成功将其中至少1只变为里侧守备表示，则继续后续处理。
	if g:GetCount()>0 and Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)~=0 then
		-- 获取刚刚被成功变成里侧守备表示的所有怪兽组成卡片组og。
		local og=Duel.GetOperatedGroup()
		-- 遍历每只被变成里侧守备表示的怪兽tc。
		for tc in aux.Next(og) do
			-- 这只怪兽不能把表示形式变更。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(id,3))
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
			e1:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
