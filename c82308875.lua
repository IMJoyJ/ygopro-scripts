--No.7 ラッキー・ストライプ
-- 效果：
-- 7星怪兽×3
-- ①：把这张卡1个超量素材取除才能发动。掷2次骰子。这张卡的攻击力直到对方回合结束时变成较大方的出现数目×700。出现的数目合计是7的场合，再从以下效果选1个适用。
-- ●这张卡以外的场上的卡全部送去墓地。
-- ●从手卡或者自己·对方的墓地选1只怪兽在自己场上特殊召唤。
-- ●自己从卡组抽3张，那之后选2张手卡丢弃。
function c82308875.initial_effect(c)
	-- 设定超量召唤手续：7星怪兽×3
	aux.AddXyzProcedure(c,nil,7,3)
	c:EnableReviveLimit()
	-- ①：把这张卡1个超量素材取除才能发动。掷2次骰子。这张卡的攻击力直到对方回合结束时变成较大方的出现数目×700。出现的数目合计是7的场合，再从以下效果选1个适用。●这张卡以外的场上的卡全部送去墓地。●从手卡或者自己·对方的墓地选1只怪兽在自己场上特殊召唤。●自己从卡组抽3张，那之后选2张手卡丢弃。（缺陷：缺少CATEGORY_GRAVE_SPSUMMON及墓地特殊召唤的SetOperationInfo，详见第63行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(82308875,0))  --"投掷骰子"
	e1:SetCategory(CATEGORY_DICE|CATEGORY_ATKCHANGE|CATEGORY_DRAW|CATEGORY_SPECIAL_SUMMON|CATEGORY_TOGRAVE|CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c82308875.cost)
	e1:SetTarget(c82308875.target)
	e1:SetOperation(c82308875.operation)
	c:RegisterEffect(e1)
