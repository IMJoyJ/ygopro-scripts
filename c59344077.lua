--マジック・ドレイン
-- 效果：
-- 对方的魔法发动的时候才可以发动。对方从手卡丢弃1张魔法卡就可以使这张卡无效化。如果对方不丢弃的场合，对方的魔法卡的发动无效化并破坏。
function c59344077.initial_effect(c)
	-- 对方的魔法发动的时候才可以发动。对方从手卡丢弃1张魔法卡就可以使这张卡无效化。如果对方不丢弃的场合，对方的魔法卡的发动无效化并破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c59344077.condition)
	e1:SetOperation(c59344077.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查当前连锁是否是对方发动的魔法卡的发动且可被无效。
function c59344077.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定触发者为对方(1-tp)、发动效果类型为魔法卡、属于魔陷卡的发动(EFFECT_TYPE_ACTIVATE)，且该连锁发动可被无效。
	return rp==1-tp and re:IsActiveType(TYPE_SPELL) and re:IsHasType(EFFECT_TYPE_ACTIVATE) and Duel.IsChainNegatable(ev)
end
-- 效果处理函数：若本卡效果可被无效，让对方选择是否丢弃手卡1张魔法卡来无效本卡效果；否则无效对方魔法卡的发动并破坏。
function c59344077.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查这张卡本身（连锁序号0）的效果当前是否可以被无效化。
	if Duel.IsChainDisablable(0) then
		local sel=1
		-- 获取对方手卡中所有魔法卡组成的卡片组 g。
		local g=Duel.GetMatchingGroup(Card.IsType,tp,0,LOCATION_HAND,nil,TYPE_SPELL)
		-- 向对方玩家发送选择提示信息：'是否要丢弃一张魔法卡？'。
		Duel.Hint(HINT_SELECTMSG,1-tp,aux.Stringid(59344077,0))  --"是否要丢弃一张魔法卡？"
		if g:GetCount()>0 then
			-- 对方手卡有魔法卡时，让对方在'是'(1213)与'否'(1214)之间选择。
			sel=Duel.SelectOption(1-tp,1213,1214)
		else
			-- 对方手卡没有魔法卡时，仅提供'否'(1214)选项（避免泄露无手卡魔法或直接跳过选择）。
			sel=Duel.SelectOption(1-tp,1214)+1
		end
		if sel==0 then
			-- 向对方玩家发送选择要丢弃的手卡的提示。
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
			local sg=g:Select(1-tp,1,1,nil)
			-- 让对方将选中的1张魔法卡作为效果丢弃送去墓地。（注：静态分析 YGO402 提示 SetCategory 未含 CATEGORY_TOGRAVE；因该丢弃属对方在效果处理时可自由选择是否执行的回避选项，并非本卡必然发生的送墓效果，按引擎惯用法不标 CATEGORY_TOGRAVE 属合法误报，不影响正常结算）
			Duel.SendtoGrave(sg,REASON_EFFECT+REASON_DISCARD)
			-- 使这张「魔力抽取」自身（连锁序号0）的效果无效化。
			Duel.NegateEffect(0)
			return
		end
	end
	-- 使对方发动的魔法卡（连锁序号 ev）的发动无效化，并确认该卡仍与原发动效果有关联。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将对方那张被无效发动的魔法卡破坏送去墓地。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
