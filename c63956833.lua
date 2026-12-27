--銀河天翔
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是「光子」怪兽以及「银河」怪兽不能召唤·特殊召唤。
-- ①：支付2000基本分，以自己墓地1只「光子」怪兽为对象才能发动。把持有和那只怪兽相同等级的卡组1只「银河」怪兽和作为对象的墓地的怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的攻击力变成2000，效果无效化。
function c63956833.initial_effect(c)
	-- ①：支付2000基本分，以自己墓地1只「光子」怪兽为对象才能发动。把持有和那只怪兽相同等级的卡组1只「银河」怪兽和作为对象的墓地的怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的攻击力变成2000，效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,63956833+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c63956833.cost)
	e1:SetTarget(c63956833.target)
	e1:SetOperation(c63956833.activate)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器（代号63956833），统计双方本回合进行通常召唤（不含盖放）时是否满足counterfilter条件
	Duel.AddCustomActivityCounter(63956833,ACTIVITY_SUMMON,c63956833.counterfilter)
	-- 注册自定义活动计数器（代号63956833），统计双方本回合进行特殊召唤时是否满足counterfilter条件；提示(YGO346)：counterfilter仅判定IsSetCard(0x55,0x7b)未加IsFaceup()，按OCG规则里侧特召的怪兽不公开字段，若需严谨处理建议补充c:IsFaceup()判定
	Duel.AddCustomActivityCounter(63956833,ACTIVITY_SPSUMMON,c63956833.counterfilter)
end
-- 活动计数器过滤函数：判断卡片是否属于「光子」(0x55)或「银河」(0x7b)字段（未校验IsFaceup()，里侧特召怪兽按OCG规则不具备公开字段信息）
function c63956833.counterfilter(c)
	return c:IsSetCard(0x55,0x7b)
end
-- 效果①的发动代价函数：检查基本分是否足够支付2000，以及本回合是否未召唤或特殊召唤过「光子」「银河」以外的怪兽
function c63956833.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认操作玩家是否能够支付2000基本分
	if chk==0 then return Duel.CheckLPCost(tp,2000)
		-- 发动检查：确认本回合未通常召唤过「光子」「银河」以外的怪兽
		and Duel.GetCustomActivityCount(63956833,tp,ACTIVITY_SUMMON)==0
		-- 发动检查：确认本回合未特殊召唤过「光子」「银河」以外的怪兽
		and Duel.GetCustomActivityCount(63956833,tp,ACTIVITY_SPSUMMON)==0 end
	-- 让操作玩家支付2000基本分作为代价
	Duel.PayLPCost(tp,2000)
	-- 这张卡发动的回合，自己不是「光子」怪兽以及「银河」怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c63956833.splimit)
	-- 将禁止特殊召唤「光子」「银河」以外怪兽的誓约效果注册给操作玩家
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	-- 将禁止通常召唤「光子」「银河」以外怪兽的誓约效果注册给操作玩家
	Duel.RegisterEffect(e2,tp)
end
-- 召唤·特殊召唤限制的过滤函数：禁止「光子」(0x55)与「银河」(0x7b)以外的怪兽
function c63956833.splimit(e,c)
	return not c:IsSetCard(0x55,0x7b)
end
-- 墓地对象过滤函数：筛选「光子」怪兽、可表侧守备表示特殊召唤，且卡组存在与其等级相同的可特召「银河」怪兽
function c63956833.filter1(c,e,tp)
	return c:IsSetCard(0x55) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 检查自己卡组是否存在与目标怪兽等级相同的满足filter2条件的「银河」怪兽
		and Duel.IsExistingMatchingCard(c63956833.filter2,tp,LOCATION_DECK,0,1,nil,e,tp,c:GetLevel())
end
-- 卡组怪兽过滤函数：筛选持有指定等级lv且可表侧守备表示特殊召唤的「银河」(0x7b)怪兽
function c63956833.filter2(c,e,tp,lv)
	return c:IsSetCard(0x7b) and c:IsLevel(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 效果①的发动对象检查与处理：确认不受青眼精灵龙限制、怪兽区至少有2个空位，且自己墓地存在符合filter1的对象
function c63956833.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c63956833.filter1(chkc,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133) and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己墓地是否存在至少1只满足filter1条件的取对象「光子」怪兽
		and Duel.IsExistingTarget(c63956833.filter1,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向操作玩家发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让操作玩家从自己墓地选择1只符合filter1条件的「光子」怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c63956833.filter1,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁操作信息：预计从卡组与墓地特殊召唤2只怪兽（含已选对象g）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,2,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- 效果①的效果处理：确认青眼精灵龙未生效且至少有2个空位后，若对象仍关联则从卡组选同等级「银河」怪兽与对象一并守备表示特殊召唤，赋予效果无效与攻击力2000
function c63956833.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) or Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	local c=e:GetHandler()
	-- 获取本次效果指定的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 向操作玩家发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组选择1只与对象怪兽等级相同的「银河」怪兽
		local g=Duel.SelectMatchingCard(tp,c63956833.filter2,tp,LOCATION_DECK,0,1,1,nil,e,tp,tc:GetLevel())
		if g:GetCount()>0 then
			g:AddCard(tc)
			-- 遍历包含卡组选出的「银河」怪兽与墓地对象的卡片组，逐只执行特殊召唤步骤
			for tc2 in aux.Next(g) do
				-- 以表侧守备表示将当前怪兽特殊召唤至自己怪兽区（分步召唤以便一并附加效果）
				Duel.SpecialSummonStep(tc2,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
				-- 效果无效化（赋予EFFECT_DISABLE，离场或变为里侧时重置）。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc2:RegisterEffect(e1)
				-- 效果无效化（赋予EFFECT_DISABLE_EFFECT并设值RESET_TURN_SET，里侧时重置）。
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc2:RegisterEffect(e2)
				-- 这个效果特殊召唤的怪兽的攻击力变成2000
				local e3=Effect.CreateEffect(c)
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetCode(EFFECT_SET_ATTACK_FINAL)
				e3:SetValue(2000)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc2:RegisterEffect(e3)
			end
			-- 完成分步特殊召唤流程，统一结算两只怪兽的同时特殊召唤
			Duel.SpecialSummonComplete()
		end
	end
end
