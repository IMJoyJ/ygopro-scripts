--WWの鈴音
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是风属性怪兽不能特殊召唤。
-- ①：以自己场上1只「风魔女」怪兽为对象才能发动。和那只怪兽卡名不同的1只「风魔女」怪兽从卡组守备表示特殊召唤。
function c96156729.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是风属性怪兽不能特殊召唤。①：以自己场上1只「风魔女」怪兽为对象才能发动。和那只怪兽卡名不同的1只「风魔女」怪兽从卡组守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,96156729+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c96156729.cost)
	e1:SetTarget(c96156729.target)
	e1:SetOperation(c96156729.activate)
	c:RegisterEffect(e1)
	-- 注册自定义特殊召唤活动计数器（counter_id=96156729），用于检查本回合在发动本卡前是否特殊召唤过非风属性怪兽。【注意 YGO346】过滤函数 c96156729.counterfilter 仅检查 c:IsAttribute(ATTRIBUTE_WIND) 而未校验 c:IsFaceup()；按 OCG 规则里侧守备表示特殊召唤的怪兽不具备公开属性，缺乏 IsFaceup() 可能导致里侧特召的风属性怪兽未被计入“非风属性特召”限制。
	Duel.AddCustomActivityCounter(96156729,ACTIVITY_SPSUMMON,c96156729.counterfilter)
end
-- 活动计数器的过滤函数：返回该怪兽是否为风属性（ATTRIBUTE_WIND），返回 false 的特殊召唤会使计数器加1。因未校验 c:IsFaceup()，存在 YGO346 提示的里侧特召边界遗漏。
function c96156729.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_WIND)
end
-- 发动誓约/代价函数：检查本回合是否未进行过非风属性特殊召唤，并在发动时为控制者注册持续到回合结束的“只能特殊召唤风属性怪兽”的誓约限制效果。
function c96156729.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合自定义活动计数器 96156729（ACTIVITY_SPSUMMON）的计数是否为0，即本回合尚未特殊召唤过风属性以外的怪兽。
	if chk==0 then return Duel.GetCustomActivityCount(96156729,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是风属性怪兽不能特殊召唤。①：以自己场上1只「风魔女」怪兽为对象才能发动。和那只怪兽卡名不同的1只「风魔女」怪兽从卡组守备表示特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c96156729.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将誓约限制效果 e1 注册到控制者玩家 tp 上（持续至回合结束）。
	Duel.RegisterEffect(e1,tp)
end
-- 誓约特殊召唤限制的过滤函数：禁止特殊召唤不具有风属性（not c:IsAttribute(ATTRIBUTE_WIND)）的怪兽。
function c96156729.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsAttribute(ATTRIBUTE_WIND)
end
-- 取对象过滤函数：检查己方怪兽是否为表侧表示「风魔女」（0xf0）怪兽，且卡组中是否存在与其卡名不同的可特殊召唤的「风魔女」怪兽。
function c96156729.filter(c,e,tp)
	-- 要求目标怪兽 c 为表侧表示且带有「风魔女」字段（0xf0），并且己方卡组中存在至少1只满足 c96156729.spfilter（不同卡名的「风魔女」）的怪兽。
	return c:IsFaceup() and c:IsSetCard(0xf0) and Duel.IsExistingMatchingCard(c96156729.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp,c:GetCode())
end
-- 卡组特殊召唤候选过滤函数：检查卡组中的卡是否为「风魔女」怪兽、卡名与对象怪兽不同（not c:IsCode(code)），且能以表侧守备表示特殊召唤到己方场上。
function c96156729.spfilter(c,e,tp,code)
	return c:IsSetCard(0xf0) and not c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 发动检查与取对象函数：检查己方怪兽区有空位且场上存在满足条件的「风魔女」怪兽，提示并选择1只作为对象，登记从卡组特殊召唤的操作信息。
function c96156729.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c96156729.filter(chkc,e,tp) end
	-- 检查己方可用怪兽区域数大于0，且自己怪兽区域至少存在1只满足 c96156729.filter 条件并可成为对象的「风魔女」怪兽。
	if chk==0 then return Duel.GetMZoneCount(tp)>0 and Duel.IsExistingTarget(c96156729.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向操作玩家发送提示信息，引导选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己怪兽区域选择1只满足 c96156729.filter 条件的「风魔女」怪兽作为本卡的对象。
	Duel.SelectTarget(tp,c96156729.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 登记当前连锁的特殊召唤操作信息（CATEGORY_SPECIAL_SUMMON），预计从己方卡组特殊召唤1只怪兽（对象不确定故 targets 为 nil）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：获取对象怪兽，若其仍与本效果有联系、保持表侧表示且己方怪兽区有空位，则从卡组选择1只与其卡名不同的「风魔女」怪兽表侧守备表示特殊召唤。
function c96156729.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本卡发动时所选择的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽 tc 是否仍与本效果有联系且为表侧表示，同时己方怪兽区域仍有空位。
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetMZoneCount(tp)>0 then
		-- 向操作玩家发送提示信息，引导选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从己方卡组中选择1只与对象怪兽 tc 卡名不同的「风魔女」怪兽 g。
		local g=Duel.SelectMatchingCard(tp,c96156729.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp,tc:GetCode())
		local sc=g:GetFirst()
		if sc then
			-- 将从卡组选出的「风魔女」怪兽 sc 以表侧守备表示特殊召唤到自己场上。
			Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		end
	end
end
