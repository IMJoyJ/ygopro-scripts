--ガスタの神官 ムスト
-- 效果：
-- 可以选择自己墓地存在的1只名字带有「薰风」的怪兽回到卡组，选择场上表侧表示存在的1只怪兽把那个效果直到结束阶段时无效。这个效果1回合只能发动1次。
function c9837195.initial_effect(c)
	-- 可以选择自己墓地存在的1只名字带有「薰风」的怪兽回到卡组，选择场上表侧表示存在的1只怪兽把那个效果直到结束阶段时无效。这个效果1回合只能发动1次。（缺陷提示：e1:SetCategory仅写了CATEGORY_DISABLE，漏标了CATEGORY_TODECK，详见第37行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9837195,0))  --"效果无效化"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c9837195.target)
	e1:SetOperation(c9837195.operation)
	c:RegisterEffect(e1)
end
-- 过滤条件：筛选自己墓地中卡名带有「薰风」（0x10）且可以返回卡组的怪兽。
function c9837195.filter1(c)
	return c:IsSetCard(0x10) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- 过滤条件：筛选场上表侧表示的效果怪兽。
function c9837195.filter2(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- 效果的目标选择与发动检测函数：不能在二次取对象分支（chkc）下调用，先检查墓地与场上是否均存在可选对象。
function c9837195.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动检测：确认自己墓地存在至少1只符合filter1（可回卡组的「薰风」怪兽）的可选对象。
	if chk==0 then return Duel.IsExistingTarget(c9837195.filter1,tp,LOCATION_GRAVE,0,1,nil)
		-- 发动检测：确认双方场上存在至少1只符合filter2（表侧表示效果怪兽）的可选对象。
		and Duel.IsExistingTarget(c9837195.filter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地选择1只「薰风」怪兽作为对象并记录到变量g1。
	local g1=Duel.SelectTarget(tp,c9837195.filter1,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 提示玩家选择要无效效果的表侧表示卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从双方场上选择1只表侧表示效果怪兽作为对象并记录到变量g2。
	local g2=Duel.SelectTarget(tp,c9837195.filter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记操作信息：预计将g1中的1张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g1,1,0,0)
	-- 登记操作信息：预计将g2中的1张卡的效果无效化。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g2,1,0,0)
end
-- 效果的结算处理函数：先将墓地对象的「薰风」怪兽返回卡组洗切，再将场上对象怪兽的效果直到结束阶段时无效。
function c9837195.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁的操作信息中取出CATEGORY_TODECK对应的卡片组记为g1。
	local ex,g1=Duel.GetOperationInfo(0,CATEGORY_TODECK)
	-- 从当前连锁的操作信息中取出CATEGORY_DISABLE对应的卡片组记为g2。
	local ex,g2=Duel.GetOperationInfo(0,CATEGORY_DISABLE)
	if g1:GetFirst():IsRelateToEffect(e) then
		-- 【缺陷警告 / YGO402 确认属真实缺陷】将对象怪兽g1返回持有者卡组并洗切；但e1的SetCategory只设置了CATEGORY_DISABLE而未包含CATEGORY_TODECK，与target中登记的SetOperationInfo及本行实际操作不一致，可能导致依赖IsHasCategory(CATEGORY_TODECK)的效果判定出错，应改为e1:SetCategory(CATEGORY_TODECK+CATEGORY_DISABLE)。
		Duel.SendtoDeck(g1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
	local tc=g2:GetFirst()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 把那个效果直到结束阶段时无效（为对象怪兽tc赋予EFFECT_DISABLE，重置条件为离开状态/变更表示形式或到结束阶段）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 把那个效果直到结束阶段时无效（为对象怪兽tc赋予EFFECT_DISABLE_EFFECT，重置条件为标准事件或结束阶段；缺少SetValue(RESET_TURN_SET)，详见第48行说明）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【缺陷警告 / YGO307 确认属真实缺陷】设置单卡效果无效化代码EFFECT_DISABLE_EFFECT，但缺少e2:SetValue(RESET_TURN_SET)；根据ocgcore源码processor.cpp:2067，派生EFFECT_DISABLE_CHAIN的reset_flag为RESET_EVENT | deffect->get_value()，缺失该值会导致目标怪兽先发动效果再被盖为里侧表示时，其已发动连锁的无效状态无法按规则在里侧时正确重置，应补充e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
