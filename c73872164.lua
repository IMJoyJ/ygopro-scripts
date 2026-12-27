--お家おとりつぶし
-- 效果：
-- ①：从手卡丢弃1张魔法卡，以对方场上1只表侧表示怪兽为对象才能发动。那只对方的表侧表示怪兽破坏。那之后，有对方手卡的场合，把对方手卡确认，破坏的卡的同名卡全部送去墓地。
function c73872164.initial_effect(c)
	-- ①：从手卡丢弃1张魔法卡，以对方场上1只表侧表示怪兽为对象才能发动。那只对方的表侧表示怪兽破坏。那之后，对方有手卡的场合，把对方手卡确认，破坏的卡的同名卡全部送去墓地。注意：e1的SetCategory仅写了CATEGORY_DESTROY，漏写了CATEGORY_TOGRAVE。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c73872164.cost)
	e1:SetTarget(c73872164.target)
	e1:SetOperation(c73872164.activate)
	c:RegisterEffect(e1)
end
-- Cost过滤函数：要求是魔法卡且可以作为代价丢弃。
function c73872164.cfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsDiscardable()
end
-- 发动代价函数：检查除本卡外手卡中是否存在可丢弃的魔法卡，并让发动玩家丢弃1张。
function c73872164.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中除本卡外是否至少有1张可以丢弃的魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c73872164.cfilter,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让发动玩家从手卡选择1张符合条件的魔法卡作为代价丢弃。
	Duel.DiscardHand(tp,c73872164.cfilter,1,1,REASON_COST+REASON_DISCARD)
end
-- 目标怪兽过滤函数：要求为表侧表示的怪兽。
function c73872164.filter(c)
	return c:IsFaceup()
end
-- 目标函数：检查对象转移合法性，从对方怪兽区选择1只表侧表示怪兽为对象并登记破坏操作信息。
function c73872164.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c73872164.filter(chkc) end
	-- 检查对方怪兽区是否存在至少1只可成为对象的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(c73872164.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送选择要破坏的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动玩家从对方怪兽区选择1只表侧表示怪兽作为破坏对象。
	local g=Duel.SelectTarget(tp,c73872164.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记本次连锁的破坏操作信息（目标为选中的1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果处理函数：破坏对象怪兽后中断效果，确认对方全部手卡，将其中与破坏怪兽同名的卡全部送去墓地，最后洗切对方手卡。
function c73872164.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的对方表侧表示怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与本效果相关、仍为表侧表示，且被效果破坏成功（实际破坏数量不为0）。
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		-- 中断效果处理，使后续确认手卡与送去墓地的处理与破坏视为不同时发生（会导致“……时”的选发效果错时点）。
		Duel.BreakEffect()
		local code=tc:GetCode()
		-- 获取对方手卡中所有与被破坏怪兽当前卡名相同的卡。
		local g=Duel.GetMatchingGroup(Card.IsCode,tp,0,LOCATION_HAND,nil,code)
		-- 获取对方当前的全部手卡。
		local hg=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
		-- 将对方全部手卡给发动玩家确认（注意：未显式判断#hg>0，但空组调用ConfirmCards无副作用）。
		Duel.ConfirmCards(tp,hg)
		if g:GetCount()>0 then
			-- [缺陷 YGO402] 将对方手卡中与被破坏怪兽同名的卡以效果原因送去墓地，但e1的SetCategory仅设置了CATEGORY_DESTROY，漏写了CATEGORY_TOGRAVE（且target未设置对应的CATEGORY_TOGRAVE操作信息）。对方有手卡时该送墓属于本效果的核心处理，可能导致依赖IsHasCategory(CATEGORY_TOGRAVE)的效果判定失准；正确思路是在e1:SetCategory中补充+CATEGORY_TOGRAVE。
			Duel.SendtoGrave(g,REASON_EFFECT)
		end
		-- 手动洗切对方玩家的手卡。
		Duel.ShuffleHand(1-tp)
	end
end
