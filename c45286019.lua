--ギアギアーノ Mk－Ⅲ
-- 效果：
-- 这张卡用名字带有「齿轮齿轮」的卡的效果特殊召唤成功时，可以从自己的手卡·墓地选「齿轮齿轮人 Mk-3」以外的1只名字带有「齿轮齿轮」的怪兽表侧守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。「齿轮齿轮人 Mk-3」的效果1回合只能使用1次，这个效果发动的回合，自己不能把名字带有「齿轮齿轮」的怪兽以外的怪兽特殊召唤。
function c45286019.initial_effect(c)
	-- 这张卡用名字带有「齿轮齿轮」的卡的效果特殊召唤成功时，可以从自己的手卡·墓地选「齿轮齿轮人 Mk-3」以外的1只名字带有「齿轮齿轮」的怪兽表侧守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(45286019,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,45286019)
	e1:SetCondition(c45286019.spcon)
	e1:SetCost(c45286019.spcost)
	e1:SetTarget(c45286019.sptg)
	e1:SetOperation(c45286019.spop)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器（编号45286019），记录玩家本回合是否特殊召唤过不满足counterfilter条件的怪兽。【诊断提示/YGO346（Info）】：counterfilter仅写了c:IsSetCard(0x72)未校验c:IsFaceup()；按OCG裁定，里侧表示特殊召唤的怪兽不具备公开的字段信息，未加IsFaceup()时若本回合先里侧特召了「齿轮齿轮」怪兽，引擎仍会按原始字段视为符合条件而放行发动，建议补充c:IsFaceup()判定以严格贴合裁定
	Duel.AddCustomActivityCounter(45286019,ACTIVITY_SPSUMMON,c45286019.counterfilter)
end
-- 自定义活动计数器的过滤函数：返回true表示属于「齿轮齿轮」（0x72）字段不计入违规特召。【诊断提示/YGO346（Info）】：未校验c:IsFaceup()，对里侧特召的「齿轮齿轮」怪兽可能会因读取原始字段而漏计，建议改为c:IsFaceup() and c:IsSetCard(0x72)
function c45286019.counterfilter(c)
	return c:IsSetCard(0x72)
end
-- ①效果的发动条件函数：检查这张卡是否是由名字带有「齿轮齿轮」（0x72）的卡的效果特殊召唤成功的
function c45286019.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSpecialSummonSetCard(0x72)
end
-- ①效果的代价检查与誓约施加函数：要求本回合此前未特殊召唤过「齿轮齿轮」以外的怪兽，并施加本回合不能再特召「齿轮齿轮」以外怪兽的限制
function c45286019.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合自己进行非「齿轮齿轮」怪兽特殊召唤的计数是否为0
	if chk==0 then return Duel.GetCustomActivityCount(45286019,tp,ACTIVITY_SPSUMMON)==0 end
	-- 「齿轮齿轮人 Mk-3」的效果1回合只能使用1次，这个效果发动的回合，自己不能把名字带有「齿轮齿轮」的怪兽以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c45286019.splimit)
	-- 把限制本回合不能特殊召唤「齿轮齿轮」以外怪兽的场地持续效果注册给玩家自己
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制判断函数：禁止特殊召唤不带有「齿轮齿轮」（0x72）字段的怪兽
function c45286019.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x72)
end
-- 手卡·墓地特殊召唤目标筛选函数：必须是「齿轮齿轮人 Mk-3」（45286019）以外的「齿轮齿轮」（0x72）怪兽，且可表侧守备表示特殊召唤
function c45286019.filter(c,e,tp)
	return c:IsSetCard(0x72) and not c:IsCode(45286019) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的发动检查函数：检查主要怪兽区空位以及手卡·墓地是否存在可特殊召唤的目标怪兽
function c45286019.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡·墓地是否存在至少1只满足s.filter条件的怪兽
		and Duel.IsExistingMatchingCard(c45286019.filter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：预计从自己手卡·墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE+LOCATION_HAND)
end
-- ①效果的处理函数：确认空位后从手卡·墓地（适用王家长眠之谷过滤）选1只符合条件的怪兽表侧守备表示特殊召唤，并永久无效化其效果
function c45286019.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否有可用空位，若无则直接结束处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送选择要特殊召唤的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从手卡·墓地选择1只符合条件且不受王家长眠之谷影响的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c45286019.filter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 将选中的怪兽表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		-- 这个效果特殊召唤的怪兽的效果无效化（注册EFFECT_DISABLE使该怪兽场上效果无效，离场或变里侧时重置）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽的效果无效化（注册EFFECT_DISABLE_EFFECT使其发动的效果也无效化，离场或变里侧时重置）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
