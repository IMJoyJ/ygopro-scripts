--グリーディー・ヴェノム・フュージョン・ドラゴン
-- 效果：
-- 「捕食植物」怪兽＋原本等级是8星以上的暗属性怪兽
-- 这张卡用融合召唤才能从额外卡组特殊召唤。
-- ①：1回合1次，以场上1只表侧表示怪兽为对象才能发动。直到回合结束时，那只怪兽的攻击力变成0，效果无效化。
-- ②：这张卡被破坏送去墓地的场合发动。场上的怪兽全部破坏。那之后，可以把自己墓地1只8星以上的暗属性怪兽除外把这张卡从墓地特殊召唤。
function c51570882.initial_effect(c)
	c:EnableReviveLimit()
	-- 「捕食植物」怪兽＋原本等级是8星以上的暗属性怪兽（为这张卡添加融合召唤手续）。
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x10f3),c51570882.ffilter2,true)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c51570882.splimit)
	c:RegisterEffect(e1)
	-- ①：1回合1次，以场上1只表侧表示怪兽为对象才能发动。直到回合结束时，那只怪兽的攻击力变成0，效果无效化。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(51570882,0))  --"效果无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c51570882.distg)
	e2:SetOperation(c51570882.disop)
	c:RegisterEffect(e2)
	-- ②：这张卡被破坏送去墓地的场合发动。场上的怪兽全部破坏。那之后，可以把自己墓地1只8星以上的暗属性怪兽除外把这张卡从墓地特殊召唤。【缺陷/YGO402】效果e3的SetCategory仅写了CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_REMOVE，导致依赖分类判定的效果/AI无法识别本效果包含除外操作。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(51570882,1))  --"全部破坏"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(c51570882.spcon)
	e3:SetTarget(c51570882.sptg)
	e3:SetOperation(c51570882.spop)
	c:RegisterEffect(e3)
end
-- 融合素材过滤函数ffilter2：筛选原本等级8星以上且融合属性为暗属性(ATTRIBUTE_DARK)的怪兽。
function c51570882.ffilter2(c)
	return c:GetOriginalLevel()>=8 and c:IsFusionAttribute(ATTRIBUTE_DARK)
end
-- 特殊召唤限制函数splimit：若这张卡位于额外卡组，则只能通过融合召唤方式特殊召唤（在其他位置如墓地可通过自身效果苏生）。
function c51570882.splimit(e,se,sp,st)
	-- 判断这张卡是否不在额外卡组，或者本次召唤方式为融合召唤(aux.fuslimit)。
	return not e:GetHandler():IsLocation(LOCATION_EXTRA) or aux.fuslimit(e,se,sp,st)
end
-- 过滤函数disfilter：筛选表侧表示且满足攻击力大于0或尚未被无效(aux.NegateMonsterFilter)的怪兽。
function c51570882.disfilter(c)
	-- 要求怪兽为表侧表示，并且当前攻击力大于0或者效果可被无效。
	return c:IsFaceup() and (c:GetAttack()>0 or aux.NegateMonsterFilter(c))
end
-- ①效果目标函数distg：校验对象转移chkc，检查双方怪兽区是否存在符合条件的表侧表示怪兽，选择1只为对象并登记CATEGORY_DISABLE操作信息。
function c51570882.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c51570882.disfilter(chkc) end
	-- 发动可行性检查：判断双方场上是否存在至少1只符合disfilter条件且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c51570882.disfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向控制者发送选择提示信息「请选择要无效的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家从双方怪兽区选择1只符合条件的怪兽作为对象并记录到g。
	local g=Duel.SelectTarget(tp,c51570882.disfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的CATEGORY_DISABLE操作信息，目标为选中的怪兽g，数量1。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ①效果处理函数disop：若对象怪兽仍表侧表示且与效果有联系，则赋予其直到回合结束时攻击力变为0、效果无效化且发动的效果无效化三个临时效果（均带EFFECT_FLAG_CANNOT_DISABLE）。
function c51570882.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 直到回合结束时，那只怪兽的攻击力变成0。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 直到回合结束时，那只怪兽的效果无效化（常驻/永续效果）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 直到回合结束时，那只怪兽的发动效果无效化（并在盖放时重置）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetValue(RESET_TURN_SET)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
	end
end
-- ②效果发动条件函数spcon：检查这张卡送去墓地的原因是否包含被破坏(REASON_DESTROY)。
function c51570882.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_DESTROY)
end
-- ②效果目标函数sptg：必发诱发效果发动检查返回true，获取双方场上所有怪兽并登记CATEGORY_DESTROY操作信息（未登记后续选发的CATEGORY_SPECIAL_SUMMON/CATEGORY_REMOVE）。
function c51570882.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方怪兽区的所有怪兽作为待破坏怪兽组dg。
	local dg=Duel.GetFieldGroup(tp,LOCATION_MZONE,LOCATION_MZONE)
	-- 登记当前连锁的CATEGORY_DESTROY操作信息，目标为dg，数量为dg中的怪兽数。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,dg:GetCount(),0,0)
end
-- 过滤函数rmfilter：筛选暗属性、等级8星以上且可以被除外的怪兽。
function c51570882.rmfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsLevelAbove(8) and c:IsAbleToRemove()
end
-- ②效果处理函数spop：先破坏双方场上所有怪兽；若实际破坏数量大于0，再检查自己墓地（排除自身）是否存在符合条件的8星以上暗属性怪兽、自己怪兽区是否有空格且自身仍在墓地可特召，询问玩家是否除外1只并特殊召唤自身。【缺陷/YGO402】此处调用了Duel.Remove但e3的SetCategory缺少CATEGORY_REMOVE。
function c51570882.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区的所有怪兽dg。
	local dg=Duel.GetFieldGroup(tp,LOCATION_MZONE,LOCATION_MZONE)
	-- 以效果原因破坏场上所有怪兽dg，若实际破坏数量为0则直接结束不执行后续特召处理。
	if Duel.Destroy(dg,REASON_EFFECT)==0 then return end
	local c=e:GetHandler()
	-- 从自己墓地获取除自身外符合rmfilter条件的暗属性8星以上怪兽组g。
	local g=Duel.GetMatchingGroup(c51570882.rmfilter,tp,LOCATION_GRAVE,0,c)
	-- 检查待除外怪兽组g不为空且自己怪兽区仍有至少1个可用空格。
	if g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsLocation(LOCATION_GRAVE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 询问玩家是否发动后续处理「是否把『强欲毒融合龙』特殊召唤？」。
		and Duel.SelectYesNo(tp,aux.Stringid(51570882,2)) then  --"是否把「强欲毒融合龙」特殊召唤？"
		-- 中断效果处理(Duel.BreakEffect)，使破坏怪兽与后续除外·特殊召唤视为不同时处理。
		Duel.BreakEffect()
		-- 向控制者发送选择提示信息「请选择要除外的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local rg=g:Select(tp,1,1,nil)
		-- 以效果原因(REASON_EFFECT)将选中的1只墓地暗属性8星以上怪兽表侧表示除外。【缺陷/YGO402】发动型效果e3的Operation调用了Duel.Remove，但e3:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)漏写了CATEGORY_REMOVE，应补全为CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE。
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
		-- 以效果特殊召唤方式将这张卡从墓地以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
