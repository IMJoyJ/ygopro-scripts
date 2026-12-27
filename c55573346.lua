--誤爆
-- 效果：
-- ①：以自己场上1张卡为对象才能发动。那张卡破坏。
function c55573346.initial_effect(c)
	-- ①：以自己场上1张卡为对象才能发动。那张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c55573346.target)
	e1:SetOperation(c55573346.activate)
	c:RegisterEffect(e1)
end
-- 卡片发动及取对象函数：校验或选择自己场上除本卡自身外的1张卡作为破坏对象，并登记破坏操作信息。
function c55573346.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 YGO304】对象转移校验缺少自身排除条件（chkc~=e:GetHandler()），与同函数Duel.IsExistingTarget/Duel.SelectTarget排除e:GetHandler()不一致；在适用「暗迁士」等转移对象效果时，可能错误地将对象转移到正在发动的「误爆」自身。正确写法应为：return chkc:IsControler(tp) and chkc:IsOnField() and chkc~=e:GetHandler() end。
	if chkc then return chkc:IsControler(tp) and chkc:IsOnField() end
	-- 发动时检查自己场上除本卡自身外是否存在至少1张可成为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,0,1,e:GetHandler()) end
	-- 提示自己玩家选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从自己场上除本卡自身外选择1张卡作为效果对象。
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,0,1,1,e:GetHandler())
	-- 设置当前连锁的破坏操作信息，目标为选中的那1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果处理函数：获取目标卡片，若其仍与效果保持联系则将其破坏。
function c55573346.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡片。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将仍在场且与本效果有联系的对象卡以效果原因破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
