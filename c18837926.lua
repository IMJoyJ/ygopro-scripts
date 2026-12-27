--切れぎみ隊長
-- 效果：
-- ①：这张卡召唤成功时，以自己墓地1只4星以下的怪兽为对象才能发动。那只怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
function c18837926.initial_effect(c)
	-- ①：这张卡召唤成功时，以自己墓地1只4星以下的怪兽为对象才能发动。那只怪兽守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(18837926,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c18837926.sptg)
	e1:SetOperation(c18837926.spop)
	c:RegisterEffect(e1)
end
-- 定义筛选函数，判断目标卡是否为可特殊召唤的4星以下怪兽。（注：第16行 IsCanBeSpecialSummoned 省略了第6参数 POS_FACEUP_DEFENSE，详见该行诊断说明）
function c18837926.filter(c,e,tp)
	-- 判断卡片是否为4星以下且可被特殊召唤。（真实缺陷 YGO311：spop 仅以 POS_FACEUP_DEFENSE 守备表示特殊召唤，但此处省略第6参数 sumpos 默认按 POS_FACEUP 检查；虽 c:IsLevelBelow(4) 已排除连接怪兽，但在表示形式封锁下仍会导致发动/选对象时误判，实际无法特召，应补传 POS_FACEUP_DEFENSE）
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动时处理函数：确认是否满足发动条件（自己墓地存在符合条件的4星以下怪兽且主要怪兽区有空位），并处理对象转移校验。
function c18837926.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c18837926.filter(chkc,e,tp) end
	-- 检查自己墓地是否存在至少1只符合 filter 条件的、可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c18837926.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 检查自己主要怪兽区是否有至少1个可用空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 向控制者发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地选择1只符合条件的怪兽作为发动对象。
	local g=Duel.SelectTarget(tp,c18837926.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：特殊召唤对象组g中的1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数：若对象与效果仍有联系，则将其守备表示特殊召唤并使其效果无效化。
function c18837926.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与效果有联系，则尝试分步以表侧守备表示将其特殊召唤至自己场上。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 这个效果特殊召唤的怪兽的效果无效化。（施加 EFFECT_DISABLE，离场或变里侧时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽的效果无效化。（施加 EFFECT_DISABLE_EFFECT，并通过 SetValue(RESET_TURN_SET) 确保变里侧时重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 结束分步特殊召唤流程，正式完成特殊召唤并触发相关时点。
	Duel.SpecialSummonComplete()
end
