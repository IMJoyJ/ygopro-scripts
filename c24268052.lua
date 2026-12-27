--ガード・ブロック
-- 效果：
-- 对方回合的战斗伤害计算时才能发动。那次战斗发生的对自己的战斗伤害变成0，从自己卡组抽1张卡。
function c24268052.initial_effect(c)
	-- 对方回合的战斗伤害计算时才能发动。那次战斗发生的对自己的战斗伤害变成0，从自己卡组抽1张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetCondition(c24268052.condition)
	e1:SetTarget(c24268052.target)
	e1:SetOperation(c24268052.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：确认当前为对方回合且本次战斗中自己预计受到的战斗伤害大于0
function c24268052.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家不是自己且自己本次战斗受到的伤害大于0
	return Duel.GetTurnPlayer()~=tp and Duel.GetBattleDamage(tp)>0
end
-- 效果的目标检查与操作信息设置：确认自己可以抽1张卡，并无条件声明抽1张卡的 CATEGORY_DRAW 操作信息
function c24268052.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- [脚本缺陷/YGO316] 此处顶层无条件声明了 CATEGORY_DRAW 操作信息，但效果 e1 完全省略了 SetCategory（应补充 e1:SetCategory(CATEGORY_DRAW)），会导致依赖 Effect.IsHasCategory(CATEGORY_DRAW) 的连锁检测或 AI 判定漏判。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果的处理：注册持续至伤害步骤结束的玩家持续效果使那次战斗对自己的战斗伤害变成0，然后从自己卡组抽1张卡
function c24268052.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 那次战斗发生的对自己的战斗伤害变成0，从自己卡组抽1张卡。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetReset(RESET_PHASE+PHASE_DAMAGE)
	-- 将回避战斗伤害的玩家持续效果 e1 注册给玩家 tp（持续至本次伤害步骤结束）
	Duel.RegisterEffect(e1,tp)
	-- 让玩家 tp 以效果原因（REASON_EFFECT）从自己卡组抽1张卡
	Duel.Draw(tp,1,REASON_EFFECT)
end
