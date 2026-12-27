--暗黒界に続く結界通路
-- 效果：
-- 这张卡发动的回合，自己不能用这张卡的效果以外把怪兽召唤·反转召唤·特殊召唤。
-- ①：以自己墓地1只「暗黑界」怪兽为对象才能发动。那只怪兽特殊召唤。
function c93431518.initial_effect(c)
	-- ①：以自己墓地1只「暗黑界」怪兽为对象才能发动。那只怪兽特殊召唤。（并配合cost实现：这张卡发动的回合，自己不能用这张卡的效果以外把怪兽召唤·反转召唤·特殊召唤。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCost(c93431518.cost)
	e1:SetTarget(c93431518.target)
	e1:SetOperation(c93431518.activate)
	c:RegisterEffect(e1)
end
-- 发动代价检查：确认本回合自己尚未进行过召唤、反转召唤或特殊召唤。
function c93431518.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合自己的召唤次数（不包含通常召唤的盖放）是否为0。
	if chk==0 then return Duel.GetActivityCount(tp,ACTIVITY_SUMMON)==0
		-- 检查本回合自己的反转召唤次数与特殊召唤次数是否均为0。
		and Duel.GetActivityCount(tp,ACTIVITY_FLIPSUMMON)==0 and Duel.GetActivityCount(tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不能用这张卡的效果以外把怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c93431518.sumlimit)
	-- 向自己玩家tp注册持续到回合结束的誓约限制效果e1（禁止除本卡效果外的特殊召唤）。
	Duel.RegisterEffect(e1,tp)
	-- 这张卡发动的回合，自己不能用这张卡的效果以外把怪兽召唤·反转召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetTargetRange(1,0)
	-- 向自己玩家tp注册持续到回合结束的誓约限制效果e2（禁止召唤）。
	Duel.RegisterEffect(e2,tp)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	-- 向自己玩家tp注册持续到回合结束的誓约限制效果e3（禁止反转召唤）。
	Duel.RegisterEffect(e3,tp)
end
-- 特殊召唤限制的过滤回调：用于判断某次特殊召唤是否不属于本卡效果，返回true时禁止该次特召。
function c93431518.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- [缺陷/YGO389] 直接调用se:GetHandler()而未对第7参数se判空。在ocgcore（field.cpp:3253-3265）的非连锁/规则特召校验路径中reason_effect可为nullptr（Lua中se为nil），会触发attempt to index a nil value运行时错误。且按卡文“不能用这张卡的效果以外特殊召唤”，se为nil（非效果特召）时也应禁止，正确写法应为return not se or e:GetHandler()~=se:GetHandler()（不要误写成se and ...，否则会放行非效果特召）。
	return e:GetHandler()~=se:GetHandler()
end
-- 苏生过滤函数：筛选墓地中可以特殊召唤的「暗黑界」怪兽。
function c93431518.filter(c,e,tp)
	return c:IsSetCard(0x6) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标函数：检查自己怪兽区至少有1个空位，且自己墓地存在至少1只可作为对象的「暗黑界」怪兽。
function c93431518.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c93431518.filter(chkc,e,tp) end
	-- 检查自己场上可用的怪兽区域空位是否大于0。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足c93431518.filter且可成为效果对象的「暗黑界」怪兽。
		and Duel.IsExistingTarget(c93431518.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家发送“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己玩家选择自己墓地1只满足条件的「暗黑界」怪兽作为发动对象。
	local g=Duel.SelectTarget(tp,c93431518.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 向系统声明本次效果处理将特殊召唤对象怪兽g的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数：确认怪兽区有空位且对象怪兽仍与效果关联后，将其表侧表示特殊召唤。
function c93431518.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己怪兽区已无空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取本次发动时选择的唯一对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽tc表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
