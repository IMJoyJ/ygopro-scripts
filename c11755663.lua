--ダイナレスラー・マーシャルアンガ
-- 效果：
-- ①：自己的「恐龙摔跤手」怪兽和持有那个攻击力以上的攻击力的怪兽进行战斗的伤害计算时，把这张卡从手卡送去墓地才能发动。那只自己怪兽不会被那次战斗破坏，那次伤害步骤结束后战斗阶段结束。
-- ②：这张卡为这张卡的效果发动而被送去墓地的回合的结束阶段，对方场上的怪兽数量比自己场上的怪兽多的场合才能发动。这张卡特殊召唤。
function c11755663.initial_effect(c)
	-- ①：自己的「恐龙摔跤手」怪兽和持有那个攻击力以上的攻击力的怪兽进行战斗的伤害计算时，把这张卡从手卡送去墓地才能发动。那只自己怪兽不会被那次战斗破坏，那次伤害步骤结束后战斗阶段结束。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(11755663,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c11755663.atkcon)
	e1:SetCost(c11755663.atkcost)
	e1:SetOperation(c11755663.atkop)
	c:RegisterEffect(e1)
	-- ②：这张卡为这张卡的效果发动而被送去墓地的回合的结束阶段，对方场上的怪兽数量比自己场上的怪兽多的场合才能发动。这张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(11755663,1))
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1)
	e2:SetCondition(c11755663.sumcon)
	e2:SetTarget(c11755663.sumtg)
	e2:SetOperation(c11755663.sumop)
	c:RegisterEffect(e2)
end
-- 判断①效果的发动条件：自己场上的「恐龙摔跤手」怪兽是否在与攻击力不低于其自身的怪兽战斗，并将己方战斗怪兽存入LabelObject
function c11755663.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前进行攻击的怪兽
	local tc=Duel.GetAttacker()
	-- 如果攻击怪兽是对方控制，则切换为获取被攻击的自己怪兽
	if tc:IsControler(1-tp) then tc=Duel.GetAttackTarget() end
	if not tc then return false end
	e:SetLabelObject(tc)
	local bc=tc:GetBattleTarget()
	return bc and tc:IsSetCard(0x11a) and bc:IsAttackAbove(tc:GetAttack())
end
-- 支付①效果的发动代价：把这张卡从手卡送去墓地，并登记本回合结束阶段重置的标记供②效果识别
function c11755663.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost() end
	-- 以代价为原因（REASON_COST）把这张卡从手卡送去墓地
	Duel.SendtoGrave(c,REASON_COST)
	c:RegisterFlagEffect(11755663,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 执行①效果处理：若己方战斗怪兽仍与战斗关联，则赋予其本次伤害步骤内不会被战斗破坏，并注册伤害步骤结束时跳过战斗阶段的全局效果
function c11755663.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	if tc:IsRelateToBattle() then
		-- 那只自己怪兽不会被那次战斗破坏
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		tc:RegisterEffect(e1)
		-- 那次伤害步骤结束后战斗阶段结束（注：此代码段末尾另附带 skipop 及②效果的 sumcon/sumtg/sumop，②效果见条目2）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_DAMAGE_STEP_END)
		e2:SetOperation(c11755663.skipop)
		-- 设置全局效果e2在伤害步骤结束时重置（【脚本缺陷/YGO334】Duel.RegisterEffect 注册的全局效果在 ocgcore field.cpp 中仅响应 RESET_PHASE / RESET_CHAIN，不包含 RESET_EVENT 检查；此处的 RESET_EVENT+RESETS_STANDARD 完全无效、会被引擎忽略，虽因同时附带 RESET_PHASE+PHASE_DAMAGE 仍可在伤害步骤结束时正常重置，但属误写冗余标志，应改为 e2:SetReset(RESET_PHASE+PHASE_DAMAGE)）
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		-- 将跳过战斗阶段的持续性全局效果e2注册给当前玩家
		Duel.RegisterEffect(e2,tp)
	end
end
-- 定义伤害步骤结束时触发的跳过战斗阶段回调操作
function c11755663.skipop(e,tp,eg,ep,ev,re,r,rp)
	-- 跳过当前回合玩家的战斗阶段，直至战斗步骤结束并重置
	Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
end
-- 判断②效果的发动条件：本回合是否因自身效果发动而送去墓地，且对方场上怪兽数量多于自己场上
function c11755663.sumcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetFlagEffect(11755663)>0
		-- 检查自己怪兽区的怪兽数量是否严格少于对方怪兽区的怪兽数量
		and Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)<Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)
end
-- ②效果的发动条件检查：确认自己怪兽区有空位且墓地的这张卡可以特殊召唤，并设置操作信息
function c11755663.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动时检查自己怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将墓地的这张卡特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 执行②效果处理：若这张卡仍与效果保持联系，则从墓地特殊召唤到自己场上
function c11755663.sumop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 以表侧表示将这张卡从墓地特殊召唤到自己场上
		Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
	end
end
