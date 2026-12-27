--トリックスター・キャロベイン
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：自己场上的怪兽不存在的场合或者只有「淘气仙星」怪兽的场合才能发动。这张卡从手卡特殊召唤。
-- ②：自己的「淘气仙星」怪兽和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡送去墓地才能发动。那只自己怪兽的攻击力直到回合结束时上升那自身原本攻击力数值。
function c98169343.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：自己场上的怪兽不存在的场合或者只有「淘气仙星」怪兽的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98169343,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,98169343)
	e1:SetCondition(c98169343.spcon)
	e1:SetTarget(c98169343.sptg)
	e1:SetOperation(c98169343.spop)
	c:RegisterEffect(e1)
	-- ②：自己的「淘气仙星」怪兽和对方怪兽进行战斗的从伤害步骤开始时到伤害计算前，把这张卡从手卡送去墓地才能发动。那只自己怪兽的攻击力直到回合结束时上升那自身原本攻击力数值。
	local e2=Effect.CreateEffect(c)
	-- 【真实缺陷/YGO261】非克隆效果 e2（攻击力上升）与 e1（特殊召唤）共用了 aux.Stringid(98169343,0)，而 CDB 已提供 idx=1 的文本槽「攻击上升」未被引用。实际影响：不影响规则结算，但在客户端界面提示发动②效果时会错误显示为「特殊召唤」而非「攻击上升」。正确做法应改为 e2:SetDescription(aux.Stringid(98169343,1))。
	e2:SetDescription(aux.Stringid(98169343,0))  --"特殊召唤"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_HAND)
	e2:SetHintTiming(TIMING_DAMAGE_STEP)
	e2:SetCountLimit(1,98169343)
	e2:SetCondition(c98169343.atkcon)
	e2:SetCost(c98169343.atkcost)
	e2:SetOperation(c98169343.atkop)
	c:RegisterEffect(e2)
end
-- ①效果发动条件辅助过滤函数：匹配里侧表示或不是「淘气仙星」的怪兽。
function c98169343.cfilter(c)
	return c:IsFacedown() or not c:IsSetCard(0xfb)
end
-- ①效果发动条件函数：确认自己怪兽区不存在满足 cfilter 的怪兽（即无怪兽或全为表侧表示「淘气仙星」怪兽）。
function c98169343.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否不存在里侧表示或非「淘气仙星」字段的怪兽。
	return not Duel.IsExistingMatchingCard(c98169343.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果目标检查函数：确认自己怪兽区有空位且这张卡可以从手卡特殊召唤。
function c98169343.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置特殊召唤的操作信息，声明将手卡的这张卡特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：若这张卡仍与本效果有联系，则从手卡将其表侧表示特殊召唤到自己场上。
function c98169343.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示从手卡特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果发动条件函数：限定在伤害步骤开始时至伤害计算前，自己的表侧表示「淘气仙星」怪兽与对方怪兽进行战斗时方可发动，并将该自己怪兽存为 LabelObject。
function c98169343.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段。
	local ph=Duel.GetCurrentPhase()
	-- 确认当前处于伤害步骤且尚未进行伤害计算，否则返回 false。
	if ph~=PHASE_DAMAGE or Duel.IsDamageCalculated() then return false end
	-- 获取此次战斗中的攻击怪兽。
	local tc=Duel.GetAttacker()
	-- 如果攻击怪兽由对方控制，则切换为获取被攻击对象（即自己怪兽）。
	if tc:IsControler(1-tp) then tc=Duel.GetAttackTarget() end
	e:SetLabelObject(tc)
	-- 确认该自己怪兽存在、为表侧表示「淘气仙星」怪兽、与本次战斗关联，且不是直接攻击（存在被攻击对象）。
	return tc and tc:IsFaceup() and tc:IsSetCard(0xfb) and tc:IsRelateToBattle() and Duel.GetAttackTarget()~=nil
end
-- ②效果发动代价函数：确认手卡的这张卡可作为代价送去墓地，并将其送去墓地。
function c98169343.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 以代价原因将手卡的这张卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ②效果处理函数：若战斗中的自己「淘气仙星」怪兽仍在场上且由自己控制、为表侧表示，则注册效果使其攻击力直到回合结束时上升自身原本攻击力数值。
function c98169343.atkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:IsRelateToBattle() and tc:IsFaceup() and tc:IsControler(tp) then
		local atk=tc:GetBaseAttack()
		-- 为该自己怪兽注册攻击力增益效果：攻击力上升其原本攻击力数值，离场等情况或回合结束时重置。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
