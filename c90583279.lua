--八雷天神
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：这张卡可以把自己墓地1只等级或者阶级是8的怪兽除外，从手卡特殊召唤。
-- ②：以自己墓地1只等级或者阶级是8的仪式·融合·同调·超量怪兽为对象才能发动。那只怪兽回到卡组。那之后，回去的怪兽种类的以下效果适用。
-- ●仪式·融合：自己从卡组抽1张。
-- ●同调·超量：这张卡的攻击力上升1000。
function c90583279.initial_effect(c)
	-- ①：这张卡可以把自己墓地1只等级或者阶级是8的怪兽除外，从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c90583279.spcon)
	e1:SetTarget(c90583279.sptg)
	e1:SetOperation(c90583279.spop)
	c:RegisterEffect(e1)
	-- ②：以自己墓地1只等级或者阶级是8的仪式·融合·同调·超量怪兽为对象才能发动。那只怪兽回到卡组。那之后，回去的怪兽种类的以下效果适用。●仪式·融合：自己从卡组抽1张。●同调·超量：这张卡的攻击力上升1000。（真实缺陷[YGO316]：e2的SetCategory仅写了CATEGORY_LEAVE_GRAVE+CATEGORY_TODECK，漏标了CATEGORY_DRAW，与s.tdtg中对仪式/融合怪兽声明CATEGORY_DRAW的操作信息不一致）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_LEAVE_GRAVE+CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,90583279)
	e2:SetTarget(c90583279.tdtg)
	e2:SetOperation(c90583279.tdop)
	c:RegisterEffect(e2)
end
-- 定义①效果的除外代价过滤函数：筛选等级或阶级为8且可以作为代价除外的怪兽。
function c90583279.spfilter(c)
	return (c:IsLevel(8) or c:IsRank(8)) and c:IsAbleToRemoveAsCost()
end
-- 定义①效果的特殊召唤条件函数：检查玩家自己场上是否有空闲怪兽区域且墓地存在满足spfilter条件的怪兽。
function c90583279.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上是否至少有1个可用的怪兽区域。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只等级或阶级为8且可作为代价除外的怪兽。
		and Duel.IsExistingMatchingCard(c90583279.spfilter,tp,LOCATION_GRAVE,0,1,nil)
end
-- 定义①效果的目标选择函数：从自己墓地获取符合spfilter条件的卡并提示玩家选择1只除外，若成功选择则存入LabelObject并返回true。
function c90583279.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己墓地中所有满足等级或阶级为8且可作为代价除外的怪兽群组。
	local g=Duel.GetMatchingGroup(c90583279.spfilter,tp,LOCATION_GRAVE,0,nil)
	-- 向自己发出选择提示，要求选择要从墓地除外的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 定义①效果的结算操作函数：取出预先选定的怪兽并将其表侧除外以完成特殊召唤手续。
function c90583279.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 将选中的墓地怪兽以表侧表示除外，原因标记为特殊召唤手续。
	Duel.Remove(g,POS_FACEUP,REASON_SPSUMMON)
end
-- 定义②效果的取对象过滤函数：筛选可返回卡组的8星仪式/融合/同调怪兽或8阶超量怪兽，且若是仪式/融合怪兽则需满足自己当前能抽1张卡的条件。
function c90583279.tdfilter(c,tp)
	return c:IsAbleToDeck()
		and ((c:IsType(TYPE_RITUAL+TYPE_FUSION+TYPE_SYNCHRO) and c:IsLevel(8))
			or (c:IsType(TYPE_XYZ) and c:IsRank(8)))
		-- 校验抽卡条件或属于同调·超量分支：仪式·融合怪兽必须满足自己能抽1张卡，同调·超量怪兽则不受抽卡限制约束。
		and (Duel.IsPlayerCanDraw(tp,1) or c:IsType(TYPE_SYNCHRO+TYPE_XYZ))
end
-- 定义②效果的发动目标函数：检查并选取自己墓地1只符合tdfilter条件的怪兽作为对象，声明回卡组操作信息，若对象是仪式或融合怪兽则额外声明抽卡操作信息。
function c90583279.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c90583279.tdfilter(chkc,tp) end
	-- 检查发动条件：自己墓地是否存在至少1只可作为②效果对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c90583279.tdfilter,tp,LOCATION_GRAVE,0,1,nil,tp) end
	-- 向自己发出选择提示，要求选择要返回卡组的墓地怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己墓地选择1只符合条件的怪兽作为②效果的发动对象。
	local g=Duel.SelectTarget(tp,c90583279.tdfilter,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 设置②效果的操作信息：将选中的对象怪兽返回卡组或额外卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	if g:GetFirst():IsType(TYPE_RITUAL+TYPE_FUSION) then
		-- 设置②效果的操作信息：准备抽1张卡。（真实缺陷[YGO316]：此处声明了CATEGORY_DRAW，但e2:SetCategory未包含CATEGORY_DRAW，会导致依赖Effect.GetCategory检测抽卡分类的效果或AI漏判；应将e2:SetCategory改为CATEGORY_LEAVE_GRAVE+CATEGORY_TODECK+CATEGORY_DRAW）
		Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
	end
end
-- 定义②效果的结算操作函数：将对象怪兽返回卡组或额外卡组并确认其确实回到了对应位置，随后依据其种类执行抽1张卡或自身攻击力上升1000的处理。
function c90583279.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽是否仍与效果有联系，并将其洗回持有者卡组或返回额外卡组且确认实际操作成功。
	if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
		and ((tc:IsType(TYPE_RITUAL) and tc:IsLocation(LOCATION_DECK))
			or (tc:IsType(TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ) and tc:IsLocation(LOCATION_EXTRA))) then
		if tc:IsType(TYPE_RITUAL+TYPE_FUSION) then
			-- 中断当前效果，使回卡组与随后的洗卡/抽卡视为不同时处理。
			Duel.BreakEffect()
			-- 洗切自己的卡组。
			Duel.ShuffleDeck(tp)
			-- 自己以效果为原因从卡组抽1张卡。
			Duel.Draw(tp,1,REASON_EFFECT)
		end
		if tc:IsType(TYPE_SYNCHRO+TYPE_XYZ)
			and c:IsFaceup() and c:IsRelateToEffect(e) then
			-- 中断当前效果，使回额外卡组与随后的攻击力上升视为不同时处理。
			Duel.BreakEffect()
			-- ●同调·超量：这张卡的攻击力上升1000。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(1000)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
		end
	end
end
