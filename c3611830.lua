--創聖魔導王 エンディミオン
-- 效果：
-- ←8 【灵摆】 8→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：把自己场上6个魔力指示物取除才能发动。灵摆区域的这张卡特殊召唤。那之后，选最多有自己场上的可以放置魔力指示物的卡数量的场上的卡破坏，破坏数量的魔力指示物给这张卡放置。
-- 【怪兽效果】
-- ①：1回合1次，魔法·陷阱卡的效果发动时才能发动。选自己场上1张有魔力指示物放置的卡回到持有者手卡，那个发动无效并破坏。那之后，可以把回到手卡的那张卡放置的数量的魔力指示物给这张卡放置。
-- ②：有魔力指示物放置的这张卡不会成为对方的效果的对象，不会被对方的效果破坏。
-- ③：有魔力指示物放置的这张卡被战斗破坏时才能发动。从卡组把1张通常魔法卡加入手卡。
function c3611830.initial_effect(c)
	-- 为灵摆怪兽注册通用灵摆属性（灵摆召唤及作为魔法卡在灵摆区域的发动）
	aux.EnablePendulumAttribute(c)
	c:EnableCounterPermit(0x1)
	-- 【灵摆效果】①：把自己场上6个魔力指示物取除才能发动。灵摆区域的这张卡特殊召唤。那之后，选最多有自己场上的可以放置魔力指示物的卡数量的场上的卡破坏，破坏数量的魔力指示物给这张卡放置。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3611830,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY+CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,3611830)
	e1:SetCost(c3611830.descost)
	e1:SetTarget(c3611830.destg)
	e1:SetOperation(c3611830.desop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】①：1回合1次，魔法·陷阱卡的效果发动时才能发动。选自己场上1张有魔力指示物放置的卡回到持有者手卡，那个发动无效并破坏。那之后，可以把回到手卡的那张卡放置的数量的魔力指示物给这张卡放置。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(3611830,1))
	e2:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c3611830.negcon)
	e2:SetTarget(c3611830.negtg)
	e2:SetOperation(c3611830.negop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】②：有魔力指示物放置的这张卡不会成为对方的效果的对象（e3通过ctcon与aux.tgoval实现）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c3611830.ctcon)
	-- 设置值函数为aux.tgoval，限定仅对方控制的效果不能以这张卡为对象
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
	-- 【怪兽效果】②：不会被对方的效果破坏。（e4通过ctcon与aux.indoval实现）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c3611830.ctcon)
	-- 设置值函数为aux.indoval，限定仅对方控制的效果不能破坏这张卡
	e4:SetValue(aux.indoval)
	c:RegisterEffect(e4)
	-- 为怪兽③效果辅助记录离场前的魔力指示物数量（e5在即将离场时触发并存入Label）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_LEAVE_FIELD_P)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetOperation(c3611830.regop)
	c:RegisterEffect(e5)
	-- 【怪兽效果】③：有魔力指示物放置的这张卡被战斗破坏时才能发动。从卡组把1张通常魔法卡加入手卡。
	local e6=Effect.CreateEffect(c)
	e6:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_BATTLE_DESTROYED)
	e6:SetCondition(c3611830.thcon)
	e6:SetTarget(c3611830.thtg)
	e6:SetOperation(c3611830.thop)
	e6:SetLabelObject(e5)
	c:RegisterEffect(e6)
end
c3611830.mentioned_counter={
	[0x1]=true,
}
-- 灵摆效果（e1）的发动代价函数：检查并从自己场上取除6个魔力指示物
function c3611830.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查能否从自己场上以REASON_COST取除6个魔力指示物
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x1,6,REASON_COST) end
	-- 从自己场上取除6个魔力指示物作为发动代价
	Duel.RemoveCounter(tp,1,0,0x1,6,REASON_COST)
end
-- 过滤器：筛选可以放置魔力指示物的卡片
function c3611830.cfilter(c)
	return c:IsCanHaveCounter(0x1)
