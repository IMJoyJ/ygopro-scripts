--一角獣の使い魔
-- 效果：
-- 表侧守备表示存在的这张卡被选择作为攻击对象时，可以把这张卡以外的自己场上存在的1只怪兽从游戏中除外，把这张卡从游戏中除外。那个时候的攻击怪兽必须作出攻击。这个效果除外的这张卡在下次的自己的准备阶段时回到场上。
function c22318971.initial_effect(c)
	-- 表侧守备表示存在的这张卡被选择作为攻击对象时，可以把这张卡以外的自己场上存在的1只怪兽从游戏中除外，把这张卡从游戏中除外。那个时候的攻击怪兽必须作出攻击。这个效果除外的这张卡在下次的自己的准备阶段时回到场上。【缺陷提示】cost 中以 REASON_COST 执行除外，但检查与选择均使用了 Card.IsAbleToRemove 而非 Card.IsAbleToRemoveAsCost。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(22318971,0))  --"除外"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BE_BATTLE_TARGET)
	e1:SetCondition(c22318971.condition)
	e1:SetCost(c22318971.cost)
	e1:SetTarget(c22318971.target)
	e1:SetOperation(c22318971.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：这张卡处于表侧守备表示
function c22318971.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPosition(POS_FACEUP_DEFENSE)
end
-- 发动代价：除外这张卡以外的自己场上1只怪兽。【缺陷提示】chk==0 检查与 SelectMatchingCard 过滤均误用了 Card.IsAbleToRemove（默认 REASON_EFFECT），未用 Card.IsAbleToRemoveAsCost。
function c22318971.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【真实脚本缺陷 / YGO352】检查是否存在除自身外可作为除外代价的自己怪兽时误用 Card.IsAbleToRemove（默认 reason=REASON_EFFECT），而第23行实际以 REASON_COST 执行 Duel.Remove。依据 ocgcore/card.cpp:3742，Card.IsAbleToRemoveAsCost 会额外检查是否已在除外区、EFFECT_CANNOT_USE_AS_COST、REASON_COST 下的除外限制以及离场/去向重定向；此处与第22行均应改用 Card.IsAbleToRemoveAsCost。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己发送选择要除外的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己在场上选择这张卡以外的1只怪兽准备除外。【缺陷提示】过滤函数同样误用 Card.IsAbleToRemove，应改为 Card.IsAbleToRemoveAsCost。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 以代价原因（REASON_COST）将选中的怪兽表侧表示除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 发动检查与信息设置：确认这张卡本身可以被除外，记录当时的攻击怪兽为处理对象，并登记自身除外信息
function c22318971.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() end
	-- 将当时的攻击怪兽记录为本连锁的广义对象（不取对象）
	Duel.SetTargetCard(Duel.GetAttacker())
	-- 设置当前连锁的操作信息：将这张卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler(),1,0,0)
end
-- 效果处理：若自身仍表侧且与效果关联，则将其暂时除外，注册下次自己准备阶段归还的效果，并强制当时的攻击怪兽必须攻击
function c22318971.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与效果关联、表侧表示，并尝试以效果原因暂时除外（REASON_TEMPORARY）
	if c:IsRelateToEffect(e) and c:IsFaceup() and Duel.Remove(c,0,REASON_EFFECT+REASON_TEMPORARY)~=0 then
		-- 这个效果除外的这张卡在下次的自己的准备阶段时回到场上。（注册在玩家身上的延迟归还持续效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN)
		e1:SetCountLimit(1)
		e1:SetCondition(c22318971.retcon)
		e1:SetOperation(c22318971.retop)
		-- 将延迟归还效果注册到自己玩家身上
		Duel.RegisterEffect(e1,tp)
		-- 获取先前记录的攻击怪兽对象
		local ac=Duel.GetFirstTarget()
		if ac:IsRelateToEffect(e) and ac:IsFaceup() then
			-- 那个时候的攻击怪兽必须作出攻击。（为该怪兽赋予直到回合结束时的 EFFECT_MUST_ATTACK）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_MUST_ATTACK)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			ac:RegisterEffect(e2)
		end
	end
end
-- 归还条件：当前回合玩家是发动此效果的玩家
function c22318971.retcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否等于自己（tp）
	return Duel.GetTurnPlayer()==tp
end
-- 归还处理：将这张卡返回到场上
function c22318971.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 将因 REASON_TEMPORARY 除外的这张卡返回到场上
	Duel.ReturnToField(e:GetOwner())
end
