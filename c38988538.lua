--ダイナミスト・プレシオス
-- 效果：
-- ←6 【灵摆】 6→
-- ①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏。
-- 【怪兽效果】
-- ①：只要这张卡在怪兽区域存在，对方场上的怪兽的攻击力·守备力下降自己场上的「雾动机龙」卡数量×100。
function c38988538.initial_effect(c)
	-- 为灵摆怪兽添加灵摆属性（灵摆召唤及作为灵摆卡的发动）
	aux.EnablePendulumAttribute(c)
	-- ①：只在这张卡在灵摆区域存在才有1次，可以把以这张卡以外的自己场上的「雾动机龙」卡为对象发动的效果无效。那之后，这张卡破坏
	local e2=Effect.CreateEffect(c)
	-- 【冗余设置 Info/YGO402】e2 是不入连锁的 EFFECT_TYPE_CONTINUOUS 效果，SetCategory 仅用于入连锁效果的发动检测，此处设置 CATEGORY_DISABLE 无实际运行时作用，属冗余代码但不影响实战效果
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCondition(c38988538.negcon)
	e2:SetOperation(c38988538.negop)
	c:RegisterEffect(e2)
	-- ①：只要这张卡在怪兽区域存在，对方场上的怪兽的攻击力·守备力下降自己场上的「雾动机龙」卡数量×100
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(0,LOCATION_MZONE)
	e3:SetValue(c38988538.atkval)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)
end
-- 对象筛选函数：表侧表示、属于「雾动机龙」字段（0xd8）、控制者为己方且在场上的卡
function c38988538.tfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xd8) and c:IsControler(tp) and c:IsOnField()
end
-- e2的Condition回调：检查本卡未曾适用过该效果、对方/己方连锁效果为取对象效果且对象中包含本卡以外己方场上的「雾动机龙」卡，同时该连锁可被无效且尚未被无效
function c38988538.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前正在处理的连锁 ev 的全部对象卡片组
	local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return e:GetHandler():GetFlagEffect(38988538)==0 and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET)
		and g and g:IsExists(c38988538.tfilter,1,e:GetHandler(),tp)
		-- 确认连锁 ev 可以被效果无效且目前尚未被无效
		and Duel.IsChainDisablable(ev) and not Duel.IsChainDisabled(ev)
end
-- e2的Operation回调：询问玩家是否适用此效果，若适用则打上本卡在场期间限1次的标记，无效该连锁并破坏自身
function c38988538.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 弹窗让己方玩家选择是否适用此灵摆效果（不入连锁）
	if Duel.SelectEffectYesNo(tp,e:GetHandler()) then
		e:GetHandler():RegisterFlagEffect(38988538,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 使连锁 ev 的效果无效，并判断无效是否成功
		if Duel.NegateEffect(ev) then
			-- 中断当前处理，使后续的破坏自身与前面的无效效果视为不同时处理
			Duel.BreakEffect()
			-- 以效果破坏的原因破坏本卡自身
			Duel.Destroy(e:GetHandler(),REASON_EFFECT)
		end
	end
end
-- 计数筛选函数：表侧表示且属于「雾动机龙」字段（0xd8）的卡
function c38988538.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xd8)
end
-- e3/e4的数值计算函数：按自己场上表侧表示的「雾动机龙」卡数量乘以 -100 计算攻守下降值
function c38988538.atkval(e,c)
	-- 统计自己场上所有表侧表示「雾动机龙」卡数量并乘以 -100 返回
	return Duel.GetMatchingGroupCount(c38988538.cfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,nil)*-100
end
