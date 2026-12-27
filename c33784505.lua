--壺盗み
-- 效果：
-- 「强欲之壶」发动时才能发动。使「强欲之壶」的效果无效，从自己卡组抽1张卡。
function c33784505.initial_effect(c)
	-- 「强欲之壶」发动时才能发动。使「强欲之壶」的效果无效，从自己卡组抽1张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c33784505.condition)
	e1:SetTarget(c33784505.target)
	e1:SetOperation(c33784505.activate)
	c:RegisterEffect(e1)
end
-- e1的发动条件函数，检查当前连锁是否是卡的发动、发动的卡是否为「强欲之壶」（55144522）且能否被无效。（【脚本缺陷/YGO347】此处调用了Duel.IsChainNegatable，与结算时的Duel.NegateEffect不匹配。）
function c33784505.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷/YGO347】检查条件为卡的发动（EFFECT_TYPE_ACTIVATE）且卡号为55144522（「强欲之壶」），但此处调用Duel.IsChainNegatable(ev)检查「发动能否被无效」，而结算函数执行的是Duel.NegateEffect(ev)（内部调用is_chain_disablable检查EFFECT_CANNOT_DISEFFECT），二者API语义不匹配，按卡文「使效果无效」应改用Duel.IsChainDisablable(ev)。补充说明：在当前ocgcore实现（libduel.cpp:4605-4619）中，IsChainNegatable恒返回true，IsChainDisablable在非chain_solving阶段也恒返回true，故目前实战暂不产生行为差异，但仍建议统一为Duel.IsChainDisablable(ev)。
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsCode(55144522) and Duel.IsChainNegatable(ev)
end
-- e1的目标函数，检查发动玩家是否可以抽1张卡，并设置使连锁效果无效及抽卡的操作信息。
function c33784505.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己是否可以因效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 设置操作信息，声明本效果将使当前触发连锁的卡（eg，「强欲之壶」）的效果无效。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	-- 设置操作信息，声明本效果将让玩家自己抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- e1的效果处理函数，若成功使「强欲之壶」的效果无效，则自己从卡组抽1张卡。
function c33784505.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使该连锁（ev）的效果无效，并判断无效是否成功。
	if Duel.NegateEffect(ev) then
		-- 在成功无效「强欲之壶」效果后，让发动玩家以效果原因抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
