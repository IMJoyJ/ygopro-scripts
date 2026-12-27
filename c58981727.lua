--妖仙獣 侍郎風
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有其他的「妖仙兽」卡存在，这张卡召唤成功的场合才能发动。从卡组把1只「妖仙兽」灵摆怪兽加入手卡。
-- ②：以自己场上1张「妖仙兽」卡为对象才能发动。从卡组把1张「妖仙乡的眩晕风」或者「妖仙大旋风」在自己的魔法与陷阱区域表侧表示放置，作为对象的卡回到持有者卡组。
-- ③：这张卡召唤的回合的结束阶段发动。这张卡回到持有者手卡。
function c58981727.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上有其他的「妖仙兽」卡存在，这张卡召唤成功的场合才能发动。从卡组把1只「妖仙兽」灵摆怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,58981727)
	e1:SetCondition(c58981727.thcon)
	e1:SetTarget(c58981727.thtg)
	e1:SetOperation(c58981727.thop)
	c:RegisterEffect(e1)
	-- ②：以自己场上1张「妖仙兽」卡为对象才能发动。从卡组把1张「妖仙乡的眩晕风」或者「妖仙大旋风」在自己的魔法与陷阱区域表侧表示放置，作为对象的卡回到持有者卡组。（缺陷：e2漏设SetCategory(CATEGORY_TODECK)，虽然tftg已调用SetOperationInfo，但依赖Effect:IsHasCategory(CATEGORY_TODECK)的判定会失效，应补上e2:SetCategory(CATEGORY_TODECK)）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,58981728)
	e2:SetTarget(c58981727.tftg)
	e2:SetOperation(c58981727.tfop)
	c:RegisterEffect(e2)
	-- ③：这张卡召唤的回合的结束阶段发动。这张卡回到持有者手卡。（此处在召唤成功时注册一个不入连锁、不会被无效的持续触发，用于登记结束阶段回手效果）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetOperation(c58981727.regop)
	c:RegisterEffect(e3)
end
-- 过滤函数：判定卡片是否为表侧表示的「妖仙兽」卡
function c58981727.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xb3)
end
-- ①效果的发动条件函数：检查自己场上是否存在除自身以外的表侧表示「妖仙兽」卡
function c58981727.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上（怪兽区与魔陷区）是否存在至少1张除这张卡以外的符合cfilter条件的卡
	return Duel.IsExistingMatchingCard(c58981727.cfilter,tp,LOCATION_ONFIELD,0,1,e:GetHandler())
end
-- 过滤函数：判定卡片是否为可以加入手卡的「妖仙兽」灵摆怪兽
function c58981727.thfilter(c)
	return c:IsSetCard(0xb3) and c:IsType(TYPE_PENDULUM) and c:IsAbleToHand()
end
-- ①效果的Target函数：发动时检查卡组是否存在可检索的「妖仙兽」灵摆怪兽，并设置检索加入手卡的操作信息
function c58981727.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己卡组中至少存在1张满足thfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c58981727.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：预期从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的Operation函数：让玩家从卡组选择1只「妖仙兽」灵摆怪兽加入手卡并给对方确认
function c58981727.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己显示选择提示文字：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己从卡组选择1张符合thfilter条件的卡
	local g=Duel.SelectMatchingCard(tp,c58981727.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的卡加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 过滤函数：判定卡片是否为可以返回卡组的表侧表示「妖仙兽」卡
function c58981727.tdfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xb3) and c:IsAbleToDeck()
end
-- 过滤函数：判定卡片是否为未被禁止的「妖仙乡的眩晕风」或「妖仙大旋风」
function c58981727.tffilter(c)
	return c:IsCode(62681049,79861914) and not c:IsForbidden()
end
-- ②效果的Target函数：校验目标合法性，并在发动时检查魔陷区空位、可选的「妖仙兽」对象及卡组可放置的目标魔陷
function c58981727.tftg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsOnField() and c58981727.tdfilter(chkc) end
	-- 发动可行性检查：确认自己魔法与陷阱区域至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认自己场上至少存在1张可作为对象的表侧表示「妖仙兽」卡
		and Duel.IsExistingTarget(c58981727.tdfilter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 确认自己卡组至少存在1张未被禁止的「妖仙乡的眩晕风」或「妖仙大旋风」
		and Duel.IsExistingMatchingCard(c58981727.tffilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向自己显示选择提示文字：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让自己选择自己场上1张符合tdfilter条件的卡作为效果对象
	local g=Duel.SelectTarget(tp,c58981727.tdfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 设置连锁操作信息：预期将作为对象的1张卡返回卡组（CATEGORY_TODECK）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- ②效果的Operation函数：检查魔陷区空位后从卡组把1张指定魔陷表侧放置到自己魔陷区，随后将仍与效果有联系的对象卡洗回持有者卡组
function c58981727.tfop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己魔法与陷阱区域已无可用空位则直接终止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向自己显示选择提示文字：请选择要放置到场上的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 让自己从卡组选择1张符合tffilter条件的卡并取出该卡对象
	local sc=Duel.SelectMatchingCard(tp,c58981727.tffilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if sc then
		-- 将选中的卡以表侧表示移动到自己魔法与陷阱区域并启用其效果
		Duel.MoveToField(sc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		-- 获取②效果在发动时所选取的第一个对象卡
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 以效果原因将作为对象的卡返回持有者卡组并洗牌（缺陷[YGO402]：效果e2未调用SetCategory(CATEGORY_TODECK)，虽在tftg中设置了SetOperationInfo，但Effect自身缺少CATEGORY_TODECK分类，会导致依赖Effect:IsHasCategory(CATEGORY_TODECK)的判定遗漏，应补充e2:SetCategory(CATEGORY_TODECK)）
			Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
-- 召唤成功时触发的不入连锁处理：为这张卡动态注册一个仅限本回合结束阶段、在怪兽区必发的回手诱发效果
function c58981727.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ③：这张卡召唤的回合的结束阶段发动。这张卡回到持有者手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetTarget(c58981727.rettg)
	e1:SetOperation(c58981727.retop)
	e1:SetReset(RESET_EVENT+0x1ec0000+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
end
-- ③效果的Target函数：必发效果直接通过发动检查，并设置将自身返回手卡的操作信息
function c58981727.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：预期将这张卡自身返回手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ③效果的Operation函数：若这张卡仍与效果有联系，则将其返回持有者手卡
function c58981727.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以效果原因将这张卡自身返回持有者手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
