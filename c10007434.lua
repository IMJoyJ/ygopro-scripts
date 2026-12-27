--セネトの啓示者－アメンホテプ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，把这张卡送去墓地才能发动。选自己的手卡·卡组·场上（表侧表示）·墓地最多2张通常怪兽卡，给双方确认。那之后，那个数量的「塞尼特」陷阱卡从卡组到自己场上盖放。
-- ②：把墓地的这张卡除外，以自己墓地最多3只通常怪兽为对象才能发动。那些怪兽回到卡组。
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤·特殊召唤成功的场合送自身去墓地以确认通常怪兽并盖放「塞尼特」陷阱的效果（e1/e2），以及墓地除外回收最多 3 只通常怪兽的效果（e3）。
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合，把这张卡送去墓地才能发动。选自己的手卡·卡组·场上（表侧表示）·墓地最多2张通常怪兽卡，给双方确认。那之后，那个数量的「塞尼特」陷阱卡从卡组到自己场上盖放。（e2 克隆后对应特殊召唤成功的场合）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"盖放"
	e1:SetCategory(CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCost(s.setcost)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：把墓地的这张卡除外，以自己墓地最多3只通常怪兽为对象才能发动。那些怪兽回到卡组。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"回收"
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,id+o)
	-- 使用通用辅助代价函数 aux.bfgcost：检查并把墓地的这张卡以代价原因除外。
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.tdtg)
	e3:SetOperation(s.tdop)
	c:RegisterEffect(e3)
end
-- ①效果代价函数：检查这张卡能否以代价原因送去墓地，并实际送去墓地。
function s.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将效果处理卡自身以代价原因送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 确认用过滤函数：筛选表侧表示（含手卡/卡组等非场上公开或里侧位置兼容判定 IsFaceupEx）且卡种同时具备通常与怪兽类型的卡。
function s.chkfilter(c)
	return c:IsFaceupEx() and c:IsAllCardTypes(TYPE_NORMAL+TYPE_MONSTER)
end
-- 盖放用过滤函数：筛选卡名带有「塞尼特」（0x1eb）字段、可以盖放且为陷阱卡的卡片。
function s.setfilter(c)
	return c:IsSetCard(0x1eb) and c:IsSSetable() and c:IsType(TYPE_TRAP)
end
-- ①效果发动条件检查函数：确认存在至少 1 张可确认的通常怪兽卡，且卡组存在至少 1 张可盖放的「塞尼特」陷阱卡。
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡·墓地·场上·卡组中是否存在至少 1 张满足 s.chkfilter 的通常怪兽卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.chkfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_DECK,0,1,nil)
		-- 检查卡组中是否存在至少 1 张满足 s.setfilter 的「塞尼特」陷阱卡。
		and Duel.IsExistingMatchingCard(s.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- SelectSubGroup 的组检查函数：确保选中卡片组数量不超过可用魔陷区格数上限 ft。
function s.gcheck(g,ft)
	return g:GetCount()<=ft
end
-- ①效果处理函数：计算最多可确认并盖放的数量 ct（不超过空位 ft 且最多 2 张），先选卡确认并洗切涉及的手卡，再从卡组选相同数量的「塞尼特」陷阱卡盖放。
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔法·陷阱区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if ft<=0 then return end
	if ft>=2 then ft=2 end
	-- 获取卡组中所有可盖放的「塞尼特」陷阱卡构成卡片组 g。
	local g=Duel.GetMatchingGroup(s.setfilter,tp,LOCATION_DECK,0,nil)
	-- 获取手卡·墓地·场上·卡组中所有符合条件的通常怪兽卡构成卡片组 cg。
	local cg=Duel.GetMatchingGroup(s.chkfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_ONFIELD+LOCATION_DECK,0,nil)
	local ct=math.min(ft,g:GetCount(),cg:GetCount())
	if ct==0 then return end
	-- 向发动玩家显示选择给对方确认的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	local rg=cg:Select(tp,1,ct,nil)
	if rg:GetCount()>0 then
		local hg=rg:Filter(Card.IsLocation,nil,LOCATION_HAND+LOCATION_DECK)
		local og=rg-hg
		-- 将选自手卡·卡组的部分给对方玩家确认。
		Duel.ConfirmCards(1-tp,hg)
		-- 对选自场上·墓地的部分手动显示被选择提示动画。
		Duel.HintSelection(og)
		if hg:FilterCount(Card.IsLocation,nil,LOCATION_HAND)>0 then
			-- 因确认了手卡中的卡片，洗切自己玩家的手卡。
			Duel.ShuffleHand(tp)
		end
		if g:GetCount()>0 then
			-- 向发动玩家显示选择要盖放的卡的提示信息。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
			local sg=g:SelectSubGroup(tp,s.gcheck,false,rg:GetCount(),rg:GetCount(),ft)
			-- 防御性隐患（YGO308）：直接调用 sg:GetCount() 未先判空；虽然本函数前置 ct=math.min(ft,g:GetCount(),cg:GetCount()) 且 ft<=2、s.gcheck 仅限数量<=ft、cancelable=false 保证正常路径必有匹配不会返回 nil，但 SelectSubGroup API 在无匹配时返回 nil，建议防御性写成 if sg and sg:GetCount()>0 then。
			if sg:GetCount()>0 then
				-- 将选中的「塞尼特」陷阱卡盖放到自己场上。
				Duel.SSet(tp,sg)
			end
		end
	end
end
-- ②效果回收过滤函数：筛选属于通常怪兽且可以返回卡组的卡。
function s.tdfilter(c)
	return c:IsType(TYPE_NORMAL) and c:IsAbleToDeck()
end
-- ②效果取对象函数：检查自己墓地（排除自身）是否存在可回收的通常怪兽，让玩家选择 1～3 只为对象并登记返回卡组的操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	-- 发动检查：确认自己墓地除自身外至少存在 1 只可作为对象返回卡组的通常怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向发动玩家显示选择要返回卡组的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从自己墓地选择 1～3 只通常怪兽作为对象。
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE,0,1,3,nil)
	-- 设置操作信息：预计将选中的对象怪兽全部返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- ②效果处理函数：过滤仍与连锁相关且不受王家长眠之谷影响的墓地对象，若有则洗切返回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍保持关联的墓地对象，并经王家长眠之谷过滤。
	local g=Duel.GetTargetsRelateToChain():Filter(aux.NecroValleyFilter(aux.TRUE),nil)
	if g:GetCount()>0 then
		-- 以效果原因将满足条件的对象怪兽返回持有者卡组并洗切。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
