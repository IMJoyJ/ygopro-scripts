--ダブルフィン・シャーク
-- 效果：
-- 这张卡召唤成功时，可以从自己墓地选择1只3星或者4星的鱼族·水属性怪兽表侧守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。这个效果发动的回合，自己不能把水属性以外的怪兽特殊召唤。
function c64319467.initial_effect(c)
	-- 这张卡召唤成功时，可以从自己墓地选择1只3星或者4星的鱼族·水属性怪兽表侧守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(64319467,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCost(c64319467.spcost)
	e1:SetTarget(c64319467.sptg)
	e1:SetOperation(c64319467.spop)
	c:RegisterEffect(e1)
	-- 注册自定义行动计数器（ID=64319467，类型为特殊召唤），记录玩家本回合是否特殊召唤过不满足 counterfilter 的怪兽；[Info / YGO346] counterfilter 未校验 IsFaceup()，按 OCG 裁定里侧特召的怪兽不具备公开属性，若以里侧表示特召水属性怪兽可能会被误判为符合水属性条件而漏计。
	Duel.AddCustomActivityCounter(64319467,ACTIVITY_SPSUMMON,c64319467.counterfilter)
end
-- 行动计数器的过滤函数：判断怪兽是否为水属性（返回 true 则不计入非水属性特召限制）；存在 YGO346 提示的缺失 c:IsFaceup() 问题，且未排除水属性与其他属性并存的多属性怪兽（对照 fid=23509）。
function c64319467.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER)
end
-- 效果 e1 的发动代价（Cost）函数：检查本回合是否未特殊召唤过非水属性怪兽，并在发动时施加直到回合结束时不能特殊召唤水属性以外怪兽的誓约限制。
function c64319467.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检测：确认己方本回合自定义特殊召唤计数器为 0（即此前未特殊召唤过不满足 counterfilter 的怪兽）。
	if chk==0 then return Duel.GetCustomActivityCount(64319467,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不能把水属性以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c64319467.splimit)
	-- 向玩家 tp 注册上述持续至回合结束时的特殊召唤限制效果 e1（作为誓约）。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的目标过滤函数：返回 true 的怪兽将被禁止特殊召唤。
function c64319467.splimit(e,c)
	-- [Warning / YGO392] 直接比较 GetAttribute()~=ATTRIBUTE_WATER 是脆弱写法：对于属性值为 0 的异常情况会误判，按引擎规范与官方 FAQ（fid=23509，水属性兼其他属性的多属性怪兽同样视作「水属性以外」），建议改用 c:IsNonAttribute(ATTRIBUTE_WATER) 或 c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_WATER)（不过对于普通多属性怪兽，该式与按位排除水属性结果一致，仅在语义规范性与属性为0的边界上存在隐患）。
	return c:GetAttribute()~=ATTRIBUTE_WATER
end
-- 墓地苏生对象过滤函数：检查卡片是否为 3 星或 4 星、鱼族、水属性，且能由本效果表侧守备表示特殊召唤。
function c64319467.filter(c,e,tp)
	return c:IsLevel(3,4) and c:IsRace(RACE_FISH) and c:IsAttribute(ATTRIBUTE_WATER)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 效果 e1 的目标（Target）函数：校验转对象合法性、检查己方怪兽区空位与墓地符合条件的对象，并选择 1 只取对象登记操作信息。
function c64319467.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c64319467.filter(chkc,e,tp) end
	-- 发动前检测：检查己方怪兽区至少有 1 个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动前检测：检查己方墓地至少存在 1 只满足 filter 条件的怪兽可以成为效果对象。
		and Duel.IsExistingTarget(c64319467.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向玩家 tp 发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家 tp 从自己墓地选择 1 只满足 filter 条件的怪兽作为本次效果的对象。
	local g=Duel.SelectTarget(tp,c64319467.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记连锁操作信息：本次效果预计特殊召唤对象怪兽 g（1 只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果 e1 的处理（Operation）函数：若对象仍与效果有联系，则以表侧守备表示分步特殊召唤至自己场上，并附加离场或变里侧时重置的效果无效状态。
function c64319467.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽是否仍与本效果有联系（未离墓），并尝试分步将其表侧守备表示特殊召唤至己方场上。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 这个效果特殊召唤的怪兽的效果无效化。（授予 EFFECT_DISABLE 无效化其场上效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果特殊召唤的怪兽的效果无效化。（授予 EFFECT_DISABLE_EFFECT 无效化其发动的效果，并设置 RESET_TURN_SET 以在变里侧时正确重置）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 结束分步特殊召唤流程，正式完成特殊召唤并处理相关时点与后续事件。
	Duel.SpecialSummonComplete()
end
