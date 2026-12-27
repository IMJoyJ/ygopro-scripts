--DDD赦俿王デス・マキナ
-- 效果：
-- ←10 【灵摆】 10→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：另一边的自己的灵摆区域有卡存在的场合，以自己的场上·墓地1只灵摆怪兽为对象才能发动。另一边的自己的灵摆区域的卡特殊召唤，作为对象的灵摆怪兽在自己的灵摆区域放置。
-- 【怪兽效果】
-- 恶魔族10星怪兽×2
-- 这张卡也能在自己场上的「DDD」怪兽上面重叠来超量召唤。
-- ①：「DDD 赦俿王 死亡机降神」在自己的怪兽区域只能有1只表侧表示存在。
-- ②：对方场上的怪兽卡的效果发动时才能发动（同一连锁上最多1次）。这张卡2个超量素材取除或自己场上1张「契约书」卡破坏，那张对方的卡作为这张卡的超量素材。
-- ③：自己准备阶段才能发动。这张卡在自己的灵摆区域放置。
function c46593546.initial_effect(c)
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_FIEND),10,2,c46593546.ovfilter,aux.Stringid(46593546,0))  --"是否在「DDD」怪兽上面重叠来超量召唤？"
	c:EnableReviveLimit()
	-- 为这张卡注册灵摆怪兽属性；传入false表示不注册默认的“作为灵摆卡发动”效果（或由其他流程处理）。
	aux.EnablePendulumAttribute(c,false)
	c:SetUniqueOnField(1,0,46593546,LOCATION_MZONE)
	-- ①：另一边的自己的灵摆区域有卡存在的场合，以自己的场上·墓地1只灵摆怪兽为对象才能发动。另一边的自己的灵摆区域的卡特殊召唤，作为对象的灵摆怪兽在自己的灵摆区域放置。（注意：spop第69行直接将c作为排除参数传入Duel.GetFirstMatchingCard且未校验IsRelateToEffect，属YGO345真实缺陷。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(46593546,1))  --"特殊召唤灵摆区域的怪兽"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,46593546)
	e1:SetTarget(c46593546.sptg)
	e1:SetOperation(c46593546.spop)
	c:RegisterEffect(e1)
	-- ②：对方场上的怪兽卡的效果发动时才能发动（同一连锁上最多1次）。这张卡2个超量素材取除或自己场上1张「契约书」卡破坏，那张对方的卡作为这张卡的超量素材。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(46593546,2))  --"发动效果的怪兽作为超量素材"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_CHAINING)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(c46593546.ovlcon)
	e2:SetTarget(c46593546.ovltg)
	e2:SetOperation(c46593546.ovlop)
	c:RegisterEffect(e2)
	-- ③：自己准备阶段才能发动。这张卡在自己的灵摆区域放置。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(46593546,3))  --"这张卡在自己的灵摆区域放置"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c46593546.pencon)
	e3:SetTarget(c46593546.pentg)
	e3:SetOperation(c46593546.penop)
	c:RegisterEffect(e3)
end
-- 定义重叠超量召唤的素材过滤函数ovfilter，筛选己方场上表侧表示的「DDD」怪兽。
function c46593546.ovfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x10af)
end
-- 定义①灵摆效果的对象过滤函数sptgfilter，筛选己方表侧表示或墓地的灵摆怪兽且未被禁止放置。
function c46593546.sptgfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden()
end
-- 定义①灵摆效果的对象选择与合法性检查函数sptg。
function c46593546.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and c46593546.sptgfilter(chkc) end
	local c=e:GetHandler()
	-- 获取己方灵摆区域中除本卡自身c以外的另一张卡tc。
	local tc=Duel.GetFirstMatchingCard(nil,tp,LOCATION_PZONE,0,c)
	-- 检查另一边灵摆区域的卡tc存在、己方主要怪兽区有空位且tc可以被本效果特殊召唤。
	if chk==0 then return tc and Duel.GetMZoneCount(tp)>0 and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 且检查己方怪兽区域或墓地存在至少1只满足sptgfilter条件的对象灵摆怪兽。
		and Duel.IsExistingTarget(c46593546.sptgfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	-- 向发动玩家发送提示信息，提示选择要放置到灵摆区域的卡。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(46593546,4))  --"请选择要放置到灵摆区域的卡"
	-- 让发动玩家从己方怪兽区域·墓地选择1只满足条件的灵摆怪兽作为对象。
	local g=Duel.SelectTarget(tp,c46593546.sptgfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
	-- 登记将另一边灵摆区域的卡tc特殊召唤的OperationInfo。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,tc,1,0,0)
	if g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 若选择的灵摆怪兽位于墓地，则额外登记CATEGORY_LEAVE_GRAVE的OperationInfo。
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
	end
