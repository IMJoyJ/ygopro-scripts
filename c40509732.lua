--鬼動武者
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- ①：这张卡和对方怪兽进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动，只在那次战斗阶段内那只对方怪兽的效果无效化。
-- ②：表侧表示的这张卡因对方的效果从场上离开的场合，以自己墓地1只机械族怪兽为对象才能发动。那只怪兽特殊召唤。
local s,id,o=GetID()
-- 注册鬼动武者的同调召唤手续，以及①效果（战斗时封锁对方发动效果并无效对方战斗对象效果）和②效果（因对方效果表侧离场时苏生机械族怪兽）。
function c40509732.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加同调召唤手续：1只调整＋1只以上调整以外的怪兽。【LUA105警告 / 非运行时缺陷】此处aux.NonTuner()未传参，不符合aux.NonTuner(f, ...)的规范签名（建议显式写作aux.NonTuner(nil)）；但在Lua中缺省参数自动为nil，运行时与aux.NonTuner(nil)完全等价，无实质逻辑缺陷。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(),1)
	-- ①：这张卡和对方怪兽进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(0,1)
	e1:SetValue(1)
	e1:SetCondition(c40509732.actcon)
	c:RegisterEffect(e1)
	-- 只在那次战斗阶段内那只对方怪兽的效果无效化。（通过监听攻击对象事件给战斗对象贴标记）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BE_BATTLE_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(s.discon1)
	e2:SetOperation(s.disop1)
	c:RegisterEffect(e2)
	-- 只在那次战斗阶段内那只对方怪兽的效果无效化。（对带标记的对方怪兽施加EFFECT_DISABLE与EFFECT_DISABLE_EFFECT）
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD)
	e6:SetCode(EFFECT_DISABLE)
	e6:SetRange(LOCATION_MZONE)
	e6:SetTargetRange(0,LOCATION_MZONE)
	e6:SetTarget(s.distg)
	c:RegisterEffect(e6)
	local e7=e6:Clone()
	e7:SetCode(EFFECT_DISABLE_EFFECT)
	c:RegisterEffect(e7)
	-- ②：表侧表示的这张卡因对方的效果从场上离开的场合，以自己墓地1只机械族怪兽为对象才能发动。那只怪兽特殊召唤。（注：e4属EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O，经ocgcore effect.cpp:314核实豁免EFFECT_FLAG_DAMAGE_STEP检查，伤害步骤也可正常发动，符合官方FAQ）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(40509732,0))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e4:SetCondition(c40509732.spcon)
	e4:SetTarget(c40509732.sptg)
	e4:SetOperation(c40509732.spop)
	c:RegisterEffect(e4)
end
-- ①效果封锁对方发动的条件函数：仅当这张卡正与对方怪兽进行战斗时生效。
function c40509732.actcon(e)
	local c=e:GetHandler()
	-- 判断这张卡为攻击怪兽且存在战斗对象（排除直接攻击与卷回取消），或这张卡是被攻击对象；符合FAQ 24060(B)。
	return (Duel.GetAttacker()==c and c:GetBattleTarget()) or Duel.GetAttackTarget()==c
end
-- 标记对方战斗对象的触发条件：这张卡为攻击怪兽或被攻击对象，且存在战斗对象。
function s.discon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断这张卡参与战斗且存在战斗对象怪兽。
	return (c==Duel.GetAttacker() or c==Duel.GetAttackTarget()) and c:GetBattleTarget()
end
-- 在攻击对象确定时，给对方战斗对象怪兽注册持续至战斗阶段结束的标记id，并立即刷新场上无效状态。
function s.disop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE,0,1)
	-- 立即刷新场上受这张卡影响的卡片无效状态，确保对方怪兽效果即时失效。
	Duel.AdjustInstantly(c)
end
-- 定义无效化效果的目标过滤函数：匹配带有本卡id标记的对方怪兽（即使发生卷回变更攻击目标，只要鬼动武者在场且未无效仍持续无效，符合FAQ 24060(C)）。
function s.distg(e,c)
	return c:GetFlagEffect(id)~=0
end
-- ②效果的发动条件：因对方的效果离场，且离场前控制者为自己、表示形式为表侧表示。
function c40509732.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsReason(REASON_EFFECT) and c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEUP)
end
-- 定义②效果的苏生过滤函数：要求是机械族怪兽且可以正常特殊召唤。
function c40509732.filter(c,e,tp)
	return c:IsRace(RACE_MACHINE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动前提检查与对象选择：确认自己怪兽区有空位且墓地存在可特召的机械族怪兽。
function c40509732.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c40509732.filter(chkc,e,tp) end
	-- 发动前提检查：确认自己场上怪兽区域至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己墓地至少存在1只满足filter条件的机械族怪兽作为对象。
		and Duel.IsExistingTarget(c40509732.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向控制者显示选择提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地选择1只机械族怪兽作为特殊召唤对象。
	local g=Duel.SelectTarget(tp,c40509732.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：预计特殊召唤选定的1只对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果处理：若对象怪兽仍与本效果保持关联，将其表侧特殊召唤到自己场上。
function c40509732.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时选定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