end
-- 灵摆效果（e1）的目标检查与操作信息设置函数
function c3611830.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否有空位且这张卡可以从灵摆区特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查是否可以给这张卡放置魔力指示物
		and Duel.IsCanAddCounter(tp,0x1,1,c) end
	-- 获取双方场上所有卡片作为可能被破坏的候选集合
	local g=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 设置操作信息：预计破坏场上的卡片
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置操作信息：预计特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 灵摆效果（e1）的效果处理函数：特殊召唤自身后按可放魔力指示物的卡数选卡破坏并放置破坏数量的魔力指示物
function c3611830.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若仍与效果相关联且成功特殊召唤自身到自己怪兽区，则继续执行后续破坏与放指示物处理
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 统计自己场上可以放置魔力指示物的卡片数量
		local ct=Duel.GetMatchingGroupCount(c3611830.cfilter,tp,LOCATION_ONFIELD,0,nil)
		if ct==0 then return end
		-- 中断当前效果（视为不同时处理），之后再进行破坏
		Duel.BreakEffect()
		-- 向自己发送选择要破坏卡片的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让玩家从双方场上选择1至ct张要破坏的卡片
		local g=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,ct,nil)
		-- 为所选卡片播放被选中的提示动画
		Duel.HintSelection(g)
		-- 以效果破坏所选卡片并记录实际破坏数量oc
		local oc=Duel.Destroy(g,REASON_EFFECT)
		if oc==0 then return end
		e:GetHandler():AddCounter(0x1,oc)
	end
end
-- 怪兽①效果（e2）的发动条件函数
function c3611830.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	-- 确认发动的连锁是魔法·陷阱卡的效果且其发动可以被无效
	return re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
-- 怪兽①效果弹手卡过滤器：筛选有魔力指示物放置且可以返回手卡的卡
function c3611830.thfilter(c)
	return c:GetCounter(0x1)>0 and c:IsAbleToHand()
end
-- 怪兽①效果（e2）的目标检查与操作信息设置函数
function c3611830.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1张有魔力指示物放置且可返回手卡的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c3611830.thfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 设置操作信息：预计无效对方的魔法·陷阱卡发动
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置操作信息：若对方源卡可被破坏且相关联，则预计将其破坏
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
	-- 设置操作信息：预计将自己场上1张卡返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_ONFIELD)
end
-- 怪兽①效果（e2）的效果处理函数：弹回有魔力指示物的卡，无效并破坏对方发动，之后可选放置等量魔力指示物
function c3611830.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向自己发送选择要返回手卡卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从自己场上选择1张有魔力指示物放置的卡
	local g=Duel.SelectMatchingCard(tp,c3611830.thfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	local count=tc:GetCounter(0x1)
	-- 【脚本缺陷/YGO402】分类漏标：e2的negop在此处执行了Duel.SendtoHand(tc,nil,REASON_EFFECT)且negtg中已设置CATEGORY_TOHAND的OperationInfo，但第25行e2:SetCategory仅声明了CATEGORY_NEGATE+CATEGORY_DESTROY，漏掉了CATEGORY_TOHAND。这会导致检测回手效果分类的判定不准确，应补充为CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_TOHAND。
	if Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) and Duel.NegateActivation(ev)
		-- 确认源卡仍与该效果相关联并执行破坏，破坏成功则进入可选放置魔力指示物步骤
		and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)>0 then
		-- 若本卡仍与效果相关联，询问玩家是否将刚才回到手卡的卡片上的魔力指示物数量放置到这张卡上
		if c:IsRelateToEffect(e) and Duel.SelectYesNo(tp,aux.Stringid(3611830,2)) then  --"是否放置魔力指示物？"
			-- 中断当前效果（视为不同时处理），之后再给这张卡放置魔力指示物
			Duel.BreakEffect()
			c:AddCounter(0x1,count)
		end
	end
end
-- 抗性条件函数（e3/e4共用）：当这张卡上至少有1个魔力指示物时返回true
function c3611830.ctcon(e)
	return e:GetHandler():GetCounter(0x1)>0
end
-- 离场前记录函数（e5）：将这张卡离场瞬间的魔力指示物数量存入e:SetLabel
function c3611830.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetCounter(0x1)
	e:SetLabel(ct)
end
-- 怪兽③效果（e6）的发动条件函数：离场前记录的魔力指示物数量大于0且被战斗破坏
function c3611830.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabelObject():GetLabel()
	return ct>0 and c:IsReason(REASON_BATTLE)
end
-- 通常魔法过滤器：筛选类型为纯通常魔法（GetType()==TYPE_SPELL）且可加入手卡的卡
function c3611830.thfilter1(c)
	return c:GetType()==TYPE_SPELL and c:IsAbleToHand()
end
-- 怪兽③效果（e6）的目标检查与操作信息设置函数
function c3611830.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查卡组中是否存在至少1张可加入手卡的通常魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c3611830.thfilter1,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 怪兽③效果（e6）的效果处理函数：从卡组选1张通常魔法卡加入手卡并展示给对方确认
function c3611830.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择要加入手卡卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从卡组选择1张通常魔法卡
	local g=Duel.SelectMatchingCard(tp,c3611830.thfilter1,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选通常魔法卡加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的那张卡
		Duel.ConfirmCards(1-tp,g)
	end
end
