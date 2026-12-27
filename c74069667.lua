--DDD壊薙王アビス・ラグナロク
-- 效果：
-- ←5 【灵摆】 5→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：自己把「DD」怪兽特殊召唤的场合，以自己墓地1只「DD」怪兽为对象才能发动。那只怪兽特殊召唤，自己受到1000伤害。这个回合，对方受到的战斗伤害变成一半。
-- 【怪兽效果】
-- 这个卡名的①的怪兽效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤的场合，以自己墓地1只「DDD」怪兽为对象才能发动。那只怪兽特殊召唤。
-- ②：1回合1次，把自己场上1只其他的「DD」怪兽解放，以对方场上1只怪兽为对象才能发动。那只怪兽除外。
function c74069667.initial_effect(c)
	-- 为灵摆怪兽「DDD 坏薙王 深渊末日神」注册灵摆属性（包括灵摆刻度发动与灵摆召唤）。
	aux.EnablePendulumAttribute(c)
	-- 灵摆效果①：这个卡名的灵摆效果1回合只能使用1次。自己把「DD」怪兽特殊召唤的场合，以自己墓地1只「DD」怪兽为对象才能发动。那只怪兽特殊召唤，自己受到1000伤害。这个回合，对方受到的战斗伤害变成一半。注意：e2的SetCategory漏写了CATEGORY_DAMAGE。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,74069667)
	e2:SetCondition(c74069667.spcon1)
	e2:SetTarget(c74069667.sptg1)
	e2:SetOperation(c74069667.spop1)
	c:RegisterEffect(e2)
	-- 怪兽效果①：这个卡名的①的怪兽效果1回合只能使用1次。这张卡召唤·特殊召唤的场合，以自己墓地1只「DDD」怪兽为对象才能发动。那只怪兽特殊召唤。（e4通过Clone复用为特殊召唤成功时触发。）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,74069668)
	e3:SetTarget(c74069667.sptg2)
	e3:SetOperation(c74069667.spop2)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	-- 怪兽效果②：1回合1次，把自己场上1只其他的「DD」怪兽解放，以对方场上1只怪兽为对象才能发动。那只怪兽除外。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_REMOVE)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetCost(c74069667.rmcost)
	e5:SetTarget(c74069667.rmtg)
	e5:SetOperation(c74069667.rmop)
	c:RegisterEffect(e5)
end
-- 灵摆效果①触发过滤函数：要求召唤出的卡表侧表示、属于「DD」字段（0xaf）且由自己（tp）进行召唤。
function c74069667.cfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xaf) and c:IsSummonPlayer(tp)
end
-- 灵摆效果①发动条件：事件卡组eg中存在至少1只由自己特殊召唤的「DD」怪兽。
function c74069667.spcon1(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c74069667.cfilter,1,nil,tp)
end
-- 灵摆效果①苏生过滤函数：要求属于「DD」字段（0xaf）且能被tp以本效果通常特殊召唤。
function c74069667.spfilter1(c,e,tp)
	return c:IsSetCard(0xaf) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 灵摆效果①目标函数：检查对象转移合法性、自己怪兽区有空位及墓地有目标，选取1只「DD」怪兽并登记特召与伤害操作信息。
function c74069667.sptg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c74069667.spfilter1(chkc,e,tp) end
	-- 发动条件检查：自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且自己墓地至少有1只可成为对象并被特殊召唤的「DD」怪兽。
		and Duel.IsExistingTarget(c74069667.spfilter1,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家发送选择要特殊召唤的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只「DD」怪兽作为特殊召唤对象。
	local g=Duel.SelectTarget(tp,c74069667.spfilter1,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记本次连锁的特殊召唤操作信息（对象为选中的1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	-- 登记本次连锁的伤害操作信息（给发动玩家tp造成1000点效果伤害）。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,tp,1000)
end
-- 灵摆效果①处理函数：若对象仍相关则以SpecialSummonStep特召并给tp造成1000伤害，完成特召后注册本回合对方受到的战斗伤害减半的全局效果。
function c74069667.spop1(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的墓地「DD」怪兽对象。
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与本效果相关，则执行分解式特殊召唤步骤（SpecialSummonStep）将其表侧特殊召唤到自己场上。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- [缺陷 YGO402] 给自己造成1000点效果伤害，但e2的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_DAMAGE（第62行sptg1已正确调用SetOperationInfo登记CATEGORY_DAMAGE）。这会导致依赖IsHasCategory(CATEGORY_DAMAGE)的效果（如伤害无效类）无法正确识别本效果；正确思路是在e2:SetCategory中补充+CATEGORY_DAMAGE。
		Duel.Damage(tp,1000,REASON_EFFECT)
	end
	-- 完成之前的分解式特殊召唤流程，统一结算特召成功时点。
	Duel.SpecialSummonComplete()
	-- 这个回合，对方受到的战斗伤害变成一半。创建并注册玩家全局效果，将对方玩家受到的所有战斗伤害变为一半，持续至回合结束。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetValue(HALF_DAMAGE)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向决斗场注册该战斗伤害减半的全局玩家效果。
	Duel.RegisterEffect(e1,tp)
end
-- 怪兽效果①苏生过滤函数：要求属于「DDD」字段（0x10af）且能被tp以本效果通常特殊召唤。
function c74069667.spfilter2(c,e,tp)
	return c:IsSetCard(0x10af) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 怪兽效果①目标函数：检查对象转移合法性、自己怪兽区有空位及墓地存在可特召的「DDD」怪兽。
function c74069667.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c74069667.spfilter2(chkc,e,tp) end
	-- 发动条件检查：自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且自己墓地至少有1只可成为对象并被特殊召唤的「DDD」怪兽。
		and Duel.IsExistingTarget(c74069667.spfilter2,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家发送选择要特殊召唤的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只「DDD」怪兽作为特殊召唤对象。
	local g=Duel.SelectTarget(tp,c74069667.spfilter2,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记本次连锁的特殊召唤操作信息（对象为选中的1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 怪兽效果①处理函数：若对象仍与本效果相关，则将其表侧表示特殊召唤到自己场上。
function c74069667.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的墓地「DDD」怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标「DDD」怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 怪兽效果②代价函数：检查除本卡外自己场上是否存在可解放的「DD」怪兽，选择1只并解放。
function c74069667.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查除本卡（e:GetHandler()）外，自己场上是否至少有1只属于「DD」字段（0xaf）且可解放的怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsSetCard,1,e:GetHandler(),0xaf) end
	-- 让发动玩家从自己场上选择1只除本卡外的「DD」怪兽作为解放代价。
	local g=Duel.SelectReleaseGroup(tp,Card.IsSetCard,1,1,e:GetHandler(),0xaf)
	-- 以代价原因（REASON_COST）解放所选的「DD」怪兽。
	Duel.Release(g,REASON_COST)
end
-- 怪兽效果②目标函数：检查对象转移合法性，从对方怪兽区选择1只可除外的怪兽作为对象并登记除外操作信息。
function c74069667.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsAbleToRemove() end
	-- 检查对方怪兽区是否存在至少1只可成为对象并被除外的怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送选择要除外的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让发动玩家从对方怪兽区选择1只可除外的怪兽作为目标对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记本次连锁的除外操作信息（对象为选中的1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- 怪兽效果②处理函数：若对象仍与本效果相关，则将其表侧表示效果除外。
function c74069667.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的对方怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽以表侧表示效果除外。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
