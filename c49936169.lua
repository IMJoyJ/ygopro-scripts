--U.A.ロッカールーム
-- 效果：
-- 这个卡名在规则上也当作「方程式运动员」卡使用。这个卡名的卡在1回合只能发动1张。
-- ①：以自己的场上·墓地1只「超级运动员」怪兽或者「方程式运动员」怪兽为对象才能发动。那只怪兽回到持有者手卡，自己回复500基本分。那之后，以下效果可以适用。
-- ●手卡的「超级运动员」怪兽或者「方程式运动员」怪兽任意数量给对方观看，回到卡组洗切。那之后，自己从卡组抽出回到卡组的数量。
function c49936169.initial_effect(c)
	-- 这个卡名在规则上也当作「方程式运动员」卡使用。这个卡名的卡在1回合只能发动1张。①：以自己的场上·墓地1只「超级运动员」怪兽或者「方程式运动员」怪兽为对象才能发动。那只怪兽回到持有者手卡，自己回复500基本分。那之后，以下效果可以适用。●手卡的「超级运动员」怪兽或者「方程式运动员」怪兽任意数量给对方观看，回到卡组洗切。那之后，自己从卡组抽出回到卡组的数量。【真实缺陷/YGO402】效果 e1 的 SetCategory 仅设置了 CATEGORY_TOHAND+CATEGORY_RECOVER+CATEGORY_DRAW，遗漏了 CATEGORY_TODECK（后续适用效果包含回到卡组洗切），会导致依赖类别检测的效果/连锁无法正确识别本卡包含回卡组效果
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_RECOVER+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,49936169+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c49936169.target)
	e1:SetOperation(c49936169.activate)
	c:RegisterEffect(e1)
end
-- 取对象过滤函数：属于「超级运动员」(0xb2)或「方程式运动员」(0x107)字段、是怪兽、可返回手卡，且在场上表侧表示或位于墓地
function c49936169.filter(c)
	return c:IsSetCard(0xb2,0x107) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
		and (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE))
end
-- 发动目标函数：检查并选择自己场上·墓地1只符合条件的怪兽作为对象，设置回手与回复500基本分的操作信息
function c49936169.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and c49936169.filter(chkc) end
	-- 发动条件检查：判断自己场上或墓地是否存在至少1只符合条件的「超级运动员」/「方程式运动员」怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c49936169.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送提示信息：请选择要返回手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让自己在怪兽区与墓地选择1只符合条件的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c49936169.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
	-- 登记操作信息：预计将对象怪兽1张返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 将回复数值500存入连锁的目标参数
	Duel.SetTargetParam(500)
	-- 登记操作信息：预计让自己回复500基本分
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,500)
end
-- 回卡组过滤函数：属于「超级运动员」(0xb2)或「方程式运动员」(0x107)字段、是怪兽、非公开状态且可以返回卡组
function c49936169.cfilter(c)
	return c:IsSetCard(0xb2,0x107) and c:IsType(TYPE_MONSTER) and not c:IsPublic() and c:IsAbleToDeck()
end
-- 效果处理函数：将对象怪兽回手并回复基本分；若成功则可选将手卡任意数量本家怪兽给对方观看后回卡组洗切并抽出相同数量
function c49936169.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 将对象怪兽以效果返回持有者手卡，并确认其实际移动且当前位于手卡
	if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
		-- 读取连锁目标参数中记录的基本分回复数值（500）
		local d=Duel.GetChainInfo(0,CHAININFO_TARGET_PARAM)
		-- 让自己以效果回复对应数值的基本分，若未实际回复（如回复量<=0）则结束后续处理
		if Duel.Recover(tp,d,REASON_EFFECT)<=0 then return end
		-- 获取自己手卡中所有未公开且可返回卡组的「超级运动员」/「方程式运动员」怪兽
		local tg=Duel.GetMatchingGroup(c49936169.cfilter,tp,LOCATION_HAND,0,nil)
		-- 若存在可展示回卡组的手卡、自己可以抽卡且玩家选择“是”，则继续适用后续效果；否则结束处理
		if #tg<=0 or not Duel.IsPlayerCanDraw(tp) or not Duel.SelectYesNo(tp,aux.Stringid(49936169,0)) then return end  --"是否选手卡回到卡组并抽卡？"
		-- 中断当前效果处理，使后续回卡组操作与前段回手·回复视为不同时处理
		Duel.BreakEffect()
		-- 向自己玩家发送提示信息：请选择要返回卡组的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让自己从手卡选择1至63张符合条件的怪兽（对应任意数量）
		local g=Duel.SelectMatchingCard(tp,c49936169.cfilter,tp,LOCATION_HAND,0,1,63,nil)
		if g:GetCount()==0 then return end
		-- 将选中的手卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
		-- 【真实缺陷/YGO402】此处调用了 Duel.SendtoDeck 将展示的手卡洗回卡组，但 initial_effect 中 e1:SetCategory(...) 遗漏了 CATEGORY_TODECK（仅含 TOHAND+RECOVER+DRAW），且 target 也未登记 CATEGORY_TODECK 的操作信息，会导致检测回卡组效果的规则/连锁判断漏判；应在 e1:SetCategory 中补上 CATEGORY_TODECK
		local ct=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		-- 手动洗切自己的卡组
		Duel.ShuffleDeck(tp)
		if ct>0 then
			-- 中断当前效果处理，使后续抽卡与回卡组视为不同时处理
			Duel.BreakEffect()
			-- 自己从卡组抽出数量等于实际回到卡组张数的卡
			Duel.Draw(tp,ct,REASON_EFFECT)
		end
	end
end
