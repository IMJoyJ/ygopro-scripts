--蒼炎の剣士
-- 效果：
-- ①：1回合1次，自己·对方的战斗阶段，以这张卡以外的自己场上1只战士族怪兽为对象才能发动。这张卡的攻击力下降600，作为对象的怪兽的攻击力上升600。
-- ②：场上的这张卡被对方破坏送去墓地时，把墓地的这张卡除外，以自己墓地1只战士族·炎属性怪兽为对象才能发动。那只战士族·炎属性怪兽特殊召唤。
function c50903514.initial_effect(c)
	-- ①：1回合1次，自己·对方的战斗阶段，以这张卡以外的自己场上1只战士族怪兽为对象才能发动。这张卡的攻击力下降600，作为对象的怪兽的攻击力上升600。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(50903514,0))  --"攻守变化"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c50903514.condition)
	e1:SetTarget(c50903514.target)
	e1:SetOperation(c50903514.operation)
	c:RegisterEffect(e1)
	-- ②：场上的这张卡被对方破坏送去墓地时，把墓地的这张卡除外，以自己墓地1只战士族·炎属性怪兽为对象才能发动。那只战士族·炎属性怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(50903514,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c50903514.spcon)
	-- 设置②效果的发动代价为将墓地的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c50903514.sptg)
	e2:SetOperation(c50903514.spop)
	c:RegisterEffect(e2)
end
-- ①效果发动条件：检查当前是否处于自己或对方的战斗阶段且满足伤害步骤发动时机限制（aux.dscon，即尚未进行伤害计算）。
function c50903514.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段。
	local ph=Duel.GetCurrentPhase()
	-- 确认当前阶段在战斗阶段开始至结束之间，且满足伤害步骤伤害计算前的发动限制。
	return ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE and aux.dscon(e,tp,eg,ep,ev,re,r,rp)
end
-- 过滤函数：筛选表侧表示的战士族怪兽。
function c50903514.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR)
end
-- ①效果的取对象与校验函数：确认自身攻击力达到600以上且存在除自身外的可选战士族怪兽作为对象。【真实脚本缺陷 YGO304】第39行 if chkc then 分支漏写 chkc~=e:GetHandler() 排除自身，与发动校验不一致。
function c50903514.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验分支。【真实脚本缺陷 YGO304】缺少自身排除条件 chkc~=e:GetHandler()，与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除自身不一致；若对手使用暗迁士等转移对象效果将对象改指本卡自身，校验会错误通过，违背卡文“以这张卡以外的自己场上1只战士族怪兽为对象”的条件（影响：自身同时降600再升600净变化为0）。应补充 and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c50903514.filter(chkc) end
	if chk==0 then return e:GetHandler():IsAttackAbove(600)
		-- 检查自己怪兽区域是否存在至少1只除本卡自身以外、满足filter且可成为对象的战士族怪兽。
		and Duel.IsExistingTarget(c50903514.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己玩家发送选择提示：请选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己从自己怪兽区域选择1只除本卡自身以外的表侧战士族怪兽作为效果对象。
	Duel.SelectTarget(tp,c50903514.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- ①效果结算函数：获取自身与对象怪兽，若任一方转为里侧表示、脱离与该效果的关联，或自身当前攻击力不足600，则终止处理。
function c50903514.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsFacedown() or not c:IsRelateToEffect(e) or c:GetAttack()<600
		or tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	-- 这张卡的攻击力下降600，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(-600)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	c:RegisterEffect(e1)
	-- 作为对象的怪兽的攻击力上升600。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(600)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc:RegisterEffect(e2)
end
-- ②效果发动条件：确认本卡原本由自己在场上控制，且是被对方破坏（REASON_DESTROY）送去墓地。
function c50903514.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsReason(REASON_DESTROY)
		and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousControler(tp)
end
-- ②效果过滤函数：筛选战士族·炎属性且可被该效果特殊召唤的怪兽。
function c50903514.spfilter(c,e,tp)
	return c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的取对象与校验函数：对象转移时确认对象在自己墓地且满足spfilter（此处未写 chkc~=e:GetHandler()，但因本卡作为cost已被除外不在墓地，通常无实质影响）；发动时确认怪兽区有空位且墓地存在除自身外的可选对象。
function c50903514.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c50903514.spfilter(chkc,e,tp) end
	-- 检查自己主要怪兽区域是否存在至少1个可用空格用于特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只除本卡自身以外、满足spfilter且可成为对象的战士族·炎属性怪兽。
		and Duel.IsExistingTarget(c50903514.spfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler(),e,tp) end
	-- 向自己玩家发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从自己墓地中选择1只除本卡自身以外的战士族·炎属性怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c50903514.spfilter,tp,LOCATION_GRAVE,0,1,1,e:GetHandler(),e,tp)
	-- 设置操作信息：预计从墓地特殊召唤对象怪兽g。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果结算函数：获取对象怪兽，若其仍与该效果关联且仍为战士族·炎属性，则将其表侧表示特殊召唤到自己场上。
function c50903514.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsRace(RACE_WARRIOR) and tc:IsAttribute(ATTRIBUTE_FIRE) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
