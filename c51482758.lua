--罠はずし
-- 效果：
-- 破坏表侧表示的场上的存在的1张陷阱卡。
function c51482758.initial_effect(c)
	-- 破坏表侧表示的场上的存在的1张陷阱卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c51482758.target)
	e1:SetOperation(c51482758.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示且类型为陷阱卡(TYPE_TRAP)的卡。
function c51482758.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_TRAP)
end
-- 效果目标函数target：处理对象转移校验chkc、检查是否存在可作为对象的表侧表示陷阱卡、提示玩家选择1张作为对象并登记CATEGORY_DESTROY操作信息。
function c51482758.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验分支：检查转移来的目标chkc是否在场上且满足filter。【缺陷/YGO304】此处缺少自身排除条件（chkc~=e:GetHandler()），与同函数下方IsExistingTarget和SelectTarget排除e:GetHandler()的写法不一致；虽本卡通常为魔法卡不满足IsType(TYPE_TRAP)而风险较低，但若本卡因其他效果被当作陷阱卡，转对象效果（如暗迁士）可能将对象转移至本卡自身，建议补上and chkc~=e:GetHandler()。
	if chkc then return chkc:IsOnField() and c51482758.filter(chkc) end
	-- 发动可行性检查：判断双方场上是否存在除本卡自身外的表侧表示陷阱卡且可成为本效果对象。
	if chk==0 then return Duel.IsExistingTarget(c51482758.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向控制者发送选择提示信息「请选择要破坏的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上除本卡自身外选择1张表侧表示陷阱卡作为对象并记录到g。
	local g=Duel.SelectTarget(tp,c51482758.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 登记当前连锁的CATEGORY_DESTROY操作信息，目标为选中的陷阱卡g，数量1。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果处理函数activate：获取本次连锁的对象卡tc，若其仍与效果有联系则以效果原因破坏之。
function c51482758.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象卡tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因(REASON_EFFECT)破坏对象卡tc。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
