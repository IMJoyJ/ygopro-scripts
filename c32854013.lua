--猛突進
-- 效果：
-- 选择自己场上表侧表示存在的1只兽族怪兽破坏，选择对方场上存在的1只怪兽回到卡组。
function c32854013.initial_effect(c)
	-- 选择自己场上表侧表示存在的1只兽族怪兽破坏，选择对方场上存在的1只怪兽回到卡组。【脚本缺陷：e1:SetCategory(CATEGORY_TODECK) 遗漏了 CATEGORY_DESTROY，应改为 CATEGORY_DESTROY+CATEGORY_TODECK；否则依赖 IsHasCategory(CATEGORY_DESTROY) 的效果判定或静态检查会漏判该效果含破坏分类】
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c32854013.target)
	e1:SetOperation(c32854013.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示的兽族怪兽
function c32854013.dfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_BEAST)
end
-- 发动检测与取对象函数：本效果不能用于同一连锁的对象变更检查（chkc 返回 false）；发动时检查自己场上是否有表侧表示兽族怪兽且对方场上是否有能返回卡组的怪兽，随后依次选取这两个对象
function c32854013.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己场上是否存在至少1只表侧表示且能成为效果对象的兽族怪兽
	if chk==0 then return Duel.IsExistingTarget(c32854013.dfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 并且检查对方场上是否存在至少1只能够返回卡组且能成为效果对象的怪兽
		and Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,nil) end
	-- 向控制者提示“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从自己场上选择1只表侧表示的兽族怪兽作为第1个效果对象
	local g1=Duel.SelectTarget(tp,c32854013.dfilter,tp,LOCATION_MZONE,0,1,1,nil)
	e:SetLabelObject(g1:GetFirst())
	-- 向控制者提示“请选择要返回卡组的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从对方场上选择1只能够返回卡组的怪兽作为第2个效果对象
	local g2=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预定破坏 g1 中的1张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,1,0,0)
	-- 设置操作信息：预定将 g2 中的1张卡返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g2,1,0,0)
end
-- 效果处理函数：取出第1个对象（tc1）和第2个对象（tc2），确认 tc1 仍与效果关联且仍是表侧表示的兽族怪兽后将其破坏；若成功破坏且 tc2 仍与效果关联，则将 tc2 返回卡组并洗牌
function c32854013.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc1=e:GetLabelObject()
	-- 获取当前连锁的全部对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc2=g:GetFirst()
	if tc2==tc1 then tc2=g:GetNext() end
	-- 确认 tc1 仍与效果关联且仍满足表侧表示兽族怪兽条件，并尝试以效果破坏 tc1；若成功破坏且 tc2 仍与效果关联，则继续执行后续处理。【脚本缺陷 / YGO402：此处调用了 Duel.Destroy，但 e1:SetCategory 仅写了 CATEGORY_TODECK、遗漏了 CATEGORY_DESTROY（尽管 target 中已设 SetOperationInfo）；依赖 IsHasCategory(CATEGORY_DESTROY) 的效果检测会漏判，应补为 e1:SetCategory(CATEGORY_DESTROY+CATEGORY_TODECK)】
	if tc1:IsRelateToEffect(e) and c32854013.dfilter(tc1) and Duel.Destroy(tc1,REASON_EFFECT)~=0 and tc2:IsRelateToEffect(e) then
		-- 将 tc2 返回持有者卡组并洗牌
		Duel.SendtoDeck(tc2,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
