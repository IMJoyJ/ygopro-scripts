--騎士魔防陣
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：以场上1张表侧表示的怪兽卡为对象才能发动。那张卡除外。下个回合的准备阶段，这个效果除外的怪兽在持有者场上特殊召唤。
-- ②：把墓地的这张卡除外，以自己墓地1只「百夫长骑士」同调怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽的攻击力下降1500。
local s,id,o=GetID()
-- 初始化卡片效果函数：注册卡片发动的①效果e1（共享1回合1次）与墓地二速②效果e2（与e1共享1回合1次）。【缺陷/YGO324】配置e2期间第27行误将变量名写成e1:SetHintTiming(0,TIMING_END_PHASE)，应改为e2。
function s.initial_effect(c)
	-- 对应卡片效果原文：这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：以场上1张表侧表示的怪兽卡为对象才能发动。那张卡除外。注册陷阱卡发动效果e1。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 对应卡片效果原文：这个卡名的①②的效果1回合只能有1次使用其中任意1个。②：把墓地的这张卡除外，以自己墓地1只「百夫长骑士」同调怪兽为对象才能发动。那只怪兽特殊召唤。注册墓地诱发即时效果e2。【缺陷/YGO324】第27行误写为e1:SetHintTiming(0,TIMING_END_PHASE)，漏改变量名导致e2缺少结束阶段提示时点。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 【缺陷/YGO324】此处位于e1完成注册（第18行）后、正在配置e2的语句块中，却误写了e1:SetHintTiming(0,TIMING_END_PHASE)；这不仅是复制粘贴漏改变量名造成的冗余调用，更导致墓地效果e2缺失TIMING_END_PHASE提示时点，客户端在对方结束阶段等时机可能无法正确提示发动e2。应改为e2:SetHintTiming(0,TIMING_END_PHASE)。
	e1:SetHintTiming(0,TIMING_END_PHASE)
	-- 设置②效果的发动代价为将墓地的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果的对象过滤函数filter：筛选表侧表示、原本卡类型为怪兽（GetOriginalType()&TYPE_MONSTER>0，兼容放在魔陷区的怪兽卡）且可被除外的卡。
function s.filter(c)
	return c:IsFaceup() and c:GetOriginalType()&TYPE_MONSTER>0 and c:IsAbleToRemove()
end
-- ①效果的发动检查函数target：校验对象转移合法性，检查双方场上存在可除外的表侧怪兽卡，选择1张作为对象并登记除外操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and s.filter(chkc) end
	-- 发动时检查双方场上至少存在1张满足filter且可成为效果对象的卡。
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向己方玩家发送提示信息「请选择要除外的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从双方场上选择1张满足filter的表侧怪兽卡作为除外对象。
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 登记①效果的操作信息：预计将所选对象g共1张除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- ①效果的处理函数activate：确认对象仍与效果有联系后将其表侧除外，并确认已进入除外区后准备注册延迟回归效果。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡tc。
	local tc=Duel.GetFirstTarget()
	-- 确认对象tc仍与效果有联系，并尝试将其表侧表示以效果除外；若失败或未进入除外区则中止后续处理。
	if not tc:IsRelateToEffect(e) or Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)<1
		or not tc:IsLocation(LOCATION_REMOVED) then return end
	tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,0,2)
	-- 对应卡片效果原文：下个回合的准备阶段，这个效果除外的怪兽在持有者场上特殊召唤。为tc打上Flag并注册持续到下回合准备阶段的场效果，在下个回合准备阶段将tc特殊召唤至其持有者场上。（下方函数段延续至②效果，②效果部分对应：这个效果特殊召唤的怪兽的攻击力下降1500。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetCountLimit(1)
	-- 将当前回合数记录在延迟效果的Label中，用于判定下个回合。
	e1:SetLabel(Duel.GetTurnCount())
	e1:SetLabelObject(tc)
	e1:SetCondition(s.retcon)
	e1:SetOperation(s.retop)
	e1:SetReset(RESET_PHASE+PHASE_STANDBY,2)
	-- 向己方玩家注册该延迟特殊召唤的全局FIELD+CONTINUOUS效果e1。
	Duel.RegisterEffect(e1,tp)
end
-- 延迟回归效果的条件函数retcon：仅当当前回合数等于除外时的回合数+1且tc仍保留本卡打下的Flag时才触发。
function s.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 检查当前回合数是否正好为记录回合数+1，且目标怪兽tc仍未离开除外区或失去Flag标记。
	return Duel.GetTurnCount()==e:GetLabel()+1 and tc:GetFlagEffect(id)>0
end
-- 延迟回归效果的处理函数retop：取出LabelObject保存的tc并在其持有者场上表侧特殊召唤。
function s.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将除外的怪兽tc以表侧表示特殊召唤到其持有者（tc:GetOwner()）场上。
	Duel.SpecialSummon(tc,0,tp,tc:GetOwner(),false,false,POS_FACEUP)
end
-- 定义②效果的对象过滤函数sfilter：筛选自己墓地可被特殊召唤的「百夫长骑士」（0x1a2）同调怪兽。
function s.sfilter(c,e,tp)
	return c:IsSetCard(0x1a2) and c:IsType(TYPE_SYNCHRO) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动检查函数sptg：校验对象转移合法性，检查己方怪兽区有空位且墓地存在满足sfilter的同调怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.sfilter(chkc,e,tp) end
	-- 发动时检查自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可成为对象并被特殊召唤的「百夫长骑士」同调怪兽。
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向己方玩家发送提示信息「请选择要特殊召唤的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只满足sfilter的「百夫长骑士」同调怪兽作为特殊召唤对象。
	local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记②效果的操作信息：预计特殊召唤所选对象g共1张。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数spop：确认对象仍与效果有联系后用SpecialSummonStep分步特殊召唤，注册攻击力下降1500的单卡效果，最后调用SpecialSummonComplete。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地同调怪兽对象tc。
	local tc=Duel.GetFirstTarget()
	-- 若对象tc仍与效果有联系且分步特殊召唤成功，则进入降攻效果注册分支。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 对应卡片效果原文：这个效果特殊召唤的怪兽的攻击力下降1500。为特殊召唤出来的tc注册攻击力下降1500的永续单体效果（离场或里侧重置）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(-1500)
		tc:RegisterEffect(e1)
	end
	-- 调用SpecialSummonComplete完成分步特殊召唤流程并刷新相关事件与状态。
	Duel.SpecialSummonComplete()
end
