--ゼロ・ガードナー
-- 效果：
-- 把这张卡解放发动。这个回合自己怪兽不会被战斗破坏，和对方怪兽的战斗发生的对自己的战斗伤害变成0。这个效果在对方回合也能发动。
function c93816465.initial_effect(c)
	-- 把这张卡解放发动。这个回合自己怪兽不会被战斗破坏，和对方怪兽的战斗发生的对自己的战斗伤害变成0。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(93816465,0))  --"战斗伤害免疫"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c93816465.cost)
	e1:SetOperation(c93816465.operation)
	-- 【真实缺陷 / YGO400】未设置能否进入战斗阶段的发动条件（如 e1:SetCondition(aux.bpcon)）。官方 DB（cid=8441）虽暂无独立 Q&A，但按 OCG 对「仅施加本回合战阶战斗破坏/战斗伤害防止效果」（如《和睦的使者》）的通用裁定，不能在先攻第1回合、无法进战阶的回合以及主要阶段2/结束阶段空发；当前脚本无任何阶段/战阶条件，会导致非法空发。修正思路：补充 e1:SetCondition(aux.bpcon)（可覆盖抽卡/准备/主1及战阶且兼容对方回合；切勿只写 Duel.IsAbleToEnterBP()，否则进入战阶后反而无法发动）。
	c:RegisterEffect(e1)
end
-- 定义代价函数 cost：检查并解放这张卡自身作为发动代价。
function c93816465.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 以 REASON_COST 解放效果持有卡（零点守卫士自身）来支付代价。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 定义效果处理函数 operation：向当前玩家注册持续至回合结束的「回避战斗伤害」与「自己怪兽不会被战斗破坏」两个全场临时效果。
function c93816465.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 和对方怪兽的战斗发生的对自己的战斗伤害变成0。（向自己注册持续至回合结束时的玩家目标 EFFECT_AVOID_BATTLE_DAMAGE 效果；官方裁定确认对方直接攻击时同样适用。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将回避战斗伤害的效果 e1 注册到玩家 tp 上，持续至本回合结束阶段。
	Duel.RegisterEffect(e1,tp)
	-- 这个回合自己怪兽不会被战斗破坏。（向自己怪兽区注册持续至回合结束时的 EFFECT_INDESTRUCTABLE_BATTLE 效果；不取对象，之后新出场的自己怪兽也适用。）
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetValue(1)
	-- 将自己怪兽不会被战斗破坏的效果 e2 注册到玩家 tp 上，持续至本回合结束阶段。
	Duel.RegisterEffect(e2,tp)
end
