--複写機塊コピーボックル
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己场上1只「机块」怪兽为对象才能发动。这张卡从手卡特殊召唤。这个效果特殊召唤的这张卡直到结束阶段当作和作为对象的怪兽同名卡使用。
-- ②：把墓地的这张卡除外，以自己场上1只「机块」怪兽为对象才能发动。从自己的手卡·墓地选1只那只怪兽的同名怪兽特殊召唤。这个效果在这张卡送去墓地的回合不能发动。
function c41830887.initial_effect(c)
	-- ①：以自己场上1只「机块」怪兽为对象才能发动。这张卡从手卡特殊召唤。这个效果特殊召唤的这张卡直到结束阶段当作和作为对象的怪兽同名卡使用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(41830887,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,41830887)
	e1:SetTarget(c41830887.sptg1)
	e1:SetOperation(c41830887.spop1)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1只「机块」怪兽为对象才能发动。从自己的手卡·墓地选1只那只怪兽的同名怪兽特殊召唤。这个效果在这张卡送去墓地的回合不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(41830887,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,41830888)
	-- 设置发动条件为这张卡不是在送去墓地的回合（aux.exccon）
	e2:SetCondition(aux.exccon)
	-- 设置发动代价为把墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c41830887.sptg2)
	e2:SetOperation(c41830887.spop2)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选场上表侧表示的「机块」怪兽
function c41830887.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x14b)
end
-- ①效果的发动检测与取对象处理函数，检查自身能否特殊召唤、怪兽区是否有空位及自己场上是否存在可作为对象的「机块」怪兽
function c41830887.sptg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 【脚本缺陷 YGO304】对象转移校验缺少 chkc:IsControler(tp) 单侧控制者限定，与下方 Duel.IsExistingTarget 仅限定自己场地（LOCATION_MZONE,0）矛盾；若被暗迁士等效果转移对象，可能非法转至对方场上的「机块」怪兽。应改为 chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c41830887.filter(chkc)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c41830887.filter(chkc) end
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己主要怪兽区是否有至少1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己场上是否存在至少1只可作为对象的表侧表示「机块」怪兽
		and Duel.IsExistingTarget(c41830887.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择自己场上1只表侧表示的「机块」怪兽作为对象
	Duel.SelectTarget(tp,c41830887.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记效果处理信息：将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：确认这张卡与对象均与效果保持联系后特殊召唤自身，并为其附加直到结束阶段改变卡名的效果（注：此处取 tc:GetOriginalCode() 而非当前卡名 tc:GetCode()，且在确认 tc:IsRelateToEffect(e) 前即已调用）
function c41830887.spop1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	local code=tc:GetOriginalCode()
	if not (c:IsRelateToEffect(e) and tc:IsRelateToEffect(e)) then return end
	-- 以表侧表示将这张卡特殊召唤到自己场上（分解步骤，以便后续附加效果）
	if Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		-- 这个效果特殊召唤的这张卡直到结束阶段当作和作为对象的怪兽同名卡使用。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(code)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
	-- 结束特殊召唤的分解步骤，正式完成特殊召唤并处理相关时点
	Duel.SpecialSummonComplete()
end
-- ②效果的对象过滤函数：筛选表侧表示的「机块」怪兽，且自己的手卡·墓地（排除自身）存在可特殊召唤的其同名怪兽
function c41830887.spfilter1(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x14b)
		-- 检查自己的手卡·墓地（排除作为代价除外的这张卡）是否存在至少1只与该怪兽同名的可特殊召唤怪兽
		and Duel.IsExistingMatchingCard(c41830887.spfilter2,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,e:GetHandler(),e,tp,c:GetCode())
end
-- 特殊召唤目标过滤函数：筛选与指定卡号同名且可特殊召唤的怪兽
function c41830887.spfilter2(c,e,tp,code)
	return c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动检测与取对象处理函数，检查自己怪兽区空位及是否存在符合条件的对象「机块」怪兽
function c41830887.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c41830887.spfilter1(chkc,e,tp) end
	-- 检查自己主要怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己场上是否存在满足条件的「机块」怪兽作为对象
		and Duel.IsExistingTarget(c41830887.spfilter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 提示玩家选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家选择自己场上1只满足条件的「机块」怪兽作为对象
	Duel.SelectTarget(tp,c41830887.spfilter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 登记效果处理信息：从自己手卡·墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- ②效果的处理函数：确认对象仍在场且表侧表示后，从自己的手卡·墓地选1只其同名怪兽特殊召唤
function c41830887.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 提示玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 【脚本缺陷 YGO384】从混合区域（LOCATION_HAND+LOCATION_GRAVE）非取对象选择怪兽特殊召唤离墓，但未使用 aux.NecroValleyFilter 包装 spfilter2。因王家长眠之谷的 disop 仅在参数严格等于 LOCATION_GRAVE 时自动无效，此处未手动过滤会导致在王家长眠之谷存在时仍可能非法从墓地特殊召唤。应改为 aux.NecroValleyFilter(c41830887.spfilter2)。
		local g=Duel.SelectMatchingCard(tp,c41830887.spfilter2,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp,tc:GetCode())
		if g:GetCount()>0 then
			-- 将选中的同名怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
