--闇よりの罠
-- 效果：
-- ①：自己基本分是3000以下时，支付1000基本分，以「黑暗中的陷阱」以外的自己墓地1张通常陷阱卡为对象才能发动。这张卡的效果变成和那张墓地的通常陷阱卡发动时的效果相同。那之后，那张墓地的通常陷阱卡除外。
function c79766336.initial_effect(c)
	-- ①：自己基本分是3000以下时，支付1000基本分，以「黑暗中的陷阱」以外的自己墓地1张通常陷阱卡为对象才能发动。这张卡的效果变成和那张墓地的通常陷阱卡发动时的效果相同。那之后，那张墓地的通常陷阱卡除外。【脚本缺陷】e1 未调用 SetCategory(CATEGORY_REMOVE)，遗漏了自身除外效果的分类声明。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0x1e1,0x1e1)
	e1:SetCondition(c79766336.condition)
	e1:SetCost(c79766336.cost)
	e1:SetTarget(c79766336.target)
	e1:SetOperation(c79766336.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：检查自己当前基本分是否为3000以下。
function c79766336.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己当前基本分是否小于或等于3000。
	return Duel.GetLP(tp)<=3000
end
-- 发动代价：确认自己能支付1000基本分并在发动时支付。
function c79766336.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验自己当前是否能够支付1000点LP作为发动代价。
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让控制者支付1000点LP。
	Duel.PayLPCost(tp,1000)
end
-- 筛选函数：选出自己墓地中除「黑暗中的陷阱」「伪羽」「事务回滚」外的通常陷阱卡，且该卡可被除外并具有当前时机可发动的效果。
function c79766336.filter(c)
	return c:GetType()==0x4 and not c:IsCode(79766336,22628574,6351147) and c:IsAbleToRemove() and c:CheckActivateEffect(false,true,false)~=nil
end
-- 选择自己墓地1张符合条件的通常陷阱卡作为对象，复制其可发动效果的target处理并存入LabelObject，随后清除操作信息。
function c79766336.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		local te=e:GetLabelObject()
		local tg=te:GetTarget()
		return tg and tg(e,tp,eg,ep,ev,re,r,rp,0,chkc)
	end
	-- 校验自己墓地是否存在至少1张满足filter条件、可作为对象的通常陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(c79766336.filter,tp,LOCATION_GRAVE,0,1,nil) end
	e:SetProperty(EFFECT_FLAG_CARD_TARGET)
	-- 向控制者发送“请选择效果的对象”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让控制者从自己墓地选择1张满足filter条件的通常陷阱卡作为对象。
	local g=Duel.SelectTarget(tp,c79766336.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	local te,ceg,cep,cev,cre,cr,crp=g:GetFirst():CheckActivateEffect(false,true,true)
	-- 清除刚才选中的墓地陷阱卡对象记录，以便随后用 CreateEffectRelation 维持联系并让被复制的target函数正常重新选对象。
	Duel.ClearTargetCard()
	g:GetFirst():CreateEffectRelation(e)
	local tg=te:GetTarget()
	e:SetProperty(te:GetProperty())
	if tg then tg(e,tp,ceg,cep,cev,cre,cr,crp,1) end
	te:SetLabelObject(e:GetLabelObject())
	e:SetLabelObject(te)
	-- 清除被复制陷阱卡登记的操作信息，防止其效果类型被误作为「黑暗中的陷阱」自身发动时的响应依据。
	Duel.ClearOperationInfo(0)
end
-- 效果结算：确认对象卡仍与效果有联系且为通常陷阱后执行其复制效果的operation，那之后若仍与效果有联系且为通常陷阱则中断效果并将其除外。
function c79766336.operation(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	local tc=te:GetHandler()
	if not (tc:IsRelateToEffect(e) and tc:GetType()==TYPE_TRAP) then return end
	e:SetLabelObject(te:GetLabelObject())
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
	if tc:IsRelateToEffect(e) and tc:GetType()==TYPE_TRAP then
		-- 中断效果处理，使“复制的陷阱效果处理”与“将那张墓地的通常陷阱卡除外”视为不同时发生（对应“那之后”）。
		Duel.BreakEffect()
		-- 以效果原因将那张墓地的通常陷阱卡表侧除外。【脚本缺陷 YGO402】发动型效果 e1 未调用 SetCategory(CATEGORY_REMOVE)，缺少自身除外处理的分类声明，会导致依赖 CATEGORY_REMOVE 判定的效果漏判；应在 initial_effect 中补充 e1:SetCategory(CATEGORY_REMOVE)。
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end