end
-- 登记该超量怪兽的No.编号为7
aux.xyz_number[82308875]=7
-- ①效果的发动代价函数：检查并取除这张卡的1个超量素材
function c82308875.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果的目标函数：登记掷2次骰子的操作信息（缺陷/YGO265：未登记墓地特殊召唤相关的CATEGORY_GRAVE_SPSUMMON/LOCATION_GRAVE操作信息，导致屋敷童等无法正确连锁，参见官方FAQ 7990与23215）
function c82308875.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置骰子效果的操作信息（掷2次骰子），但漏设了包含从墓地特殊召唤怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,2)
end
-- ②选项的过滤函数：判定怪兽能否被此效果特殊召唤到自己场上
function c82308875.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的处理函数：掷2次骰子令自身攻击力直到对方回合结束变成较大点数×700；合计为7时从3个选项中择1适用（缺陷：注册e1前未检查c:IsRelateToEffect(e)和c:IsFaceup()，且e1缺少RESET_DISABLE）
function c82308875.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 让控制者掷2次骰子并记录结果d1、d2
	local d1,d2=Duel.TossDice(tp,2)
	if d2>d1 then d1,d2=d2,d1 end
	-- 这张卡的攻击力直到对方回合结束时变成较大方的出现数目×700。（缺陷：缺少RESET_DISABLE，详见第41行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_ATTACK_FINAL)
	e1:SetValue(d1*700)
	-- 【缺陷/YGO401，真缺陷】此为发动型效果改变自身攻击力（owner==handler），依据官方FAQ 18191及ocgcore/card.cpp，缺少RESET_DISABLE会导致在受到无限泡影/效果遮蒙者等临时无效结束时攻击力错误回弹而非永久失效；应改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END,2)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
	c:RegisterEffect(e1)
	if d1+d2==7 then
		-- 判断场上是否存在这张卡以外的其他卡，决定选项1是否可执行
		local b1=Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)>1
		-- 获取己方手卡、己方墓地及对方墓地中不受王家长眠之谷影响且可特殊召唤的怪兽组
		local spg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c82308875.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
		-- 判断自己怪兽区是否有空位且存在可特殊召唤怪兽，决定选项2是否可执行
		local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and spg:GetCount()>0
		-- 判断自己能否因效果抽3张卡，决定选项3是否可执行
		local b3=Duel.IsPlayerCanDraw(tp,3)
		if not b1 and not b2 and not b3 then return end
		local op=0
		-- 仅选项1可用时，弹出选择并设op=0（这张卡以外的场上的卡全部送去墓地）
		if b1 and not b2 and not b3 then op=Duel.SelectOption(tp,aux.Stringid(82308875,1))  --"这张卡以外的场上的卡全部送去墓地"
		-- 仅选项2可用时，弹出选择并设op=1（从手卡或者墓地把1只怪兽特殊召唤）
		elseif not b1 and b2 and not b3 then op=Duel.SelectOption(tp,aux.Stringid(82308875,2))+1  --"从手卡或者墓地把1只怪兽特殊召唤"
		-- 仅选项3可用时，弹出选择并设op=2（从卡组抽3张卡，那之后选2张手卡丢弃）
		elseif not b1 and not b2 and b3 then op=Duel.SelectOption(tp,aux.Stringid(82308875,3))+2  --"从卡组抽3张卡，那之后选2张手卡丢弃"
		-- 仅选项1、2可用时，让玩家在两者间选择
		elseif b1 and b2 and not b3 then op=Duel.SelectOption(tp,aux.Stringid(82308875,1),aux.Stringid(82308875,2))  --"这张卡以外的场上的卡全部送去墓地/从手卡或者墓地把1只怪兽特殊召唤"
		-- 仅选项1、3可用时，让玩家在两者间选择并将第2项映射为op=2
		elseif b1 and not b2 and b3 then op=Duel.SelectOption(tp,aux.Stringid(82308875,1),aux.Stringid(82308875,3)) if op==1 then op=2 end  --"这张卡以外的场上的卡全部送去墓地/从卡组抽3张卡，那之后选2张手卡丢弃"
		-- 仅选项2、3可用时，让玩家在两者间选择并将结果偏移为op=1或2
		elseif not b1 and b2 and b3 then op=Duel.SelectOption(tp,aux.Stringid(82308875,2),aux.Stringid(82308875,3))+1  --"从手卡或者墓地把1只怪兽特殊召唤/从卡组抽3张卡，那之后选2张手卡丢弃"
		-- 三个选项均可用时，让玩家从3项中任选其一
		else op=Duel.SelectOption(tp,aux.Stringid(82308875,1),aux.Stringid(82308875,2),aux.Stringid(82308875,3)) end  --"这张卡以外的场上的卡全部送去墓地/从手卡或者墓地把1只怪兽特殊召唤/从卡组抽3张卡，那之后选2张手卡丢弃"
		if op==0 then
			-- 获取除自身（若仍与效果关联）外的双方场上全部卡
			local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
			-- 以效果原因将上述场上的卡全部送去墓地
			Duel.SendtoGrave(g,REASON_EFFECT)
		elseif op==1 then
			-- 提示玩家选择要特殊召唤的怪兽
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=spg:Select(tp,1,1,nil)
			-- 【缺陷/YGO265，真缺陷】虽需掷骰子合计为7才能适用此分支，但按官方FAQ 7990及23215，本效果仍属「包含从墓地特殊召唤怪兽的效果」；脚本e1:SetCategory缺少CATEGORY_GRAVE_SPSUMMON且target未标注LOCATION_GRAVE的SetOperationInfo（亦未为CATEGORY_SPECIAL_SUMMON设操作信息），会导致屋敷童、闭锁世界的冥神等无法正确连锁。执行动作本身是将所选怪兽表侧特殊召唤到自己场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		else
			-- 以效果原因从卡组抽3张卡
			Duel.Draw(tp,3,REASON_EFFECT)
			-- 插入处理中断，使抽卡与后续丢弃手卡视为不同时处理
			Duel.BreakEffect()
			-- 以效果+丢弃原因让玩家选2张手卡丢弃
			Duel.DiscardHand(tp,aux.TRUE,2,2,REASON_EFFECT+REASON_DISCARD)
		end
	end
end
