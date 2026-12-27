--彼岸の沈溺
-- 效果：
-- ①：把自己场上2只表侧表示的「彼岸」怪兽送去墓地，以场上最多3张卡为对象才能发动。那些卡破坏。
function c36006208.initial_effect(c)
	-- ①：把自己场上2只表侧表示的「彼岸」怪兽送去墓地，以场上最多3张卡为对象才能发动。那些卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c36006208.cost)
	e1:SetTarget(c36006208.target)
	e1:SetOperation(c36006208.activate)
	c:RegisterEffect(e1)
end
-- cost怪兽过滤器：筛选表侧表示且可作为cost送去墓地的「彼岸」怪兽
function c36006208.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xb1) and c:IsAbleToGraveAsCost()
end
-- 第一只cost怪兽校验函数：计算将此怪兽及其装备卡送墓后减少的可选对象数a，确保仍存在第二只满足costfilter2的「彼岸」怪兽
function c36006208.costfilter(c,rg,dg)
	local a=0
	if dg:IsContains(c) then a=1 end
	if c:GetEquipCount()==0 then return rg:IsExists(c36006208.costfilter2,1,c,a,dg) end
	local eg=c:GetEquipGroup()
	local tc=eg:GetFirst()
	while tc do
		if dg:IsContains(tc) then a=a+1 end
		tc=eg:GetNext()
	end
	return rg:IsExists(c36006208.costfilter2,1,c,a,dg)
end
-- 第二只cost怪兽校验函数：累加该怪兽及其装备卡离场减少的可选对象数a，确认场上剩余可成为对象的卡至少还有1张
function c36006208.costfilter2(c,a,dg)
	if dg:IsContains(c) then a=a+1 end
	if c:GetEquipCount()==0 then return dg:GetCount()-a>=1 end
	local eg=c:GetEquipGroup()
	local tc=eg:GetFirst()
	while tc do
		if dg:IsContains(tc) then a=a+1 end
		tc=eg:GetNext()
	end
	return dg:GetCount()-a>=1
end
-- 可破坏对象过滤器：检查卡片能否成为效果e的对象
function c36006208.tgfilter(c,e)
	return c:IsCanBeEffectTarget(e)
end
-- cost标记函数：将Label置为1以通知target函数需要先支付送墓2只「彼岸」怪兽的代价
function c36006208.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- 目标检查与发动处理函数：支付2只「彼岸」怪兽送墓代价后，选择场上1至3张卡作为破坏对象
function c36006208.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验缺少自身排除：同函数chk==0和SelectTarget均排除了e:GetHandler()（本卡自身），但此处if chkc then仅判断chkc:IsOnField()而漏了and chkc~=e:GetHandler()。当对方发动暗迁士等转移效果对象的卡片时，可能将破坏对象转移至发动中的「彼岸的沉溺」自身。应改为if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() end。
	if chkc then return chkc:IsOnField() end
	if chk==0 then
		if e:GetLabel()==1 then
			e:SetLabel(0)
			-- 收集自己怪兽区所有表侧表示且可作为cost送去墓地的「彼岸」怪兽
			local rg=Duel.GetMatchingGroup(c36006208.filter,tp,LOCATION_MZONE,0,nil)
			-- 收集双方场上除本卡以外所有可成为本效果对象的卡片
			local dg=Duel.GetMatchingGroup(c36006208.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler(),e)
			return rg:IsExists(c36006208.costfilter,1,nil,rg,dg)
		else
			-- 非cost校验路径（Label不为1）时，检查双方场上除本卡以外是否至少存在1张可成为对象的卡
			return Duel.IsExistingTarget(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler())
		end
	end
	if e:GetLabel()==1 then
		e:SetLabel(0)
		-- 收集自己怪兽区所有表侧表示且可作为cost送去墓地的「彼岸」怪兽
		local rg=Duel.GetMatchingGroup(c36006208.filter,tp,LOCATION_MZONE,0,nil)
		-- 收集双方场上除本卡以外所有可成为本效果对象的卡片
		local dg=Duel.GetMatchingGroup(c36006208.tgfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,e:GetHandler(),e)
		-- 向自己发送选择要送去墓地卡片的提示信息（第一只）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local sg1=rg:FilterSelect(tp,c36006208.costfilter,1,1,nil,rg,dg)
		local sc=sg1:GetFirst()
		local a=0
		if dg:IsContains(sc) then a=1 end
		if sc:GetEquipCount()>0 then
			local eqg=sc:GetEquipGroup()
			local tc=eqg:GetFirst()
			while tc do
				if dg:IsContains(tc) then a=a+1 end
				tc=eqg:GetNext()
			end
		end
		-- 向自己发送选择要送去墓地卡片的提示信息（第二只）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local sg2=rg:FilterSelect(tp,c36006208.costfilter2,1,1,sc,a,dg)
		sg1:Merge(sg2)
		-- 将选中的2只「彼岸」怪兽作为cost送去墓地
		Duel.SendtoGrave(sg1,REASON_COST)
	end
	-- 向自己发送选择要破坏卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 选择双方场上除本卡以外的1至3张卡作为破坏对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,3,e:GetHandler())
	-- 设置操作信息：预计破坏所选中的对象卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 效果处理函数：破坏仍与本效果相关联的所有对象卡
function c36006208.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 将仍与本效果相关联的对象卡以效果破坏
	Duel.Destroy(sg,REASON_EFFECT)
end
