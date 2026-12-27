--儀水鏡の反魂術
-- 效果：
-- 选择自己场上1只水属性怪兽回到卡组，选择自己墓地存在的2只水属性怪兽加入手卡。
function c78910579.initial_effect(c)
	-- 【缺陷提示】对应效果原文：选择自己场上1只水属性怪兽回到卡组，选择自己墓地存在的2只水属性怪兽加入手卡。注意第6行e1:SetCategory仅写了CATEGORY_TOHAND，漏写了CATEGORY_TODECK。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c78910579.target)
	e1:SetOperation(c78910579.activate)
	c:RegisterEffect(e1)
end
-- 过滤条件1：表侧表示、水属性且可以返回卡组的怪兽。
function c78910579.filter1(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER) and c:IsAbleToDeck()
end
-- 过滤条件2：水属性且可以加入手卡的怪兽。
function c78910579.filter2(c)
	return c:IsAttribute(ATTRIBUTE_WATER) and c:IsAbleToHand()
end
-- 发动时点与取对象检测（target函数）：本卡不支持在已有连锁对象上复用chkc，仅检查双方指定位置是否存在满足条件的对象。
function c78910579.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己怪兽区是否存在至少1只表侧表示、水属性且能返回卡组的对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(c78910579.filter1,tp,LOCATION_MZONE,0,1,nil)
		-- 并且检查自己墓地是否存在至少2只水属性且能加入手卡的对象怪兽。
		and Duel.IsExistingTarget(c78910579.filter2,tp,LOCATION_GRAVE,0,2,nil) end
	-- 向发动玩家提示选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从自己怪兽区选择1只满足filter1的怪兽作为对象。
	local g1=Duel.SelectTarget(tp,c78910579.filter1,tp,LOCATION_MZONE,0,1,1,nil)
	-- 向发动玩家提示选择要返回手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让发动玩家从自己墓地选择2只满足filter2的怪兽作为对象。
	local g2=Duel.SelectTarget(tp,c78910579.filter2,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 设置当前连锁的操作信息：预计将g1中的1张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g1,1,0,0)
	-- 设置当前连锁的操作信息：预计将g2中的2张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g2,2,0,0)
end
-- 效果处理函数（activate）：取得发动时指定的两批对象，若场上水属性怪兽仍与效果有联系且成功返回卡组，则将墓地中仍与效果有联系的水属性怪兽加入手卡并给对方确认。
function c78910579.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的操作信息中取出预计返回卡组的对象组g1。
	local ex,g1=Duel.GetOperationInfo(0,CATEGORY_TODECK)
	-- 从当前连锁的操作信息中取出预计加入手卡的对象组g2。
	local ex,g2=Duel.GetOperationInfo(0,CATEGORY_TOHAND)
	local tc1=g1:GetFirst()
	-- 【真实缺陷/YGO402】检查tc1仍与效果有联系并将其返回卡组洗切；但e1:SetCategory(CATEGORY_TOHAND)漏写了CATEGORY_TODECK，应改为CATEGORY_TODECK+CATEGORY_TOHAND，否则依赖GetCategory()判定回卡组分类的效果或AI无法正确识别本卡。
	if tc1:IsRelateToEffect(e) and Duel.SendtoDeck(tc1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		local hg=g2:Filter(Card.IsRelateToEffect,nil,e)
		-- 将过滤后仍与效果有联系的墓地对象组hg加入持有者手卡。
		Duel.SendtoHand(hg,nil,REASON_EFFECT)
		-- 将加入手卡的卡片组hg给对方确认。
		Duel.ConfirmCards(1-tp,hg)
	end
end
