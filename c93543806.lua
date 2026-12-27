--先史遺産ソル・モノリス
-- 效果：
-- 1回合1次，选择自己场上1只名字带有「先史遗产」的怪兽才能发动。选择的怪兽的等级变成6星。这个效果发动的回合，自己不能把名字带有「先史遗产」的怪兽以外的怪兽特殊召唤。
function c93543806.initial_effect(c)
	-- 1回合1次，选择自己场上1只名字带有「先史遗产」的怪兽才能发动。选择的怪兽的等级变成6星。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(93543806,0))  --"等级变化"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c93543806.lvcost)
	e1:SetTarget(c93543806.lvtg)
	e1:SetOperation(c93543806.lvop)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器（编号93543806），记录玩家本回合的特殊召唤行为；[诊断确认/YGO346-真缺陷(裁定边界)] counterfilter 仅判定 c:IsSetCard(0x70) 而未校验 c:IsFaceup()，由于 ocgcore 的 card::is_set_card 不检查里侧表示，若本回合以里侧守备表示特召了「先史遗产」怪兽，按 OCG 规则里侧怪兽不具备公开字段信息，本卡计数器却会误返回 true 而漏记该次特召，建议补充 c:IsFaceup() 判定。
	Duel.AddCustomActivityCounter(93543806,ACTIVITY_SPSUMMON,c93543806.counterfilter)
end
-- 活动计数器的过滤函数：若卡片满足「先史遗产」字段则不计入违规特召；[缺陷] 未校验 c:IsFaceup()，里侧特召「先史遗产」怪兽时会被误判为合法（按 OCG 规则里侧怪兽不公开字段），应改为 return c:IsFaceup() and c:IsSetCard(0x70)。
function c93543806.counterfilter(c)
	return c:IsSetCard(0x70)
end
-- 效果①的发动条件/誓约代价函数：发动前检查本回合是否特召过「先史遗产」以外的怪兽，发动后注册本回合不能特召「先史遗产」以外怪兽的誓约限制。
function c93543806.lvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：要求控制者本回合自定义计数器中非「先史遗产」的特殊召唤次数为0。
	if chk==0 then return Duel.GetCustomActivityCount(93543806,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不能把名字带有「先史遗产」的怪兽以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c93543806.splimit)
	-- 在当前回合内为控制者 tp 注册禁止特召非「先史遗产」怪兽的誓约效果 e1。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制过滤函数：返回 true 表示禁止特殊召唤，即禁止「先史遗产」(0x70)以外的怪兽。
function c93543806.splimit(e,c)
	return not c:IsSetCard(0x70)
end
-- 可选对象怪兽过滤函数：表侧表示、属于「先史遗产」(0x70)字段、当前等级不为6且具有等级（排除超量/连接怪兽）。
function c93543806.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x70) and not c:IsLevel(6) and c:IsLevelAbove(1)
end
-- 效果①的目标处理函数：检查并选择自己怪兽区1只符合条件的表侧「先史遗产」怪兽作为对象。
function c93543806.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c93543806.filter(chkc) end
	-- 发动校验：检查自己怪兽区是否存在至少1只可成为对象且满足 filter 条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c93543806.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向控制者 tp 发送选择效果对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让控制者 tp 从自己怪兽区选择1只满足 filter 条件的怪兽作为效果对象。
	Duel.SelectTarget(tp,c93543806.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果①的效果处理函数：若对象怪兽仍为表侧表示且与本效果保持关联，则将其等级变为6。
function c93543806.lvop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 选择的怪兽的等级变成6星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(6)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
