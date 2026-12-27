--ヒドゥン・ショット
-- 效果：
-- ①：把自己墓地最多2只「疾行机人」怪兽除外，以除外数量的场上的卡为对象才能发动。那些卡破坏。
function c15609017.initial_effect(c)
	-- ①：把自己墓地最多2只「疾行机人」怪兽除外，以除外数量的场上的卡为对象才能发动。那些卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c15609017.cost)
	e1:SetTarget(c15609017.target)
	e1:SetOperation(c15609017.activate)
	c:RegisterEffect(e1)
end
-- 在发动检查阶段设置 Label=1 作为标记，用于通知 target 函数本次调用需要一并执行 cost 与对象数量联动校验。
function c15609017.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- 筛选自己墓地中可以作为代价除外的「疾行机人」怪兽。
function c15609017.costfilter(c)
	return c:IsSetCard(0x2016) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- 对象转移校验与发动时处理：检查墓地是否有可除外的「疾行机人」怪兽及场上除本卡外是否有可选对象；发动时先根据场上可选对象上限（最多2张）除外1~rt只墓地「疾行机人」怪兽，再以等量的场上其他卡为破坏对象。
function c15609017.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷YGO304】对象转移校验仅判断 chkc:IsOnField()，漏写了自身排除条件（chkc~=e:GetHandler()）。同函数第28行 IsExistingTarget、第32行 GetTargetCount 与第39行 SelectTarget 均已排除 e:GetHandler()（通常陷阱发动时不能以自身为对象），缺少自身排除会导致《暗迁士 黑曜》等转移对象效果处理时错误地把对象转移到本卡自身；应改为 if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() end。
	if chkc then return chkc:IsOnField() end
	if chk==0 then
		if e:GetLabel()==1 then
			e:SetLabel(0)
			-- 发动时检查自己墓地是否存在至少1只满足 costfilter 条件的「疾行机人」怪兽。
			return Duel.IsExistingMatchingCard(c15609017.costfilter,tp,LOCATION_GRAVE,0,1,nil)
				-- 发动时检查场上（除本卡外）是否存在至少1张可成为对象的卡。
				and Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler())
		else return false end
	end
	e:SetLabel(0)
	-- 统计场上（除本卡外）当前可成为本效果对象的卡片数量，用于限制最多能作为代价除外的怪兽数量。
	local rt=Duel.GetTargetCount(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler())
	if rt>2 then rt=2 end
	-- 向自己发送选择要除外的卡的提示信息（HINTMSG_REMOVE）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己从自己墓地选择1至rt张可除外的「疾行机人」怪兽作为代价。
	local cg=Duel.SelectMatchingCard(tp,c15609017.costfilter,tp,LOCATION_GRAVE,0,1,rt,nil)
	local ct=cg:GetCount()
	-- 将选中的墓地「疾行机人」怪兽表侧除外以支付发动代价（REASON_COST）。
	Duel.Remove(cg,POS_FACEUP,REASON_COST)
	-- 向自己发送选择要破坏的卡的提示信息（HINTMSG_DESTROY）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在场上（除本卡外）选择与除外数量 ct 相等的卡作为本效果的破坏对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,ct,ct,e:GetHandler())
	-- 设置本次连锁的操作信息：预计破坏所选的 g 卡片组（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 效果处理：从当前连锁对象中筛出仍与本效果保持联系的卡并将其破坏。
function c15609017.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁登记的全部对象卡片组（CHAININFO_TARGET_CARDS）。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 将仍与本效果有联系的对象卡以效果破坏（REASON_EFFECT）。
	Duel.Destroy(sg,REASON_EFFECT)
end