end
-- 定义①灵摆效果的处理函数spop：特殊召唤另一边灵摆区域的卡，成功后将对象灵摆怪兽放置到自己的灵摆区域。（注意第69行直接传入c作排除参数的YGO345问题。）
function c46593546.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实缺陷/YGO345】在效果处理中直接向Duel.GetFirstMatchingCard传入c作为排除卡，且未校验c:IsRelateToEffect(e)。若连锁中本卡曾离开灵摆区域再返回（规则上应视为不同的卡），本行仍会错误地将返回后的本卡排除而非视为另一张卡。应使用aux.ExceptThisCard(e)（或按灵摆效果处理规则在开头校验c:IsRelateToEffect(e)）。
	local tc=Duel.GetFirstMatchingCard(nil,tp,LOCATION_PZONE,0,c)
	-- 获取作为对象的己方灵摆怪兽fc。
	local fc=Duel.GetFirstTarget()
	-- 若另一边的灵摆区域的卡tc存在且己方仍有主要怪兽区空位。
	if tc and Duel.GetMZoneCount(tp)>0
		-- 且将tc以表侧表示特殊召唤成功（数量大于0）。
		and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
		and fc:IsRelateToEffect(e) then
		-- 将对象灵摆怪兽fc表侧表示放置到自己的灵摆区域并使其效果适用。
		Duel.MoveToField(fc,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
-- 定义②效果的发动条件函数ovlcon：检查对方场上的卡（含灵摆区/魔陷区的怪兽卡）原种类为怪兽且在场上发动效果或作为卡片发动。
function c46593546.ovlcon(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	return rc:IsControler(1-tp) and rc:GetOriginalType()&TYPE_MONSTER~=0
		and (re:GetActivateLocation()&LOCATION_ONFIELD~=0 or re:IsHasType(EFFECT_TYPE_ACTIVATE))
end
-- 定义②效果的过滤函数ovltgfilter，筛选己方场上表侧表示的「契约书」卡。
function c46593546.ovltgfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xae)
end
-- 定义②效果的发动检查函数ovltg：检查本卡是超量怪兽、能取除2个超量素材或存在可破坏的「契约书」卡，且对方发动效果的卡与该效果有联系并可作为超量素材。
function c46593546.ovltg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	if chk==0 then return c:IsType(TYPE_XYZ)
		and (c:CheckRemoveOverlayCard(tp,2,REASON_EFFECT)
			-- 或检查己方场上是否存在至少1张满足ovltgfilter条件的「契约书」卡。
			or Duel.IsExistingMatchingCard(c46593546.ovltgfilter,tp,LOCATION_ONFIELD,0,1,nil))
		and rc:IsRelateToEffect(re) and rc:IsCanOverlay() end
end
-- 定义②效果的处理函数ovlop：在取除本卡2个超量素材或破坏己方场上1张「契约书」卡之间选择执行，成功后将对方发动效果的卡作为本卡的超量素材。
function c46593546.ovlop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	local opt1=c:IsRelateToEffect(e) and c:CheckRemoveOverlayCard(tp,2,REASON_EFFECT)
	-- 检查己方场上是否存在可破坏的表侧表示「契约书」卡（决定选项2是否可选）。
	local opt2=Duel.IsExistingMatchingCard(c46593546.ovltgfilter,tp,LOCATION_ONFIELD,0,1,nil)
	local result=0
	if not opt1 and not opt2 then return end
	if opt1 and not opt2 then result=0 end
	if opt2 and not opt1 then result=1 end
	-- 若两个选项均可执行，则让发动玩家选择“取除2个超量素材”或“破坏自己场上1张「契约书」卡”。
	if opt1 and opt2 then result=Duel.SelectOption(tp,aux.Stringid(46593546,5),aux.Stringid(46593546,6)) end  --"这张卡2个超量素材取除/自己场上1张「契约书」卡破坏"
	if result==0 then
		result=c:RemoveOverlayCard(tp,2,2,REASON_EFFECT)
	else
		-- 向发动玩家发送提示信息，提示选择要破坏的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让发动玩家从己方场上选择1张表侧表示的「契约书」卡。
		local g=Duel.SelectMatchingCard(tp,c46593546.ovltgfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
		-- 为选中的卡显示对象选择动画提示。
		Duel.HintSelection(g)
		-- 以效果原因破坏选中的「契约书」卡并记录实际破坏数量。
		result=Duel.Destroy(g,REASON_EFFECT)
	end
	if result>0 and c:IsRelateToEffect(e)
		and rc:IsRelateToEffect(re) and rc:IsControler(1-tp) and not rc:IsImmuneToEffect(e) then
		local og=rc:GetOverlayGroup()
		if og:GetCount()>0 then
			-- 若对方那张卡本身带有超量素材，则先以规则原因将其原超量素材送去墓地。
			Duel.SendtoGrave(og,REASON_RULE)
		end
		-- 将对方发动效果的卡作为本卡的超量素材叠放。
		Duel.Overlay(c,rc)
	end
end
-- 定义③效果的发动条件函数pencon，限定在自己准备阶段发动。
function c46593546.pencon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为本卡控制者（自己）。
	return Duel.GetTurnPlayer()==tp
end
-- 定义③效果的发动检查函数pentg，检查自己是否有可用的灵摆区域空位。
function c46593546.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方灵摆区域序号0或1是否至少有一处为空且可用。
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 定义③效果的处理函数penop：若本卡仍与效果有联系，则将本卡表侧表示放置到自己的灵摆区域。
function c46593546.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将本卡表侧表示移动到己方的灵摆区域并适用灵摆效果。
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
