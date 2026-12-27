--霊魂鳥－忍鴉
-- 效果：
-- 这张卡不能特殊召唤。
-- ①：1回合1次，这张卡和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，从手卡丢弃1只灵魂怪兽才能发动。这张卡的攻击力·守备力直到战斗阶段结束时上升丢弃的怪兽的攻击力·守备力的各自数值。
-- ②：这张卡召唤·反转的回合的结束阶段发动。这张卡回到持有者手卡。
function c39817919.initial_effect(c)
	-- 为这张卡启用灵魂怪兽回手效果，对应效果②：这张卡召唤·反转的回合的结束阶段发动。这张卡回到持有者手卡。
	aux.EnableSpiritReturn(c,EVENT_SUMMON_SUCCESS,EVENT_FLIP)
	-- 效果外文本：这张卡不能特殊召唤（不可无效且不可复制）
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 使用 aux.FALSE 使特殊召唤条件永远不成立
	e1:SetValue(aux.FALSE)
	c:RegisterEffect(e1)
	-- 怪兽效果①：1回合1次，这张卡和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，从手卡丢弃1只灵魂怪兽才能发动。这张卡的攻击力·守备力直到战斗阶段结束时上升丢弃的怪兽的攻击力·守备力的各自数值。（【真缺陷】atkop 第54行缺少 RESET_DISABLE，详见对应行注释）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(39817919,0))
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c39817919.atkcon)
	e2:SetTarget(c39817919.atkcost)
	e2:SetOperation(c39817919.atkop)
	c:RegisterEffect(e2)
end
-- 怪兽效果①的发动条件函数，确认当前处于战斗的伤害步骤且未进行伤害计算，且是这张卡与对方怪兽进行战斗
function c39817919.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段
	local phase=Duel.GetCurrentPhase()
	-- 若不是伤害步骤（PHASE_DAMAGE）或已经完成伤害计算，则不可发动
	if phase~=PHASE_DAMAGE or Duel.IsDamageCalculated() then return false end
	-- 获取本次战斗的攻击怪兽
	local tc=Duel.GetAttacker()
	-- 若攻击怪兽由对方控制，则改为取被攻击目标作为我方参战怪兽
	if tc:IsControler(1-tp) then tc=Duel.GetAttackTarget() end
	-- 确认我方参战怪兽正是这张卡自身、与战斗保持联系且并非直接攻击（存在攻击对象）
	return tc==e:GetHandler() and tc:IsRelateToBattle() and Duel.GetAttackTarget()~=nil
end
-- 代价筛选函数，检查手卡中可丢弃的灵魂怪兽是否至少攻击力或守备力大于 0
function c39817919.cfilter(c)
	return c:IsType(TYPE_SPIRIT) and (c:GetAttack()>0 or c:GetDefense()>0) and c:IsDiscardable()
end
-- 代价支付函数（以 SetTarget 挂载，用于通过 LabelObject 传递丢弃的卡），在发动时检查并从手卡丢弃1只灵魂怪兽
function c39817919.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己手卡中是否存在满足 c39817919.cfilter 条件的灵魂怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c39817919.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 提示玩家tp选择要丢弃的手卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
	-- 从自己手卡选择1只满足条件的灵魂怪兽
	local g=Duel.SelectMatchingCard(tp,c39817919.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	e:SetLabelObject(g:GetFirst())
	-- 将所选的灵魂怪兽作为代价丢弃送入墓地
	Duel.SendtoGrave(g,REASON_COST+REASON_DISCARD)
end
-- 怪兽效果①的效果处理函数，读取丢弃怪兽的攻守数值并给这张卡自身注册直到战斗阶段结束时的攻守上升效果（【真缺陷】第54行缺少 RESET_DISABLE，详见对应行注释）
function c39817919.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	local atk=math.max(tc:GetAttack(),0)
	local def=math.max(tc:GetDefense(),0)
	if c:IsRelateToBattle() and c:IsFaceup() and c:IsControler(tp) then
		-- 这张卡的攻击力·守备力直到战斗阶段结束时上升丢弃的怪兽的攻击力·守备力的各自数值（为自身添加攻击力上升效果，并通过 Clone 添加守备力上升效果；缺少 RESET_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		-- 【真实缺陷/YGO401】此效果属于仅作用于自身的怪兽攻守增减效果，SetReset 缺少 RESET_DISABLE；按官方 OCG FAQ 18191 与 ocgcore field.cpp:2066、effect.cpp:76/88，当这张卡在战斗阶段内被技能抽取等临时无效效果无效后，攻守上升本应永久解除且不再恢复；缺少 RESET_DISABLE 时临时无效仅会暂时压制该效果，无效在战斗阶段结束前解除会导致攻守错误回弹（e2 克隆自 e1 同样受影响），应改为 RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_BATTLE
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		e2:SetValue(def)
		c:RegisterEffect(e2)
	end
end
