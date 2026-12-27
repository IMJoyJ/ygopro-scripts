--六武衆の影忍術
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把自己场上1只怪兽送去墓地，以除外的1只自己的「六武众」怪兽为对象才能发动。那只怪兽特殊召唤。
function c79968632.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：把自己场上1只怪兽送去墓地，以除外的1只自己的「六武众」怪兽为对象才能发动。那只怪兽特殊召唤。（注：target的chkc分支缺少控制者限定，且GetLocationCount(tp,LOCATION_MZONE)>-1未排除额外怪兽区怪兽，详见第27-28行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,79968632+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c79968632.cost)
	e1:SetTarget(c79968632.target)
	e1:SetOperation(c79968632.activate)
	c:RegisterEffect(e1)
end
-- ①效果的Cost函数：检查自己怪兽区是否有可作为代价送去墓地的怪兽，选择1只送去墓地。（注：此处未配合GetMZoneCount检查送墓后是否确实能腾出主要怪兽区空位，详见第28行缺陷说明）
function c79968632.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：确认自己怪兽区至少存在1只可以作为代价送去墓地的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送选择提示信息：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己从自己怪兽区选择1只可以作为代价送去墓地的怪兽。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGraveAsCost,tp,LOCATION_MZONE,0,1,1,nil)
	-- 将所选的自己怪兽以代价原因（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 定义①效果的特殊召唤过滤函数：检查除外区的卡是否为表侧表示、「六武众」(0x103d)字段，且能被本效果正常特殊召唤。
function c79968632.filter(c,e,tp)
	return c:IsFaceup() and c:IsSetCard(0x103d) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的Target函数：验证对象转移chkc、检查特殊召唤空位及除外区是否有符合条件的「六武众」怪兽，选择1只作为对象并设置特殊召唤操作信息。（注：存在YGO304与YGO355问题）
function c79968632.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【防御性遗漏/YGO304】取对象转移校验缺少单侧控制者限定（and chkc:IsControler(tp)），与下方单侧LOCATION_REMOVED,0的IsExistingTarget和SelectTarget不一致。虽当前OCG暂无可将非场上对象转移至对方除外区的卡，仍属防御性修正，建议补上chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and c79968632.filter(chkc,e,tp) end
	-- 【缺陷/YGO355】Cost可选择额外怪兽区（EMZ）怪兽送去墓地，而此处使用Duel.GetLocationCount(tp,LOCATION_MZONE)>-1会误将EMZ离场计为腾出主要怪兽区空位。当主要怪兽区5格已满且EMZ有怪兽时，GetLocationCount返回0仍满足>-1，导致发动后若送墓EMZ怪兽，场上仍无空位可供特殊召唤。应改用Duel.GetMZoneCount(tp,c)>0在Cost过滤器中联合校验。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 发动合法性检查：确认自己除外区至少存在1只符合filter条件的「六武众」怪兽可作为特殊召唤对象。
		and Duel.IsExistingTarget(c79968632.filter,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向自己发送选择提示信息：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从自己除外区选择1只符合filter条件的「六武众」怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c79968632.filter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：记录本次效果将特殊召唤所选中的1只对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的Operation处理：若自己怪兽区有空位且对象怪兽仍与本效果关联，则将其以表侧表示特殊召唤到自己场上。
function c79968632.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己怪兽区是否仍有可用空位，若无则结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取发动时所选取的除外区对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示正常特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
