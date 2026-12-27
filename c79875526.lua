--アタッチメント・サイバーン
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：以自己场上1只龙族·机械族的「电子」怪兽为对象才能发动。从自己的手卡·场上把这张卡当作装备卡使用给那只怪兽装备。
-- ②：有这张卡装备的怪兽的攻击力上升600。
-- ③：给怪兽装备的这张卡被送去墓地的场合，以这张卡以外的自己墓地1只龙族·机械族的「电子」怪兽为对象才能发动。那只怪兽特殊召唤。
function c79875526.initial_effect(c)
	-- ①：以自己场上1只龙族·机械族的「电子」怪兽为对象才能发动。从自己的手卡·场上把这张卡当作装备卡使用给那只怪兽装备。（注：eqtg的chkc分支缺少自身排除，详见第38行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(79875526,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c79875526.eqtg)
	e1:SetOperation(c79875526.eqop)
	c:RegisterEffect(e1)
	-- ②：有这张卡装备的怪兽的攻击力上升600。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(600)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次。③：给怪兽装备的这张卡被送去墓地的场合，以这张卡以外的自己墓地1只龙族·机械族的「电子」怪兽为对象才能发动。那只怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(79875526,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCountLimit(1,79875526)
	e3:SetCondition(c79875526.spcon)
	e3:SetTarget(c79875526.sptg)
	e3:SetOperation(c79875526.spop)
	c:RegisterEffect(e3)
end
-- 定义①效果的怪兽过滤函数：检查目标是否为表侧表示、龙族或机械族、且字段为「电子」(0x93)的怪兽。
function c79875526.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON+RACE_MACHINE) and c:IsSetCard(0x93)
end
-- ①效果的Target函数：在发动阶段检查魔陷区是否有空位、本卡是否满足场上唯一性、自己怪兽区是否存在除本卡外可成为对象的龙族·机械族「电子」怪兽，并在取对象校验分支检查chkc。（注：chkc分支存在YGO304缺陷）
function c79875526.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】取对象转移校验缺少自身排除（and chkc~=e:GetHandler()），与下方IsExistingTarget和SelectTarget排除e:GetHandler()不一致。由于本卡自身就是龙族「电子」怪兽，在怪兽区发动①时若对方发动暗迁士等转移对象效果，可能将装备对象转移至本卡自身导致异常自装备。应在末尾补充 and chkc~=e:GetHandler()，并建议在eqop中同步校验 tc~=c。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c79875526.filter(chkc) end
	-- 发动合法性检查：确认自己魔法与陷阱区域至少有1个空位（用于放置装备状态的本卡）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and e:GetHandler():CheckUniqueOnField(tp)
		-- 发动合法性检查：确认自己怪兽区至少存在1只除本卡以外符合filter条件的怪兽可作为装备对象。
		and Duel.IsExistingTarget(c79875526.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己发送选择提示信息：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己从自己怪兽区选择1只除本卡以外符合filter条件的怪兽，并将其设置为①效果的连锁对象。
	Duel.SelectTarget(tp,c79875526.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- ①效果的Operation处理：确认本卡仍与效果关联且（若在怪兽区）为表侧表示后，获取对象怪兽；若无法完成装备则将本卡送去墓地，否则将本卡当作装备卡装备给对象怪兽并注册装备对象限制效果。
function c79875526.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取①效果在发动时所选取的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 校验装备合法性：若自己魔陷区无空位、对象怪兽控制权已转给对方、变为里侧表示、不再与本效果关联，或本卡不满足场上唯一性，则进入送墓分支。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) or not c:CheckUniqueOnField(tp) then
		-- 当装备条件在效果处理时不满足时，将本卡以效果原因送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将本卡以tp玩家的装备卡身份装备给对象怪兽tc；若装备失败则直接结束处理。
	if not Duel.Equip(tp,c,tc) then return end
	-- 从自己的手卡·场上把这张卡当作装备卡使用给那只怪兽装备。（为本卡注册仅限装备给该对象怪兽的装备限制效果）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c79875526.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
end
-- 定义装备对象限制函数：仅允许本卡装备给LabelObject所记录的那只对象怪兽。
function c79875526.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- ③效果的发动条件：检查本卡此前是否位于魔法与陷阱区域、此前是否处于装备给怪兽的状态，且并非因失去装备对象（REASON_LOST_TARGET）而被送去墓地。
function c79875526.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_SZONE) and c:GetPreviousEquipTarget() and not c:IsReason(REASON_LOST_TARGET)
end
-- 定义③效果的苏生过滤函数：检查墓地怪兽是否为龙族或机械族、「电子」(0x93)字段，且能被本效果正常特殊召唤。
function c79875526.spfilter(c,e,tp)
	return c:IsRace(RACE_DRAGON+RACE_MACHINE) and c:IsSetCard(0x93) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的Target函数：排除本卡自身，检查自己墓地是否存在符合spfilter条件的怪兽并验证chkc合法性，选择1只作为对象并设置特殊召唤操作信息。
function c79875526.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c79875526.spfilter(chkc,e,tp) and chkc~=c end
	-- 发动合法性检查：确认自己怪兽区至少有1个空位用于特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动合法性检查：确认自己墓地至少存在1只除本卡以外符合spfilter条件的怪兽可作为苏生对象。
		and Duel.IsExistingTarget(c79875526.spfilter,tp,LOCATION_GRAVE,0,1,c,e,tp) end
	-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从自己墓地选择1只除本卡以外符合spfilter条件的怪兽作为③效果的连锁对象。
	local g=Duel.SelectTarget(tp,c79875526.spfilter,tp,LOCATION_GRAVE,0,1,1,c,e,tp)
	-- 设置连锁操作信息：记录本次效果将特殊召唤所选中的1只对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的Operation处理：获取对象怪兽，若该怪兽仍与本效果关联，则将其表侧表示特殊召唤到自己场上。
function c79875526.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取③效果在发动时所选取的墓地对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示正常特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
