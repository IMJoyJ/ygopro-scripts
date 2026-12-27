--H・C ソード・シールド
-- 效果：
-- 自己场上有名字带有「英豪」的怪兽存在的场合，把这张卡从手卡送去墓地才能发动。这个回合，战斗发生的对自己的战斗伤害变成0，自己场上的名字带有「英豪」的怪兽不会被战斗破坏。这个效果在对方回合也能发动。
function c52370835.initial_effect(c)
	-- 自己场上有名字带有「英豪」的怪兽存在的场合，把这张卡从手卡送去墓地才能发动。这个回合，战斗发生的对自己的战斗伤害变成0，自己场上的名字带有「英豪」的怪兽不会被战斗破坏。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(52370835,0))  --"破坏耐性"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c52370835.condition)
	e1:SetCost(c52370835.cost)
	e1:SetOperation(c52370835.operation)
	-- 【误报/YGO400】静态分析提示该效果未检测能否进入战斗阶段（aux.bpcon）；但经查 Konami 官方补充情报（cid=10137），明确记载该效果只要自己怪兽区存在表侧表示的「英豪」怪兽，「ダメージステップ以外であればいつでも発動する事ができます」（伤害步骤以外随时可以发动）。因此在先攻第1回合、跳过战阶回合、主要阶段2和结束阶段均可合法发动，不应补充 aux.bpcon。
	c:RegisterEffect(e1)
end
-- 发动条件过滤函数：筛选表侧表示且卡名带有「英豪」（0x6f）的怪兽。
function c52370835.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x6f)
end
-- 发动条件函数：检查自己怪兽区是否存在表侧表示的「英豪」怪兽（官方裁定伤害步骤以外任意阶段均可发动）。
function c52370835.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己怪兽区是否存在至少1只表侧表示的「英豪」怪兽。
	return Duel.IsExistingMatchingCard(c52370835.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 发动代价函数：检查这张卡能否作为代价送去墓地，并将自身从手卡送去墓地。
function c52370835.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将手卡的这张卡作为发动代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 效果处理函数：直到回合结束时为自己注册“战斗伤害变成0”与“自己场上的「英豪」怪兽不会被战斗破坏”两个场地持续效果。
function c52370835.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，战斗发生的对自己的战斗伤害变成0，
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将“战斗发生的对自己的战斗伤害变成0”的玩家目标效果注册到发动方玩家 tp 上，持续至回合结束。
	Duel.RegisterEffect(e1,tp)
	-- 自己场上的名字带有「英豪」的怪兽不会被战斗破坏。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(c52370835.filter)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetValue(1)
	-- 将“自己场上的「英豪」怪兽不会被战斗破坏”的场地效果注册到发动方玩家 tp 上，持续至回合结束（官方裁定对之后召唤·特殊召唤的「英豪」怪兽同样适用）。
	Duel.RegisterEffect(e2,tp)
end
-- 战斗破坏耐性的适用对象过滤函数：判定怪兽是否带有「英豪」（0x6f）字段。
function c52370835.filter(e,c)
	return c:IsSetCard(0x6f)
end
