--決別
-- 效果：
-- ①：对方战斗阶段从手卡把1张魔法卡送去墓地才能发动。那次战斗阶段结束。场上的表侧表示怪兽直到回合结束时效果无效化。
function c9852718.initial_effect(c)
	-- ①：对方战斗阶段从手卡把1张魔法卡送去墓地才能发动。那次战斗阶段结束。场上的表侧表示怪兽直到回合结束时效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c9852718.condition)
	e1:SetCost(c9852718.cost)
	e1:SetOperation(c9852718.activate)
	c:RegisterEffect(e1)
end
-- 定义发动条件函数，判定是否处于对方战斗阶段
function c9852718.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家为对方，且当前阶段处于战斗阶段开始至战斗阶段结束步骤之间（注：ocg通常陷阱默认不可在伤害步骤发动，但此处 <=PHASE_BATTLE 未排除战斗结束步骤，与官方裁定“不能在结束步骤发动”存在细节差异）
	return Duel.GetTurnPlayer()~=tp and (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE)
end
-- 定义代价过滤函数，筛选手卡中可作为代价送去墓地的魔法卡
function c9852718.cfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsAbleToGraveAsCost()
end
-- 定义发动代价函数，检查并支付从手卡送墓1张魔法卡的代价
function c9852718.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己手卡中至少存在1张满足 cfilter 的魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c9852718.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 向己方玩家发送选择卡片提示信息“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡中选择1张满足 cfilter 条件的魔法卡
	local g=Duel.SelectMatchingCard(tp,c9852718.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 将所选魔法卡作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 定义效果处理函数，结束对方本次战斗阶段并使处理时场上所有表侧表示怪兽直到回合结束时效果无效化
function c9852718.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 跳过对方当前的战斗阶段，并在战斗步骤重置阶段标记以立即结束此次战斗阶段
	Duel.SkipPhase(1-tp,PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
	-- 获取效果处理时双方怪兽区域内所有表侧表示的怪兽
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		-- 场上的表侧表示怪兽直到回合结束时效果无效化（赋予单卡 EFFECT_DISABLE，离开/变里侧等或回合结束时重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 场上的表侧表示怪兽直到回合结束时效果无效化（赋予单卡 EFFECT_DISABLE_EFFECT，【真实缺陷/YGO307】缺少 e2:SetValue(RESET_TURN_SET)，详见第37行说明）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷/YGO307】e2 设置了 EFFECT_DISABLE_EFFECT 但未调用 e2:SetValue(RESET_TURN_SET)。据 ocgcore/processor.cpp，引擎派生 EFFECT_DISABLE_CHAIN 时以 RESET_EVENT|deffect->get_value() 作为重置标志；缺少 SetValue(RESET_TURN_SET) 时，被该效果影响的怪兽之后发动效果并在处理前变为里侧表示，派生的无效连锁效果无法正确重置，建议补上 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
