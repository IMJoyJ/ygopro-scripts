--地獄の傀儡魔人
-- 效果：
-- 1回合1次，可以丢弃1张手卡，对方场上表侧表示存在的全部3星以下的怪兽的控制权直到结束阶段时得到。这个效果得到控制权的怪兽不能把效果发动，也不能解放和作为同调素材。
function c71564150.initial_effect(c)
	-- 「1回合1次，可以丢弃1张手卡，对方场上表侧表示存在的全部3星以下的怪兽的控制权直到结束阶段时得到。这个效果得到控制权的怪兽不能把效果发动，也不能解放和作为同调素材。」（注：operation与自肃重置存在多处真实缺陷，详见id 9/10/12/15）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c71564150.cost)
	e1:SetTarget(c71564150.target)
	e1:SetOperation(c71564150.operation)
	c:RegisterEffect(e1)
end
-- 效果的代价处理：检查并丢弃1张手卡作为发动代价。
function c71564150.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张可丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让控制者选择1张手卡以代价原因丢弃。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 目标怪兽过滤函数：判定是否为表侧表示、等级3以下且控制权可以改变的怪兽。
function c71564150.filter(c)
	return c:IsFaceup() and c:IsLevelBelow(3) and c:IsControlerCanBeChanged()
end
-- 效果的目标处理：检查对方场上是否存在满足条件的表侧表示3星以下怪兽，并登记控制权转移操作信息。
function c71564150.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区是否存在至少1只满足条件的3星以下表侧表示怪兽（IsControlerCanBeChanged内部已检查控制权可用空位）。
	if chk==0 then return Duel.IsExistingMatchingCard(c71564150.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向引擎登记控制权变更操作信息，范围涉及对方怪兽区。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,1-tp,LOCATION_MZONE)
end
-- 效果的处理函数：获取控制权并给成功夺取的怪兽施加限制。（含多处真实缺陷：第27行YGO117缺少LOCATION_REASON_CONTROL；第30行仅选ft只夺取，违背卡文「全部」且空位不足时未交给Duel.GetControl按规则破坏多余怪兽；第38行误减RESET_TURN_SET，违背官方FAQ 24100）
function c71564150.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷/YGO117】获取自己主要怪兽区空位数时调用Duel.GetLocationCount(tp,LOCATION_MZONE)缺少第3、4参tp,LOCATION_REASON_CONTROL，默认使用LOCATION_REASON_TOFIELD，会错误计入EFFECT_MUST_USE_MZONE并向EFFECT_MAX_MZONE传入错误reason（见ocgcore/field.cpp的get_tofield_count与get_mzone_limit），导致空位判断出错。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local c=e:GetHandler()
	-- 设置选择提示信息为「请选择要改变控制权的怪兽」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 【真实缺陷/卡文与逻辑不符】此处用SelectMatchingCard仅选ft只怪兽，与卡文「全部3星以下的怪兽」不符：按ocgcore/operations.cpp中field::get_control的规则处理，空位不足时应将全部满足条件的怪兽一并传入Duel.GetControl，由引擎让控制者选择破坏超出空位的怪兽；且当第27行ft因错误或满场为0时，SelectMatchingCard会直接返回空组导致原本应被规则破坏的多余怪兽留在对方场上。
	local g=Duel.SelectMatchingCard(tp,c71564150.filter,tp,0,LOCATION_MZONE,ft,ft,nil)
	-- 将所选怪兽的控制权转移给玩家tp，直到本次结束阶段（reset_count=1）归还。
	Duel.GetControl(g,tp,PHASE_END,1)
	-- 获取上一次Duel.GetControl实际成功转移控制权的怪兽组。
	local og=Duel.GetOperatedGroup()
	local tc=og:GetFirst()
	while tc do
		-- 「这个效果得到控制权的怪兽不能把效果发动，也不能解放和作为同调素材。」【真实缺陷/官方FAQ 24100】第38行SetReset误写了RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END，减去了RESET_TURN_SET；据官方FAQ 24100，控制权改变后变为里侧守备表示的场合，不能发动效果/解放/作为同调素材的适用会消失，因此不应减去RESET_TURN_SET。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UNRELEASABLE_SUM)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END)
		e1:SetValue(1)
		tc:RegisterEffect(e1,true)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UNRELEASABLE_NONSUM)
		tc:RegisterEffect(e2)
		local e3=e1:Clone()
		e3:SetCode(EFFECT_CANNOT_TRIGGER)
		tc:RegisterEffect(e3)
		local e4=e1:Clone()
		e4:SetCode(EFFECT_CANNOT_BE_SYNCHRO_MATERIAL)
		tc:RegisterEffect(e4)
		tc=og:GetNext()
	end
end
