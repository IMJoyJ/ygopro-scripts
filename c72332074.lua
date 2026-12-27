--超量必殺アルファンボール
-- 效果：
-- ①：自己场上有「超级量子战士」怪兽3种类以上存在的场合才能发动。对方场上的卡全部回到持有者卡组。那之后，对方从额外卡组把1只怪兽无视召唤条件特殊召唤。
-- ②：从自己墓地把这张卡和1只「超级量子妖精 阿尔方」除外才能发动。从卡组把1张「超级量子机舰 炎磁大母舰」发动。
function c72332074.initial_effect(c)
	-- 在卡上登记相关卡名列表：记录「超级量子妖精 阿尔方」（58753372）与「超级量子机舰 炎磁大母舰」（10424147）。
	aux.AddCodeList(c,58753372,10424147)
	-- ①：自己场上有「超级量子战士」怪兽3种类以上存在的场合才能发动。对方场上的卡全部回到持有者卡组。那之后，对方从额外卡组把1只怪兽无视召唤条件特殊召唤。【脚本缺陷/YGO354】第44行纯额外特召前误用GetLocationCount(MZONE)。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(72332074,0))  --"回到卡组"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c72332074.condition)
	e1:SetTarget(c72332074.target)
	e1:SetOperation(c72332074.activate)
	c:RegisterEffect(e1)
	-- ②：从自己墓地把这张卡和1只「超级量子妖精 阿尔方」除外才能发动。从卡组把1张「超级量子机舰 炎磁大母舰」发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(72332074,1))  --"发动场地"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(c72332074.actcost)
	e2:SetTarget(c72332074.acttg)
	e2:SetOperation(c72332074.actop)
	c:RegisterEffect(e2)
end
-- 发动条件过滤函数：表侧表示且卡名含有「超级量子战士」。
function c72332074.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x10dc)
end
-- ①效果的发动条件函数：统计己方怪兽区表侧「超级量子战士」怪兽的卡名种类数是否达到3种以上。
function c72332074.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取己方怪兽区所有符合条件的「超级量子战士」怪兽组。
	local g=Duel.GetMatchingGroup(c72332074.cfilter,tp,LOCATION_MZONE,0,nil)
	return g:GetClassCount(Card.GetCode)>=3
end
-- ①效果的目标检查函数。
function c72332074.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上是否存在至少1张可返回卡组的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil)
		-- 并且检查对方额外卡组至少有1张卡且对方玩家可以进行特殊召唤。
		and Duel.GetFieldGroupCount(tp,0,LOCATION_EXTRA)>0 and Duel.IsPlayerCanSpecialSummon(1-tp) end
	-- 获取对方场上所有可返回卡组的卡组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,nil)
	-- 设置当前连锁的操作信息：将对方场上的卡全部返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- 额外特召过滤函数：属于怪兽卡且可无视召唤条件被特殊召唤。
function c72332074.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ①效果的处理函数：将对方场上全部卡返回持有者卡组洗牌，那之后对方从额外卡组无视召唤条件特殊召唤1只怪兽。【脚本缺陷/YGO354】第44行应使用Duel.GetLocationCountFromEx。
function c72332074.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上所有可返回卡组的卡。
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因将对方场上的卡全部返回持有者卡组并洗牌，若实际返回了至少1张则继续。
	if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0
		-- 【真实脚本缺陷/YGO354】此处后续要从额外卡组（LOCATION_EXTRA）特殊召唤怪兽，却使用了Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0检查普通怪兽区空位，未考虑额外怪兽区（EMZ）及连接端限制。虽然正常情况下刚把对方全场弹回卡组会清空场地，但若对方有不受影响的卡占满主要怪兽区而EMZ空着，或涉及连接端/额外怪兽区规则限制时，此判定会出错。应改用Duel.GetLocationCountFromEx。
		and Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 并且检查对方额外卡组中是否存在可无视召唤条件特殊召唤的怪兽。
		and Duel.IsExistingMatchingCard(c72332074.spfilter,1-tp,LOCATION_EXTRA,0,1,nil,e,1-tp) then
		-- 插入效果中断，使后续特殊召唤与之前的返回卡组视为不同时处理。
		Duel.BreakEffect()
		-- 向对方玩家发送选择特殊召唤怪兽的提示信息。
		Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让对方从自己的额外卡组选择1只满足条件的怪兽。
		local g=Duel.SelectMatchingCard(1-tp,c72332074.spfilter,1-tp,LOCATION_EXTRA,0,1,1,nil,e,1-tp)
		local tc=g:GetFirst()
		if tc then
			-- 让对方将选中的怪兽无视召唤条件以表侧表示特殊召唤到对方场上。
			Duel.SpecialSummon(tc,0,1-tp,1-tp,true,false,POS_FACEUP)
		end
	end
end
-- ②效果代价过滤函数：卡名为「超级量子妖精 阿尔方」且可作为代价除外。
function c72332074.costfilter(c)
	return c:IsCode(58753372) and c:IsAbleToRemoveAsCost()
end
-- ②效果的发动代价函数。
function c72332074.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost()
		-- 并且检查己方墓地中除这张卡外是否存在至少1只满足条件的「超级量子妖精 阿尔方」。
		and Duel.IsExistingMatchingCard(c72332074.costfilter,tp,LOCATION_GRAVE,0,1,c) end
	-- 向己方玩家发送选择除外卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从己方墓地选择1只满足条件的「超级量子妖精 阿尔方」。
	local g=Duel.SelectMatchingCard(tp,c72332074.costfilter,tp,LOCATION_GRAVE,0,1,1,c)
	g:AddCard(c)
	-- 以代价原因将选中的怪兽与墓地的这张卡一同表侧除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果检索发动过滤函数：卡名为「超级量子机舰 炎磁大母舰」且其发动效果目前可以发动。
function c72332074.actfilter(c,tp)
	return c:IsCode(10424147) and c:GetActivateEffect():IsActivatable(tp,true,true)
end
-- ②效果的目标检查函数。
function c72332074.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方卡组中是否存在满足条件的可发动「超级量子机舰 炎磁大母舰」。
	if chk==0 then return Duel.IsExistingMatchingCard(c72332074.actfilter,tp,LOCATION_DECK,0,1,nil,tp) end
end
-- ②效果的处理函数：从卡组将1张「超级量子机舰 炎磁大母舰」直接发动到场地区域。
function c72332074.actop(e,tp,eg,ep,ev,re,r,rp)
	-- 从己方卡组取得第1张可发动的「超级量子机舰 炎磁大母舰」。
	local tc=Duel.GetFirstMatchingCard(c72332074.actfilter,tp,LOCATION_DECK,0,nil,tp)
	if tc then
		-- 获取己方场地区域当前已存在的场地魔法卡。
		local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
		if fc then
			-- 以规则原因将己方场地区域原有的场地魔法卡送去墓地。
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 插入效果中断，使旧场地送墓与新场地发动视为不同时处理。
			Duel.BreakEffect()
		end
		-- 将「超级量子机舰 炎磁大母舰」以表侧表示直接移动到己方场地区域并立刻适用效果。
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		local te=tc:GetActivateEffect()
		te:UseCountLimit(tp,1,true)
		-- 以连锁事件4179255触发「超级量子机舰 炎磁大母舰」的场地发动相关时点。
		Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
	end
end
