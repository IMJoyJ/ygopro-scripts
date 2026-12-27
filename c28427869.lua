--スモーク・モスキート
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：对方怪兽的攻击要让自己受到战斗伤害的伤害计算时才能发动。这张卡从手卡特殊召唤，那次战斗发生的对自己的战斗伤害变成一半，那次伤害步骤结束后战斗阶段结束。
-- ②：以自己场上1只表侧表示怪兽为对象才能发动。这张卡的等级直到回合结束时变成和那只怪兽相同。
function c28427869.initial_effect(c)
	-- ①：对方怪兽的攻击要让自己受到战斗伤害的伤害计算时才能发动。这张卡从手卡特殊召唤，那次战斗发生的对自己的战斗伤害变成一半，那次伤害步骤结束后战斗阶段结束。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,28427869)
	e1:SetCondition(c28427869.condition)
	e1:SetTarget(c28427869.sptg)
	e1:SetOperation(c28427869.spop)
	c:RegisterEffect(e1)
	-- ②：以自己场上1只表侧表示怪兽为对象才能发动。这张卡的等级直到回合结束时变成和那只怪兽相同。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,28427870)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c28427869.lvtg)
	e2:SetOperation(c28427869.lvop)
	c:RegisterEffect(e2)
end
-- 判断①效果发动条件：进行攻击的怪兽为对方控制
function c28427869.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前攻击怪兽的控制者是否为对方(1-tp)
	return Duel.GetAttacker():IsControler(1-tp)
end
-- 目标函数：确认玩家未受到免疫战斗伤害效果影响、预计战斗伤害大于0、自己怪兽区有空位且这张卡可特殊召唤
function c28427869.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己未处于EFFECT_AVOID_BATTLE_DAMAGE影响下，且本次战斗预计受到的伤害大于0
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,EFFECT_AVOID_BATTLE_DAMAGE) and Duel.GetBattleDamage(tp)>0
		-- 检查自己怪兽区域有空位，且这张卡可以通过该效果正常特殊召唤
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计特殊召唤这张卡本身（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 处理函数：若这张卡仍与效果有联系，则从手卡表侧表示特殊召唤自身，成功后注册本次战斗伤害减半及伤害步骤结束时结束战斗阶段的全局效果
function c28427869.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 尝试从手卡将这张卡表侧表示特殊召唤，若成功则执行后续效果
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 那次战斗发生的对自己的战斗伤害变成一半
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetValue(HALF_DAMAGE)
		e1:SetReset(RESET_PHASE+PHASE_DAMAGE)
		-- 为玩家tp注册上述战斗伤害减半的全局效果e1
		Duel.RegisterEffect(e1,tp)
		-- 那次伤害步骤结束后战斗阶段结束。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_DAMAGE_STEP_END)
		e2:SetOperation(c28427869.skipop)
		-- [确认缺陷/YGO334] Duel.RegisterEffect注册的全局效果仅响应RESET_PHASE/RESET_CHAIN，不响应卡片级RESET_EVENT；此处RESET_EVENT+RESETS_STANDARD会被引擎忽略属无效冗余标志，但因同时包含RESET_PHASE+PHASE_DAMAGE，实战中仍会在伤害步骤结束时重置不会永久残留，正确写法应改为e2:SetReset(RESET_PHASE+PHASE_DAMAGE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		-- 为玩家tp注册上述在伤害步骤结束时触发的全局持续效果e2
		Duel.RegisterEffect(e2,tp)
	end
end
-- 执行跳过当前回合玩家的战斗阶段操作，从而结束战斗阶段
function c28427869.skipop(e,tp,eg,ep,ev,re,r,rp)
	-- 跳过当前回合玩家的战斗阶段，重置标志为本次战斗步骤结束
	Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
end
-- 定义等级变化目标过滤条件：表侧表示、拥有等级(>0)且当前等级与lv不同的怪兽
function c28427869.lvfilter(c,lv)
	return c:GetLevel()>0 and c:IsFaceup() and not c:IsLevel(lv)
end
-- 目标函数：以自己场上1只满足lvfilter条件的表侧表示怪兽为对象
function c28427869.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local lv=e:GetHandler():GetLevel()
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c28427869.lvfilter(chkc,lv) end
	-- 发动前检查自己场上是否存在至少1只满足lvfilter条件且可作为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c28427869.lvfilter,tp,LOCATION_MZONE,0,1,nil,lv) end
	-- 提示玩家tp选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家tp在自己怪兽区选择1只满足lvfilter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,c28427869.lvfilter,tp,LOCATION_MZONE,0,1,1,nil,lv)
end
-- 处理函数：若对象怪兽与这张卡仍表侧表示且与效果有联系，则将这张卡的等级变成与对象怪兽相同（持续到回合结束）
function c28427869.lvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的等级直到回合结束时变成和那只怪兽相同。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(tc:GetLevel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
