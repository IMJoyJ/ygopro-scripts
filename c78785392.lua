--花合わせ
-- 效果：
-- 「花合」在1回合只能发动1张，这张卡发动的回合，自己不是「花札卫」怪兽不能召唤·特殊召唤。
-- ①：从卡组把4只攻击力100的「花札卫」怪兽攻击表示特殊召唤（同名卡最多1张）。这个效果特殊召唤的怪兽的效果无效化，不能为上级召唤而解放。
function c78785392.initial_effect(c)
	-- ①：从卡组把4只攻击力100的「花札卫」怪兽攻击表示特殊召唤（同名卡最多1张）。这个效果特殊召唤的怪兽的效果无效化，不能为上级召唤而解放。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,78785392+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c78785392.cost)
	e1:SetTarget(c78785392.target)
	e1:SetOperation(c78785392.activate)
	c:RegisterEffect(e1)
	-- 注册自定义行为计数器(ACTIVITY_SUMMON)：记录自己本回合是否召唤过不满足c78785392.counterfilter（非「花札卫」）的怪兽。
	Duel.AddCustomActivityCounter(78785392,ACTIVITY_SUMMON,c78785392.counterfilter)
	-- 注册自定义行为计数器(ACTIVITY_SPSUMMON)：记录自己本回合是否特殊召唤过不满足c78785392.counterfilter（非「花札卫」）的怪兽。【轻微裁定提示/YGO346】counterfilter未校验c:IsFaceup()，而ocgcore的card::is_set_card直接读取卡片原始data的setcode不区分表里侧；若本回合曾以里侧守备表示特召「花札卫」怪兽，按OCG公开信息裁定可能与引擎判定有差异，建议按需补充c:IsFaceup()判定。
	Duel.AddCustomActivityCounter(78785392,ACTIVITY_SPSUMMON,c78785392.counterfilter)
end
-- 计数器过滤函数：判断怪兽是否为「花札卫」(0xe6)字段怪兽（未校验IsFaceup，详见第3条YGO346说明）。
function c78785392.counterfilter(c)
	return c:IsSetCard(0xe6)
end
-- 发动代价函数：检查本回合自己是否未召唤/特召过非「花札卫」怪兽，并施加本回合不能召唤·特殊召唤非「花札卫」怪兽的誓约。
function c78785392.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合召唤自定义计数器是否为0（未召唤过非「花札卫」怪兽）。
	if chk==0 then return Duel.GetCustomActivityCount(78785392,tp,ACTIVITY_SUMMON)==0
		-- 检查本回合特殊召唤自定义计数器是否为0（未特殊召唤过非「花札卫」怪兽）。
		and Duel.GetCustomActivityCount(78785392,tp,ACTIVITY_SPSUMMON)==0 end
	-- 「花合」在1回合只能发动1张，这张卡发动的回合，自己不是「花札卫」怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c78785392.sumlimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己注册直到回合结束有效的不能召唤非「花札卫」怪兽的誓约效果。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	-- 向自己注册直到回合结束有效的不能特殊召唤非「花札卫」怪兽的誓约效果。
	Duel.RegisterEffect(e2,tp)
end
-- 召唤/特召限制目标函数：限制所有不是「花札卫」(0xe6)字段的怪兽。
function c78785392.sumlimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0xe6)
end
-- 特召筛选函数：卡组中攻击力100、属于「花札卫」(0xe6)字段且能够以表侧攻击表示特殊召唤的怪兽。
function c78785392.filter(c,e,tp)
	return c:IsAttack(100) and c:IsSetCard(0xe6) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- 发动检查函数：检查未受青眼精灵龙限制、自己怪兽区至少有4个空位、且卡组中满足c78785392.filter的不同卡名怪兽至少有4种。
function c78785392.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区域的可用空格数是否大于3（至少4个空位）。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>3
		-- 检查卡组中满足c78785392.filter的怪兽按卡名去重后的种类数是否大于3（至少4种同名卡最多1张）。
		and Duel.GetMatchingGroup(c78785392.filter,tp,LOCATION_DECK,0,nil,e,tp):GetClassCount(Card.GetCode)>3 end
	-- 设置连锁操作信息：预计从自己卡组特殊召唤4只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,4,tp,LOCATION_DECK)
end
-- ①效果结算函数：在未受青眼精灵龙限制、仍有4个空位且卡组仍有4种不同名目标怪兽时，从卡组选4只卡名互不相同的攻击力100「花札卫」怪兽攻击表示特殊召唤，并为其附加效果无效化与不能用于上级召唤解放的效果。
function c78785392.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 计算最多可特殊召唤的数量（4与当前自己怪兽区可用空位数的较小值）。
	local ct=math.min(4,(Duel.GetLocationCount(tp,LOCATION_MZONE)))
	-- 获取卡组中所有满足c78785392.filter的怪兽组成卡片组。
	local g=Duel.GetMatchingGroup(c78785392.filter,tp,LOCATION_DECK,0,nil,e,tp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if not Duel.IsPlayerAffectedByEffect(tp,59822133)
		and ct>3 and g:GetClassCount(Card.GetCode)>3 then
		-- 向自己显示提示信息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 临时设置全局分组附加检查为aux.dncheck，要求选出的卡片卡名互不相同。
		aux.GCheckAdditional=aux.dncheck
		-- 从满足条件的卡组怪兽中选出恰好4只卡名互不相同的怪兽。
		local g1=g:SelectSubGroup(tp,aux.TRUE,false,4,4)
		-- 清除全局分组附加检查aux.GCheckAdditional，避免影响后续选择操作。
		aux.GCheckAdditional=nil
		local tc=g1:GetFirst()
		while tc do
			-- 尝试将当前怪兽以表侧攻击表示分步特殊召唤到自己场上，成功则为其注册后续减益效果。
			if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK) then
				-- 这个效果特殊召唤的怪兽的效果无效化（注册EFFECT_DISABLE）。
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1,true)
				-- 这个效果特殊召唤的怪兽的效果无效化（注册EFFECT_DISABLE_EFFECT，直到变成里侧表示重置）。
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2,true)
				-- 不能为上级召唤而解放（注册EFFECT_UNRELEASABLE_SUM）。
				local e3=Effect.CreateEffect(c)
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
				e3:SetCode(EFFECT_UNRELEASABLE_SUM)
				e3:SetRange(LOCATION_MZONE)
				e3:SetValue(1)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e3,true)
			end
			tc=g1:GetNext()
		end
		-- 结束分步特殊召唤流程，统一结算4只怪兽的同时特殊召唤及后续事件。
		Duel.SpecialSummonComplete()
	end
end
