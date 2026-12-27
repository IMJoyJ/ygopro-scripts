--デプス・アミュレット
-- 效果：
-- 对方怪兽的攻击宣言时才能发动。把1张手卡丢弃去墓地，让1只对方怪兽的攻击无效。这张卡在发动后第3次的对方的结束阶段时破坏。
function c8279188.initial_effect(c)
	-- 对方怪兽的攻击宣言时才能发动。把1张手卡丢弃去墓地，让1只对方怪兽的攻击无效。这张卡在发动后第3次的对方的结束阶段时破坏。（注：e1在target1选择同时使用效果时会在activate执行效果丢弃手卡，但未设置CATEGORY_HANDES，详见id 18诊断说明）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c8279188.target1)
	e1:SetOperation(c8279188.activate)
	c:RegisterEffect(e1)
	-- 对方怪兽的攻击宣言时才能发动。把1张手卡丢弃去墓地，让1只对方怪兽的攻击无效。（注：e2设置了CATEGORY_HANDES_SELF而非ocgcore原生的CATEGORY_HANDES，且未调用SetOperationInfo）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(8279188,1))  --"攻击无效"
	e2:SetCategory(CATEGORY_HANDES_SELF)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetCondition(c8279188.condition)
	e2:SetTarget(c8279188.target2)
	e2:SetOperation(c8279188.activate)
	c:RegisterEffect(e2)
end
-- 定义②效果的发动条件函数condition：仅在对方回合才能发动。
function c8279188.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（tp不等于Duel.GetTurnPlayer()）。
	return tp~=Duel.GetTurnPlayer()
end
-- 定义卡片发动效果e1的target1函数：初始化回合计数器、注册第3次对方结束阶段自毁的永续辅助效果，并在满足攻击宣言时询问是否同时使用丢手无效攻击效果。
function c8279188.target1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取当前正在攻击宣言的攻击怪兽tg。
	local tg=Duel.GetAttacker()
	if chkc then return chkc==tg end
	if chk==0 then return true end
	e:GetHandler():SetTurnCounter(0)
	-- 这张卡在发动后第3次的对方的结束阶段时破坏。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(c8279188.descon)
	e1:SetOperation(c8279188.desop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN,3)
	e:GetHandler():RegisterEffect(e1)
	-- 判断是否处于攻击宣言时点、为对方回合、攻击怪兽在场且可成为此效果对象。
	if Duel.CheckEvent(EVENT_ATTACK_ANNOUNCE) and tp~=Duel.GetTurnPlayer() and tg:IsOnField() and tg:IsCanBeEffectTarget(e)
		-- 判断是否持有手卡并弹出“是否现在使用「深渊护符」的效果？”的确认框。
		and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)~=0 and Duel.SelectYesNo(tp,aux.Stringid(8279188,0)) then  --"是否现在使用「深渊护符」的效果？"
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		-- 将攻击怪兽tg设为当前连锁的效果对象。
		Duel.SetTargetCard(tg)
	else e:SetProperty(0) end
end
-- 定义②效果的target2函数：防止同一连锁重复发动，检查自己有手卡且攻击怪兽在场并可取对象。
function c8279188.target2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取当前正在攻击宣言的攻击怪兽tg。
	local tg=Duel.GetAttacker()
	if chkc then return chkc==tg end
	if chk==0 then return not e:GetHandler():IsStatus(STATUS_CHAINING)
		-- 检查自己手卡数量不为0、攻击怪兽tg在场且能成为当前效果的对象。
		and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)~=0 and tg:IsOnField() and tg:IsCanBeEffectTarget(e) end
	-- 将攻击怪兽tg设为当前连锁的效果对象。
	Duel.SetTargetCard(tg)
end
-- 定义e1与e2共用的处理函数activate：若对象怪兽仍有效且表侧、自己仍有手卡，则效果丢弃1张手卡并使该次攻击无效。
function c8279188.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽tc存在、仍与当前效果相关联、为表侧表示且自己手卡数量不为0。
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)~=0 then
		-- 【真实脚本缺陷 / YGO316】以效果原因让玩家tp选择并丢弃1张可丢弃的手卡。但卡片发动效果e1无论在initial_effect还是在target1选择同时使用效果的分支中，均未设置CATEGORY_HANDES（也未设置对应SetOperationInfo），导致依赖CATEGORY_HANDES的连锁检测或AI判断无法识别e1发动时会丢弃手卡。正确思路：在target1选择“是”的分支中动态调用e:SetCategory(CATEGORY_HANDES)（并视需要补充SetOperationInfo），在else分支中调用e:SetCategory(0)。
		Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_EFFECT+REASON_DISCARD)
		-- 使当前这次攻击无效。
		Duel.NegateAttack()
	end
end
-- 定义自毁辅助效果的触发条件函数descon：仅在对方的结束阶段满足条件。
function c8279188.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方。
	return Duel.GetTurnPlayer()~=tp
end
-- 定义自毁辅助效果的处理函数desop：每次对方结束阶段将回合计数器加1，计数达到3时破坏自身。
function c8279188.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetTurnCounter()
	ct=ct+1
	c:SetTurnCounter(ct)
	if ct==3 then
		-- 以效果破坏原因破坏这张卡自身。
		Duel.Destroy(c,REASON_EFFECT)
	end
end
