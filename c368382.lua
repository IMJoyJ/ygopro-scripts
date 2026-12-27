--ダイナミスト・ブラキオン
-- 效果：
-- ←6 【灵摆】 6→
-- ①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏。
-- 【怪兽效果】
-- ①：自己的怪兽区域没有「雾动机龙·腕龙」存在，场上的攻击力最高的怪兽在对方场上存在的场合，这张卡可以从手卡特殊召唤。
function c368382.initial_effect(c)
	-- 为这张灵摆怪兽注册灵摆属性（包括灵摆召唤规则以及作为灵摆卡在灵摆区域发动的效果）。
	aux.EnablePendulumAttribute(c)
	-- ①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏。
	local e2=Effect.CreateEffect(c)
	-- 【轻量冗余/YGO402】e2是类型含 EFFECT_TYPE_CONTINUOUS 的不入连锁效果，SetCategory(CATEGORY_DISABLE) 仅对入连锁的发动型效果有效，此处设置无实际作用（不会影响实战结算，属于多余写法，可删除）。
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCondition(c368382.negcon)
	e2:SetOperation(c368382.negop)
	c:RegisterEffect(e2)
	-- ①：自己的怪兽区域没有「雾动机龙·腕龙」存在，场上的攻击力最高的怪兽在对方场上存在的场合，这张卡可以从手卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_SPSUMMON_PROC)
	e3:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e3:SetRange(LOCATION_HAND)
	e3:SetCondition(c368382.spcon)
	c:RegisterEffect(e3)
end
-- 对象筛选条件：表侧表示、卡名含有「雾动机龙」（0xd8）、控制者为自己（tp）且在场上的卡。
function c368382.tfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xd8) and c:IsControler(tp) and c:IsOnField()
end
-- e2的适用条件：确认本卡尚未在灵摆区域使用过该效果（无标识368382）、正在处理的连锁效果带有取对象标志、对象中包含至少1张本卡以外的自己场上的表侧表示「雾动机龙」卡，且该连锁效果可以被无效且尚未被无效。
function c368382.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取编号为ev的连锁当前指定的所有对象卡片组。
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return e:GetHandler():GetFlagEffect(368382)==0 and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
		and g and g:IsExists(c368382.tfilter,1,e:GetHandler(),tp)
		-- 检查编号为ev的连锁效果是否可以被无效，以及当前是否尚未处于被无效状态。
		and Duel.IsChainDisablable(ev) and not Duel.IsChainDisabled(ev)
end
-- e2的处理函数：询问控制者是否适用该效果；若选择适用，则记录已使用标识，使目标连锁效果无效，并在成功无效后中断效果时点再将本卡以效果破坏。
function c368382.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 弹窗让控制者选择是否适用本卡的灵摆效果。
	if Duel.SelectEffectYesNo(tp,e:GetHandler()) then
		e:GetHandler():RegisterFlagEffect(368382,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 使编号为ev的连锁的效果无效；若成功无效，则继续执行后续的自爆处理。
		if Duel.NegateEffect(ev) then
			-- 中断当前效果处理，使之后的自身破坏与前面的无效效果视为不同时处理（符合“那之后”的规则，可能引起错时点）。
			Duel.BreakEffect()
			-- 以效果破坏原因（REASON_EFFECT）破坏本卡自身。
			Duel.Destroy(e:GetHandler(),REASON_EFFECT)
		end
	end
end
-- 筛选条件：表侧表示且卡号为368382（「雾动机龙·腕龙」）的卡。
function c368382.cfilter(c)
	return c:IsFaceup() and c:IsCode(368382)
end
-- e3的特殊召唤手续条件：确认自己场上有可用怪兽区域、自己怪兽区没有表侧表示的「雾动机龙·腕龙」，且双方场上表侧表示怪兽中攻击力最高（含并列最高）的怪兽至少有1只在对方场上。
function c368382.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取双方怪兽区所有表侧表示的怪兽卡片组。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()==0 then return false end
	local tg=g:GetMaxGroup(Card.GetAttack)
	-- 检查自己怪兽区域是否至少有1个可用的空格。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己怪兽区域不存在表侧表示的「雾动机龙·腕龙」。
		and not Duel.IsExistingMatchingCard(c368382.cfilter,tp,LOCATION_MZONE,0,1,nil)
		and tg:IsExists(Card.IsControler,1,nil,1-tp)
end
