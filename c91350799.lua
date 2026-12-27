--マドルチェ・ホーットケーキ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：以自己墓地1只怪兽为对象才能发动。那只怪兽除外，从卡组把「魔偶甜点·热香饼猫头鹰」以外的1只「魔偶甜点」怪兽特殊召唤。
-- ②：这张卡被对方破坏送去墓地的场合发动。这张卡回到卡组。
function c91350799.initial_effect(c)
	-- ②：这张卡被对方破坏送去墓地的场合发动。这张卡回到卡组。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91350799,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c91350799.retcon)
	e1:SetTarget(c91350799.rettg)
	e1:SetOperation(c91350799.retop)
	c:RegisterEffect(e1)
	-- ①：以自己墓地1只怪兽为对象才能发动。那只怪兽除外，从卡组把「魔偶甜点·热香饼猫头鹰」以外的1只「魔偶甜点」怪兽特殊召唤。【真实缺陷/YGO402】e2的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_REMOVE。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(91350799,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,91350799)
	e2:SetTarget(c91350799.sptg)
	e2:SetOperation(c91350799.spop)
	c:RegisterEffect(e2)
end
-- ②效果发动条件retcon：检查这张卡是否因破坏原因、由对方玩家导致送去墓地，且送墓前的控制者是自己。
function c91350799.retcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_DESTROY) and e:GetHandler():GetReasonPlayer()==1-tp
		and e:GetHandler():IsPreviousControler(tp)
end
-- ②效果目标函数rettg：必发诱发效果，chk==0返回true，并登记将自身回到卡组的操作信息。
function c91350799.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计将自身回到卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end
-- ②效果处理retop：若这张卡仍与本效果关联，则将其返回卡组并洗牌。
function c91350799.retop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 以效果原因将自身返回持有者卡组并标记洗牌（SEQ_DECKSHUFFLE）。
		Duel.SendtoDeck(e:GetHandler(),nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ①效果墓地对象筛选函数rmfilter：筛选怪兽卡且可被除外（但内部误用了代价专用谓词）。
function c91350799.rmfilter(c)
	-- 【真实缺陷/YGO352】误用了代价专用谓词c:IsAbleToRemoveAsCost()来筛选效果对象。本效果的除外发生在处理阶段Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)，属于效果除外而非发动代价；在存在区分“能否作为代价除外”与“能否因效果除外”的效果影响时会导致可发动判定出错。应改用c:IsAbleToRemove()。
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- ①效果卡组特召筛选函数filter：筛选卡名字段为「魔偶甜点」(0x71)、卡名不是「魔偶甜点·热香饼猫头鹰」(91350799)且能被正常特殊召唤的怪兽。
function c91350799.filter(c,e,tp)
	return c:IsSetCard(0x71) and not c:IsCode(91350799) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果目标函数sptg：校验自己怪兽区有空位、自己墓地存在符合rmfilter的对象怪兽、卡组存在可特召的「魔偶甜点」怪兽。
function c91350799.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c91350799.rmfilter(chkc) end
	-- 在合法性检查阶段（chk==0），确认自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己墓地存在至少1只满足rmfilter且可作为对象的怪兽。
		and Duel.IsExistingTarget(c91350799.rmfilter,tp,LOCATION_GRAVE,0,1,nil)
		-- 确认自己卡组存在至少1只满足filter的可特召「魔偶甜点」怪兽。
		and Duel.IsExistingMatchingCard(c91350799.filter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 向玩家发送选择提示：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只满足rmfilter的怪兽作为本效果的对象。
	local g=Duel.SelectTarget(tp,c91350799.rmfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：预计将选中的1只墓地对象卡除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,tp,LOCATION_GRAVE)
	-- 设置操作信息：预计从自己卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理spop：若墓地对象卡仍关联效果且将其以效果表侧除外成功，则检查空位并从卡组选1只符合条件的「魔偶甜点」怪兽特殊召唤。
function c91350799.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的第一个对象卡tc。
	local tc=Duel.GetFirstTarget()
	-- 【真实缺陷/YGO402】检查tc仍关联本效果并执行Duel.Remove以效果表侧除外。静态分析警告属实：e2:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了CATEGORY_REMOVE，虽然sptg已登记了CATEGORY_REMOVE的SetOperationInfo，但SetCategory缺失会影响依赖e2:IsHasCategory(CATEGORY_REMOVE)的判定。应修正为e2:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON)。
	if tc and tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 then
		-- 若除外完成后自己怪兽区没有可用空位，则直接结束处理。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 向玩家发送选择提示：“请选择要特殊召唤的卡”。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己卡组中选择1只满足filter的「魔偶甜点」怪兽。
		local g=Duel.SelectMatchingCard(tp,c91350799.filter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
