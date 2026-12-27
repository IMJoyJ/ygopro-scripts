--狂戦士の魂
-- 效果：
-- 「狂战士之魂」在1回合只能发动1张。
-- ①：自己场上的怪兽直接攻击给与对方1500以下的伤害时，把手卡全部丢弃才能发动。自己卡组最上面的卡翻开，那是怪兽的场合，那只怪兽送去墓地，给与对方500伤害。那之后，直到怪兽以外被翻开为止让这个效果重复（最多7次）。翻开的卡是怪兽以外的场合，那张卡回到卡组最上面。
function c15381252.initial_effect(c)
	-- 「狂战士之魂」在1回合只能发动1张。①：自己场上的怪兽直接攻击给与对方1500以下的伤害时，把手卡全部丢弃才能发动。自己卡组最上面的卡翻开，那是怪兽的场合，那只怪兽送去墓地，给与对方500伤害。那之后，直到怪兽以外被翻开为止让这个效果重复（最多7次）。翻开的卡是怪兽以外的场合，那张卡回到卡组最上面。（注：e1 的 SetCategory 仅写了 CATEGORY_DECKDES，漏标了 CATEGORY_DAMAGE，涉及伤害分类检测时可能漏判）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetCountLimit(1,15381252+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c15381252.condition)
	e1:SetCost(c15381252.cost)
	e1:SetTarget(c15381252.target)
	e1:SetOperation(c15381252.activate)
	c:RegisterEffect(e1)
end
-- 发动条件检查：确认自己场上的怪兽直接攻击给与对方1500以下战斗伤害。
function c15381252.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判定受伤玩家为对方（ep~=tp）、造成伤害的怪兽控制者为自己（eg:GetFirst():GetControler()==tp）、战斗伤害在1500以下（ev<=1500）且为直接攻击（Duel.GetAttackTarget()==nil）。
	return ep~=tp and eg:GetFirst():GetControler()==tp and ev<=1500 and Duel.GetAttackTarget()==nil
end
-- 发动代价检查与支付：确认自己有除本卡外的手卡且全部可丢弃，并在发动时将手卡全部丢弃。
function c15381252.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己手卡组，用于发动可行性检查（随后会移除本卡自身）。
		local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
		g:RemoveCard(e:GetHandler())
		return g:GetCount()>0 and g:FilterCount(Card.IsDiscardable,nil)==g:GetCount()
	end
	-- 获取自己手卡组（发动时本卡已置于场上，故此处不包含本卡自身）。
	local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	-- 作为发动代价将自己全部手卡丢弃至墓地（REASON_COST+REASON_DISCARD）。
	Duel.SendtoGrave(g,REASON_COST+REASON_DISCARD)
end
-- 发动对象与可行性检查：确认自己是否可以把卡组顶端1张卡送去墓地。
function c15381252.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己是否满足将卡组最上面1张卡送去墓地的条件。
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end
end
-- 效果处理：重复最多8次（初次1次+重复最多7次）翻开卡组最上面1张卡，若是怪兽则送去墓地并给与对方500伤害；翻出非怪兽或无法继续送墓/对方LP归零时停止。
function c15381252.activate(e,tp,eg,ep,ev,re,r,rp)
	local count=8
	-- 循环条件：剩余次数大于0、自己仍可将卡组顶端1张卡送去墓地且对方基本分大于0。
	while count>0 and Duel.IsPlayerCanDiscardDeck(tp,1) and Duel.GetLP(1-tp)>0 do
		-- 从第2次翻牌起调用 Duel.BreakEffect()，使每次翻牌与伤害视为非同时处理。
		if count<8 then Duel.BreakEffect() end
		-- 向双方确认（翻开）自己卡组最上面1张卡。
		Duel.ConfirmDecktop(tp,1)
		-- 获取自己卡组最上面1张卡的卡片组。
		local g=Duel.GetDecktopGroup(tp,1)
		local tc=g:GetFirst()
		if tc:IsType(TYPE_MONSTER) then
			-- 禁用紧接着一次操作后的自动洗切卡组检查，保持卡组顺序。
			Duel.DisableShuffleCheck()
			-- 将翻开的怪兽以效果与翻开原因送去墓地。
			Duel.SendtoGrave(tc,REASON_EFFECT+REASON_REVEAL)
			if tc:IsLocation(LOCATION_GRAVE) then
				-- 给与对方500效果伤害。【诊断YGO402核实】第7行 e1:SetCategory(CATEGORY_DECKDES) 未包含 CATEGORY_DAMAGE（且 target 未设置相应 OperationInfo），虽然翻出怪兽才造成伤害，但卡文明确包含伤害效果，漏标 CATEGORY_DAMAGE 会导致涉及效果分类的检测/AI 可能漏判，建议补为 CATEGORY_DECKDES+CATEGORY_DAMAGE。
				Duel.Damage(1-tp,500,REASON_EFFECT)
				count=count-1
			else count=0 end
		else
			count=0
		end
	end
end
