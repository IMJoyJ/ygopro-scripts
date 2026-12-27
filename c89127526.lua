--バリア・リゾネーター
-- 效果：
-- 把这张卡从手卡送去墓地，选择自己场上表侧表示存在的1只调整发动。选择的怪兽在这个回合不会被战斗破坏，选择的怪兽的战斗发生的对自己的战斗伤害变成0。这个效果在对方回合也能发动。
function c89127526.initial_effect(c)
	-- 对应效果原文：把这张卡从手卡送去墓地，选择自己场上表侧表示存在的1只调整发动。选择的怪兽在这个回合不会被战斗破坏，选择的怪兽的战斗发生的对自己的战斗伤害变成0。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(89127526,0))  --"战斗破坏耐性"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCost(c89127526.cost)
	e1:SetTarget(c89127526.target)
	e1:SetOperation(c89127526.operation)
	-- 【真实缺陷 / YGO400】缺少能否进入战斗阶段及适用阶段的条件限制：官方 FAQ(cid=9297)明确裁定「护罩共鸣者」在先攻第1回合、因卡效果无法进行战斗阶段的回合以及主要阶段2/结束阶段均不能发动；本效果 e1 未设置 SetCondition(aux.bpcon) 或等价检查，导致上述禁止时机均可空发（未加 EFFECT_FLAG_DAMAGE_STEP 则正确禁止了伤害步骤发动），建议补充 e1:SetCondition(aux.bpcon)
	c:RegisterEffect(e1)
end
-- e1 的代价函数：检查并将手卡中的这张卡作为代价送去墓地
function c89127526.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将手卡中的「护罩共鸣者」以代价原因送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 对象过滤函数：判定目标怪兽为表侧表示的调整怪兽
function c89127526.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_TUNER)
end
-- e1 的目标函数：发动前检查并选择自己场上1只表侧表示的调整怪兽作为效果对象
function c89127526.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c89127526.filter(chkc) end
	-- 检查己方怪兽区是否存在可作为对象的表侧表示调整怪兽
	if chk==0 then return Duel.IsExistingTarget(c89127526.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方发送“请选择表侧表示的卡”的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让己方选择己方场上1只表侧表示的调整怪兽设为当前连锁对象
	Duel.SelectTarget(tp,c89127526.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- e1 的效果处理：若对象调整仍与本效果关联，则给其施加本回合内己方不受其战斗伤害与不会被战斗破坏的单体效果
function c89127526.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象调整怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 对应效果原文：选择的怪兽的战斗发生的对自己的战斗伤害变成0。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 对应效果原文：选择的怪兽在这个回合不会被战斗破坏，
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e2:SetValue(1)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
