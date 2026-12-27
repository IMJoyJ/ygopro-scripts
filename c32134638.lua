--ダイナミスト・アンキロス
-- 效果：
-- ←6 【灵摆】 6→
-- ①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏。
-- 【怪兽效果】
-- ①：只要这张卡在怪兽区域存在，自己的「雾动机龙」怪兽战斗破坏的怪兽除外。
function c32134638.initial_effect(c)
	-- 为卡片注册灵摆怪兽通用属性（灵摆召唤与作为灵摆卡发动的能力）。
	aux.EnablePendulumAttribute(c)
	-- ←6 【灵摆】 6→ ①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(32134638,0))  --"效果无效"
	-- 【冗余提示/YGO402】本效果类型为EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS（不入连锁），SetCategory(CATEGORY_DISABLE)仅对入连锁效果有意义，此处设置无实际作用，属无害冗余写法（可安全移除）。
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAIN_SOLVING)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(c32134638.negcon)
	e1:SetOperation(c32134638.negop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】 ①：只要这张卡在怪兽区域存在，自己的「雾动机龙」怪兽战斗破坏的怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_BATTLE_DESTROY_REDIRECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetValue(LOCATION_REMOVED)
	-- 限定EFFECT_BATTLE_DESTROY_REDIRECT仅影响自己怪兽区内字段为「雾动机龙」（0xd8）的怪兽。
	e2:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0xd8))
	c:RegisterEffect(e2)
end
-- 筛选自己场上表侧表示的「雾动机龙」（0xd8）卡。
function c32134638.tfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xd8) and c:IsControler(tp) and c:IsOnField()
end
-- 灵摆效果e1的触发条件：本卡本次在场尚未用过此效果、连锁ev是取对象效果、对象中包含本卡以外的自己场上表侧「雾动机龙」卡，且ev可以被无效且尚未被无效。
function c32134638.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁ev所选取的对象卡片组g。
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return e:GetHandler():GetFlagEffect(32134638)==0 and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
		and g and g:IsExists(c32134638.tfilter,1,e:GetHandler(),tp)
		-- 确认连锁ev可被无效（Duel.IsChainDisablable）且目前尚未被无效（not Duel.IsChainDisabled）。
		and Duel.IsChainDisablable(ev) and not Duel.IsChainDisabled(ev)
end
-- 灵摆效果e1的处理函数：询问是否适用，若选择适用则登记已使用标识，尝试无效连锁ev并在成功无效后破坏自身。
function c32134638.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 弹出提示询问玩家tp是否适用这张卡的灵摆效果。
	if Duel.SelectEffectYesNo(tp,e:GetHandler()) then
		e:GetHandler():RegisterFlagEffect(32134638,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 尝试将连锁ev的效果无效；仅在成功无效时继续执行后续破坏自身的处理。
		if Duel.NegateEffect(ev) then
			-- 插入BreakEffect，使无效效果与破坏这张卡视为不同时处理。
			Duel.BreakEffect()
			-- 以效果原因将灵摆区中的这张卡破坏。
			Duel.Destroy(e:GetHandler(),REASON_EFFECT)
		end
	end
end
