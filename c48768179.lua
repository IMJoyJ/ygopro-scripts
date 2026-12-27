--黒蠍－強力のゴーグ
-- 效果：
-- 这张卡对对方造成战斗伤害时，可以从下列效果中选择1项发动：
-- ●将对方场上1张怪兽卡弹回对方卡组最上面。
-- ●将对方卡组最上面1张卡送去墓地。
function c48768179.initial_effect(c)
	-- 这张卡对对方造成战斗伤害时，可以从下列效果中选择1项发动：●将对方场上1张怪兽卡弹回对方卡组最上面。●将对方卡组最上面1张卡送去墓地。【真实缺陷/YGO316】：第9行 SetCategory 写为 CATEGORY_TODECK+CATEGORY_TOGRAVE，而第43行第二个选项的 SetOperationInfo 声明的是 CATEGORY_DECKDES，导致 SetCategory 漏标了 CATEGORY_DECKDES（涉及卡组送墓分类的效果检测可能会漏检）。正确思路：将 SetCategory 改为 CATEGORY_TODECK+CATEGORY_DECKDES。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48768179,0))  --"选择一个效果发动"
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetCondition(c48768179.condition)
	e1:SetTarget(c48768179.target)
	e1:SetOperation(c48768179.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：受到战斗伤害的玩家不是自己（即这张卡给与对方战斗伤害）
function c48768179.condition(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- 目标函数：根据两个选项的合法性让玩家选择要发动的效果，并设置对应的取对象属性与操作信息
function c48768179.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsAbleToDeck() end
	-- 检查对方是否可以把卡组最上面1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(1-tp,1)
		-- 或检查对方场上是否存在可成为对象并能返回卡组的怪兽
		or Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,nil) end
	local op=0
	-- 向操作玩家发出选择一个效果发动的提示
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(48768179,0))  --"选择一个效果发动"
	-- 检查对方场上是否存在可成为对象并能返回卡组的怪兽
	if Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,nil)
		-- 且检查对方是否可以把卡组最上面1张卡送去墓地
		and Duel.IsPlayerCanDiscardDeck(1-tp,1) then
		-- 两个选项均满足时，让玩家在弹回对方怪兽到卡组顶和堆墓对方卡组顶1张之间选择1项
		op=Duel.SelectOption(tp,aux.Stringid(48768179,1),aux.Stringid(48768179,2))  --"将对方场上1张怪兽卡弹回对方牌组最上面。/将对方牌组最上面1张卡送去墓地。"
	-- 若只有堆墓选项可用，则自动提示并选择第二个选项
	elseif Duel.IsPlayerCanDiscardDeck(1-tp,1) then
		-- 仅显示将对方卡组最上面1张卡送去墓地的选项提示
		Duel.SelectOption(tp,aux.Stringid(48768179,2))  --"将对方牌组最上面1张卡送去墓地。"
		op=1
	else
		-- 仅显示将对方场上1张怪兽卡弹回对方卡组最上面的选项提示
		Duel.SelectOption(tp,aux.Stringid(48768179,1))  --"将对方场上1张怪兽卡弹回对方牌组最上面。"
		op=0
	end
	e:SetLabel(op)
	if op==0 then
		-- 向操作玩家发出选择要返回卡组的卡的提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让玩家选择对方场上1只可返回卡组的怪兽作为效果对象
		local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,0,LOCATION_MZONE,1,1,nil)
		-- 设置操作信息：将对象怪兽返回卡组
		Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
	else
		-- 设置操作信息：将对方卡组最上面1张卡送去墓地。【真实缺陷/YGO316】：此处声明了 CATEGORY_DECKDES，但第9行 e1:SetCategory 只写了 CATEGORY_TODECK+CATEGORY_TOGRAVE 而未包含 CATEGORY_DECKDES。实际影响：依赖 SetCategory 判断 CATEGORY_DECKDES 的效果无法正确识别本效果的卡组送墓分类。正确思路：将 e1:SetCategory 补全为 CATEGORY_TODECK+CATEGORY_DECKDES（或包含 CATEGORY_DECKDES）。
		Duel.SetOperationInfo(0,CATEGORY_DECKDES,0,0,1-tp,1)
		e:SetProperty(0)
	end
end
-- 处理函数：根据所选选项执行弹回对方怪兽到卡组最上面，或将对方卡组最上面1张卡送去墓地
function c48768179.operation(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		-- 获取发动时指定的对方怪兽对象
		local tc=Duel.GetFirstTarget()
		if tc and tc:IsRelateToEffect(e) then
			-- 将对象怪兽以效果返回其持有者卡组最上面
			Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)
		end
	else
		-- 以效果将对方卡组最上面1张卡送去墓地
		Duel.DiscardDeck(1-tp,1,REASON_EFFECT)
	end
end
