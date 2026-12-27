--威嚇する咆哮
-- 效果：
-- ①：这个回合对方不能攻击宣言。
function c36361633.initial_effect(c)
	-- ①：这个回合对方不能攻击宣言。（注：真实脚本缺陷——condition未校验先攻第1回合及EFFECT_CANNOT_BP无法进入战斗阶段的情况，详见第11行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,0xc)
	e1:SetCondition(c36361633.condition)
	e1:SetOperation(c36361633.activate)
	-- [真实缺陷/YGO400] 注册陷阱卡e1时，condition仅排除了PHASE_MAIN2与PHASE_END，未通过aux.bpcon或Duel.IsAbleToEnterBP()校验先攻第1回合或无法进入战斗阶段（EFFECT_CANNOT_BP）的情况；在对方先攻第1回合（如可从手卡发动陷阱时）或对方受EFFECT_CANNOT_BP影响不能进战阶时仍会错误允许发动，建议改用aux.bpcon或补上and Duel.IsAbleToEnterBP()（注：伤害步骤因未设EFFECT_FLAG_DAMAGE_STEP已由引擎禁止发动）
	c:RegisterEffect(e1)
end
-- 定义e1的发动条件函数condition：检查当前为对方回合且不在主要阶段2或结束阶段（漏检是否可进入战斗阶段）
function c36361633.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗所处的阶段ph
	local ph=Duel.GetCurrentPhase()
	-- 判定当前为对方回合且阶段不是主要阶段2或结束阶段（真实缺陷：未检查Duel.IsAbleToEnterBP()或aux.bpcon，在无法进入战斗阶段时仍返回true）
	return tp~=Duel.GetTurnPlayer() and bit.band(ph,PHASE_MAIN2+PHASE_END)==0
end
-- 定义e1的效果处理函数activate：注册一个持续到回合结束的玩家影响型永续效果，禁止对方攻击宣言
function c36361633.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合对方不能攻击宣言。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(0,1)
	-- 在决斗场地全局注册该不能攻击宣言效果，影响范围仅针对对方玩家且持续至本回合结束
	Duel.RegisterEffect(e1,tp)
end
