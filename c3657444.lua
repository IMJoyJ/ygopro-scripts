--サイバー・ヴァリー
-- 效果：
-- ①：可以从以下效果选择1个发动。
-- ●这张卡被选择作为攻击对象时，把这张卡除外才能发动。自己从卡组抽1张，那之后战斗阶段结束。
-- ●以自己场上1只表侧表示怪兽和这张卡为对象才能发动。那只自己的表侧表示怪兽和这张卡除外，那之后自己从卡组抽2张。
-- ●以自己墓地1张卡为对象才能发动。场上的这张卡和1张手卡除外，那之后作为对象的卡回到卡组最上面。
function c3657444.initial_effect(c)
	-- ●这张卡被选择作为攻击对象时，把这张卡除外才能发动。自己从卡组抽1张，那之后战斗阶段结束。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(3657444,0))  --"除外这张卡，抽卡并结束战斗阶段"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCost(c3657444.cost1)
	e1:SetTarget(c3657444.target1)
	e1:SetOperation(c3657444.operation1)
	c:RegisterEffect(e1)
	-- ●以自己场上1只表侧表示怪兽和这张卡为对象才能发动。那只自己的表侧表示怪兽和这张卡除外，那之后自己从卡组抽2张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(3657444,1))  --"除外其他怪兽和这张卡，抽2张卡"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c3657444.target2)
	e2:SetOperation(c3657444.operation2)
	c:RegisterEffect(e2)
	-- ●以自己墓地1张卡为对象才能发动。场上的这张卡和1张手卡除外，那之后作为对象的卡回到卡组最上面。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(3657444,2))  --"除外手卡和这张卡，回收墓地"
	e3:SetCategory(CATEGORY_TODECK)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c3657444.target3)
	e3:SetOperation(c3657444.operation3)
	c:RegisterEffect(e3)
end
-- e1（攻击对象时）的代价函数：校验自身能否作为代价除外并将自身表侧除外
function c3657444.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	-- 将自身作为代价（REASON_COST）表侧除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- e1的目标函数：校验玩家能否抽1张卡并设置CATEGORY_DRAW操作信息
function c3657444.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验（chk==0）：玩家tp是否可以通过效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 设置操作信息：预计玩家tp抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- e1的处理函数：抽1张卡成功后中断效果并跳过对方当前战斗阶段
function c3657444.operation1(e,tp,eg,ep,ev,re,r,rp)
	-- 让玩家tp从卡组抽1张卡，若实际抽卡数量大于0则继续处理
	if Duel.Draw(tp,1,REASON_EFFECT)>0 then
		-- 中断当前效果（此后的跳过战斗阶段与抽卡不同时处理）
		Duel.BreakEffect()
		-- 跳过对方（1-tp）的战斗阶段（在当前战斗步骤结束时重置）
		Duel.SkipPhase(1-tp,PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
	end
end
-- 过滤条件：表侧表示且可被除外的怪兽
function c3657444.filter2(c)
	return c:IsFaceup() and c:IsAbleToRemove()
end
-- e2的目标函数：校验自身及自己怪兽区另一只表侧表示怪兽可除外且可抽2张卡，选择对象并设置操作信息（注意第55行chkc校验缺少自身排除）
function c3657444.target2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 【真实脚本缺陷·YGO304】对象转移校验缺少自身排除（chkc~=c / chkc~=e:GetHandler()），与同函数chk==0及SelectTarget排除自身不一致；遭遇暗迁士等转对象效果时可能将对象转移到本卡自身，导致不符合“那只怪兽和这张卡”共2只对象的规则语义。应补充 and chkc~=c
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c3657444.filter2(chkc) end
	-- 发动前校验（chk==0）之一：自身可被除外且玩家tp可以通过效果抽2张卡
	if chk==0 then return c:IsAbleToRemove() and Duel.IsPlayerCanDraw(tp,2)
		-- 发动前校验（chk==0）之二：自己怪兽区除自身外至少有1只可成为对象的表侧表示怪兽，且自身也可成为效果对象
		and Duel.IsExistingTarget(c3657444.filter2,tp,LOCATION_MZONE,0,1,c) and c:IsCanBeEffectTarget() end
	-- 向对方玩家（1-tp）提示己方选择发动了该效果分支
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 向发动玩家tp发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从自己怪兽区（排除自身c）选择1只满足filter2的怪兽作为对象
	local g=Duel.SelectTarget(tp,c3657444.filter2,tp,LOCATION_MZONE,0,1,1,c)
	g:AddCard(c)
	-- 设置操作信息：预计除外所选对象与自身共2张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,2,0,0)
	-- 设置操作信息：预计玩家tp抽2张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- e2的处理函数：将自身与对象怪兽一同表侧除外，若恰好除外2张则中断效果并抽2张卡
function c3657444.operation2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本连锁的唯一对象怪兽（另一只怪兽）
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsControler(tp) and tc:IsFaceup() and c:IsRelateToEffect(e)
		and c:IsAbleToRemove() and tc:IsAbleToRemove() then
		local sg=Group.FromCards(c,tc)
		-- 【真实脚本缺陷·YGO402】Operation调用了Duel.Remove以REASON_EFFECT表侧除外2张卡，但e2的SetCategory仅写了CATEGORY_DRAW而漏了CATEGORY_REMOVE，影响基于Effect.GetCategory的检测与AI判断；应改为CATEGORY_REMOVE+CATEGORY_DRAW
		if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)~=2 then return end
		-- 中断当前效果（此后的抽卡与除外不同时处理）
		Duel.BreakEffect()
		-- 让玩家tp从卡组抽2张卡
		Duel.Draw(tp,2,REASON_EFFECT)
	end
end
-- e3的目标函数：校验自身与1张手卡可除外且自己墓地有可回卡组的卡，选择墓地对象并设置操作信息
function c3657444.target3(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and chkc:IsAbleToDeck() end
	if chk==0 then return e:GetHandler():IsAbleToRemove()
		-- 发动前校验（chk==0）之一：自己手卡中是否存在至少1张可被除外的卡
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,nil)
		-- 发动前校验（chk==0）之二：自己墓地是否存在至少1张可成为对象并返回卡组的卡
		and Duel.IsExistingTarget(Card.IsAbleToDeck,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向对方玩家（1-tp）提示己方选择发动了该效果分支
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 向发动玩家tp发送提示消息：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家tp从自己墓地选择1张可返回卡组的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：预计除外2张卡（位置/对象不提前指定）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,2,0,0)
	-- 设置操作信息：预计将所选墓地对象g返回卡组（共1张）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- e3的处理函数：选择1张手卡与自身一同表侧除外，若恰好除外2张且墓地对象仍关联，则中断效果并将其放回卡组最上面
function c3657444.operation3(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 向发动玩家tp发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从自己手卡选择1张可被除外的卡
	local hg=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,1,nil)
	if hg:GetCount()>0 then
		hg:AddCard(c)
		-- 【真实脚本缺陷·YGO402】Operation调用了Duel.Remove以REASON_EFFECT表侧除外手卡与自身共2张卡，但e3的SetCategory仅写了CATEGORY_TODECK而漏了CATEGORY_REMOVE，影响基于Effect.GetCategory的检测与AI判断；应改为CATEGORY_REMOVE+CATEGORY_TODECK
		if Duel.Remove(hg,POS_FACEUP,REASON_EFFECT)~=2 then return end
		-- 获取本连锁的墓地对象卡片
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 中断当前效果（此后的回卡组与除外不同时处理）
			Duel.BreakEffect()
			-- 将墓地对象卡tc放回其持有者的卡组最上面（SEQ_DECKTOP）
			Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
	end
end
