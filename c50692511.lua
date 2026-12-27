--RR－コール
-- 效果：
-- 「急袭猛禽-呼唤」在1回合只能发动1张，这张卡发动的回合，自己不是「急袭猛禽」怪兽不能特殊召唤。
-- ①：以自己场上1只「急袭猛禽」怪兽为对象才能发动。那1只同名怪兽从手卡·卡组守备表示特殊召唤。
function c50692511.initial_effect(c)
	-- ①：以自己场上1只「急袭猛禽」怪兽为对象才能发动。那1只同名怪兽从手卡·卡组守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,50692511+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c50692511.cost)
	e1:SetTarget(c50692511.target)
	e1:SetOperation(c50692511.activate)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器50692511，监测本回合玩家的特殊召唤操作是否违反「急袭猛禽」自肃限制。【规则严谨性提示 YGO346】过滤函数未校验 c:IsFaceup()，按 OCG 裁定里侧特召的怪兽不具备公开字段信息，若本回合曾里侧特召「急袭猛禽」怪兽，建议在 counterfilter 中补充 c:IsFaceup() 判定。
	Duel.AddCustomActivityCounter(50692511,ACTIVITY_SPSUMMON,c50692511.counterfilter)
end
-- 活动计数器过滤函数：返回该卡是否含有「急袭猛禽」(0xba)字段（未满足此条件的特召会被计入违规次数）。【规则严谨性提示 YGO346】未校验 c:IsFaceup()，里侧特召时缺乏公开字段判定，建议改为 c:IsFaceup() and c:IsSetCard(0xba)。
function c50692511.counterfilter(c)
	return c:IsSetCard(0xba)
end
-- 发动代价函数：发动前检查本回合是否未特殊召唤过非「急袭猛禽」怪兽；发动时注册直到回合结束的自肃效果，禁止特殊召唤「急袭猛禽」以外的怪兽。
function c50692511.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合自己违规特殊召唤（非「急袭猛禽」怪兽）的活动计数是否为0。
	if chk==0 then return Duel.GetCustomActivityCount(50692511,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是「急袭猛禽」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabelObject(e)
	e1:SetTarget(c50692511.splimit)
	-- 向自己玩家注册该回合结束时重置的特殊召唤限制效果。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的过滤函数：禁止特殊召唤不含有「急袭猛禽」(0xba)字段的怪兽。
function c50692511.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0xba)
end
-- 对象怪兽过滤函数：筛选自己场上表侧表示的「急袭猛禽」怪兽，且手卡或卡组中存在可被守备表示特殊召唤的同名怪兽。
function c50692511.filter1(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0xba)
		-- 检查自己手卡或卡组中是否存在至少1只与对象怪兽同名且可被表侧守备表示特殊召唤的怪兽。
		and Duel.IsExistingMatchingCard(c50692511.filter2,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp,c:GetCode())
end
-- 待特召怪兽过滤函数：筛选与指定卡号相同且可被该效果以表侧守备表示特殊召唤的怪兽。
function c50692511.filter2(c,e,tp,code)
	return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 发动时的取对象与校验函数：对象转移时确认对象为自己怪兽区且卡号与记录值相同；发动时确认怪兽区有空位且存在符合条件的对象。
function c50692511.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsCode(e:GetLabel()) end
	-- 检查自己主要怪兽区域是否存在至少1个可用空格用于特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己怪兽区域是否存在至少1只满足filter1且可成为对象的「急袭猛禽」怪兽。
		and Duel.IsExistingTarget(c50692511.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 向自己玩家发送选择提示：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让自己从自己怪兽区域选择1只符合条件的「急袭猛禽」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c50692511.filter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	e:SetLabel(g:GetFirst():GetCode())
	-- 设置操作信息：预计从卡组或手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_DECK+LOCATION_HAND)
end
-- 效果结算函数：若自己怪兽区仍有空位且对象表侧怪兽仍与该效果关联，则从手卡或卡组选1只其同名怪兽以表侧守备表示特殊召唤。
function c50692511.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若结算时自己主要怪兽区域已没有空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local code=tc:GetCode()
		-- 向自己玩家发送选择提示：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让自己从手卡或卡组中选择1只与对象当前卡号相同且可表侧守备表示特召的怪兽。
		local g=Duel.SelectMatchingCard(tp,c50692511.filter2,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp,code)
		if g:GetCount()>0 then
			-- 将该怪兽以表侧守备表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		end
	end
end
