--春化精の女神 ヴェーラ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以对方场上1只表侧表示怪兽为对象才能发动。得到那只怪兽的控制权。这个效果得到控制权的怪兽变成地属性。
-- ②：对方回合，以自己墓地1只地属性怪兽为对象才能发动。那只怪兽特殊召唤。
-- ③：1回合1次，对方发动的怪兽的效果处理时，自己场上有地属性怪兽5只以上存在的场合，可以把那个发动的效果无效并破坏。
function c55125728.initial_effect(c)
	-- ①：以对方场上1只表侧表示怪兽为对象才能发动。得到那只怪兽的控制权。这个效果得到控制权的怪兽变成地属性。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55125728,0))
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,55125728)
	e1:SetTarget(c55125728.cttg)
	e1:SetOperation(c55125728.ctop)
	c:RegisterEffect(e1)
	-- ②：对方回合，以自己墓地1只地属性怪兽为对象才能发动。那只怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55125728,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,55125729)
	e2:SetCondition(c55125728.spcon)
	e2:SetTarget(c55125728.sptg)
	e2:SetOperation(c55125728.spop)
	c:RegisterEffect(e2)
	-- ③：1回合1次，对方发动的怪兽的效果处理时，自己场上有地属性怪兽5只以上存在的场合，可以把那个发动的效果无效并破坏。
	local e3=Effect.CreateEffect(c)
	-- 【诊断确认·冗余代码（Info/YGO402）】e3 为 EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS（效果处理时不入连锁适用），ocgcore 仅对入连锁发动效果使用 SetCategory，此处设置 CATEGORY_DISABLE+CATEGORY_DESTROY 无实际规则作用，属冗余写法（不影响实际运行效果），可移除。
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVING)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c55125728.discon)
	e3:SetOperation(c55125728.disop)
	c:RegisterEffect(e3)
end
-- ①效果的过滤函数：筛选表侧表示且可以改变控制权的怪兽。
function c55125728.ctfilter(c)
	return c:IsControlerCanBeChanged() and c:IsFaceup()
end
-- ①效果的对象检查函数：检查并选择对方场上1只可夺取控制权的表侧表示怪兽作为对象。
function c55125728.cttg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c55125728.ctfilter(chkc) end
	-- 时点检查（chk==0）：确认对方怪兽区存在至少1只符合条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c55125728.ctfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择要改变控制权的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 从对方怪兽区选择1只符合条件的表侧表示怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c55125728.ctfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计获得所选对象怪兽的控制权。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
end
-- ①效果的处理函数：若对象仍有关联且成功获得控制权，则施加单卡效果将其属性变为地属性。
function c55125728.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果发动时所选的对方怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与效果有联系，并尝试将其控制权永久转移给自己。
	if tc:IsRelateToEffect(e) and Duel.GetControl(tc,tp)~=0 then
		-- 这个效果得到控制权的怪兽变成地属性（施加 EFFECT_CHANGE_ATTRIBUTE 为 ATTRIBUTE_EARTH，标准重置条件）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e1:SetValue(ATTRIBUTE_EARTH)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
-- ②效果的发动条件函数：仅限对方回合发动。
function c55125728.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家为对方（1-tp）。
	return Duel.GetTurnPlayer()==1-tp
end
-- ②效果的墓地目标过滤函数：筛选可被此效果特殊召唤的地属性怪兽。
function c55125728.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的对象检查函数：检查场上有空怪兽格且自己墓地存在符合条件的地属性怪兽。
function c55125728.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c55125728.spfilter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否有至少1个可用空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可作为对象的地属性怪兽。
		and Duel.IsExistingTarget(c55125728.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的地属性怪兽作为发动对象。
	local g=Duel.SelectTarget(tp,c55125728.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：预计从墓地特殊召唤所选的地属性怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数：若场上有空位且对象仍有关联，则将其表侧特殊召唤。
function c55125728.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己主要怪兽区是否有空位，无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取②效果发动时所选的墓地地属性怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以表侧表示特殊召唤对象怪兽到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ③效果的计数过滤函数：筛选表侧表示的地属性怪兽。
function c55125728.disfilter(c)
	return c:IsAttribute(ATTRIBUTE_EARTH) and c:IsFaceup()
end
-- ③效果的适用条件：对方发动的怪兽效果、该连锁可被无效、自己场上有5只以上表侧地属性怪兽，且本回合未适用过该效果。
function c55125728.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查连锁发动者为对方（1-tp）、该连锁效果可被无效且发动源为怪兽效果。
	return rp==1-tp and Duel.IsChainDisablable(ev) and re:IsActiveType(TYPE_MONSTER)
		-- 检查自己场上表侧表示的地属性怪兽数量是否达到5只以上。
		and Duel.GetMatchingGroupCount(c55125728.disfilter,tp,LOCATION_MZONE,0,nil)>=5
		and e:GetHandler():GetFlagEffect(55125728)<=0
end
-- ③效果的处理函数：询问玩家是否适用效果；选择是则提示卡动画、无效该效果并尝试破坏其发动卡，然后登记本回合已使用标记。
function c55125728.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 弹出是/否询问玩家是否适用「春化精的女神 春」的③效果来无效对方的怪兽效果。
	if Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(55125728,2)) then  --"是否适用「春化精的女神 春」的效果来无效？"
		-- 向双方显示「春化精的女神 春」的卡片动画，提示不入连锁的效果正在适用。
		Duel.Hint(HINT_CARD,0,55125728)
		local rc=re:GetHandler()
		-- 无效该连锁（ev）的效果，若成功且发动卡仍与原连锁有联系则进入破坏分支。
		if Duel.NegateEffect(ev) and rc:IsRelateToEffect(re) then
			-- 以效果破坏那张发动了效果的怪兽卡。
			Duel.Destroy(rc,REASON_EFFECT)
		end
		e:GetHandler():RegisterFlagEffect(55125728,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(55125728,3))  --"已使用过效果"
	end
end
