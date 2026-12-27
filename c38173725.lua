--アークジェット・ライトクラフター
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：自己场上没有怪兽存在的场合，这张卡可以不用解放作召唤。
-- ②：这张卡召唤·特殊召唤成功的场合，以自己墓地1只8星以下的机械族怪兽为对象才能发动。那只怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的等级变成9星，效果无效化。
-- ③：只要这张卡在怪兽区域存在，自己不是机械族超量怪兽不能从额外卡组特殊召唤。
function c38173725.initial_effect(c)
	-- ①：自己场上没有怪兽存在的场合，这张卡可以不用解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38173725,0))
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	-- 设置e1的作用区域为手卡。【静态误报/引擎合法惯用法说明】ocgcore的effect::is_available()仅在设置了EFFECT_FLAG_SINGLE_RANGE时才检查SetRange，因此该行范围限制确实不生效；但EFFECT_SUMMON_PROC是召唤规则效果，通常只在手卡通常召唤流程中被filter_effect/check_summon_procedure判定，此处无需也应避免随意添加EFFECT_FLAG_SINGLE_RANGE（否则会额外触发STATUS_EFFECT_ENABLED等状态检查）。
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c38173725.ntcon)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤成功的场合，以自己墓地1只8星以下的机械族怪兽为对象才能发动。那只怪兽守备表示特殊召唤。这个效果特殊召唤的怪兽的等级变成9星，效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(38173725,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,38173725)
	e2:SetTarget(c38173725.sptg)
	e2:SetOperation(c38173725.spop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：只要这张卡在怪兽区域存在，自己不是机械族超量怪兽不能从额外卡组特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTargetRange(1,0)
	e4:SetTarget(c38173725.splimit)
	c:RegisterEffect(e4)
end
-- e1的召唤规则条件函数：允许在自己场上没有怪兽时不用解放通常召唤这张卡。
function c38173725.ntcon(e,c,minc)
	if c==nil then return true end
	return minc==0 and c:IsLevelAbove(5)
		-- 检查自己怪兽区域的卡片数量是否为0。
		and Duel.GetFieldGroupCount(c:GetControler(),LOCATION_MZONE,0)==0
		-- 检查自己怪兽区域是否有可用的空格。
		and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- e2的苏生对象过滤函数：筛选等级8以下、机械族且能被守备表示特殊召唤的怪兽。
function c38173725.spfilter(c,e,tp)
	return c:IsLevelBelow(8) and c:IsRace(RACE_MACHINE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- e2的目标函数：检查空格与对象并从自己墓地选择1只符合条件的怪兽作为对象。
function c38173725.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c38173725.spfilter(chkc,e,tp) end
	-- 发动检查：确认自己怪兽区域存在可用的空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认自己墓地存在至少1只符合条件的取对象目标怪兽。
		and Duel.IsExistingTarget(c38173725.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己发送选择特殊召唤卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从自己墓地选择1只符合条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c38173725.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记当前连锁将要特殊召唤该对象怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- e2的处理函数：将对象怪兽守备表示特殊召唤，并赋予其效果无效化与等级变为9星的效果。
function c38173725.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的苏生对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽仍与效果关联，则将其表侧守备表示特殊召唤（分步处理）。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
		-- 无效该怪兽的效果（EFFECT_DISABLE，离场或变为里侧时重置）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 无效该怪兽已发动的效果（EFFECT_DISABLE_EFFECT，离场或变为里侧时重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 将该怪兽的等级变更为9星（离场或变为里侧时重置）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_CHANGE_LEVEL)
		e3:SetValue(9)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
	end
	-- 结束分步特殊召唤流程并正式完成特殊召唤结算。
	Duel.SpecialSummonComplete()
end
-- e4的特殊召唤限制目标函数：禁止从额外卡组特殊召唤机械族超量怪兽以外的怪兽。
function c38173725.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsLocation(LOCATION_EXTRA) and not (c:IsRace(RACE_MACHINE) and c:IsType(TYPE_XYZ))
end
