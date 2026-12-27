--銀河眼の光波竜
-- 效果：
-- 8星怪兽×2
-- ①：1回合1次，把这张卡1个超量素材取除，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的控制权直到结束阶段得到。这个效果得到控制权的怪兽的效果无效化，攻击力变成3000，卡名当作「银河眼光波龙」使用。这个效果的发动后，直到回合结束时这张卡以外的自己怪兽不能直接攻击。
function c18963306.initial_effect(c)
	-- 8星怪兽×2（定义超量召唤手续：使用2只8星怪兽进行叠放召唤）。
	aux.AddXyzProcedure(c,nil,8,2)
	c:EnableReviveLimit()
	-- ①：1回合1次，把这张卡1个超量素材取除，以对方场上1只表侧表示怪兽为对象才能发动。那只怪兽的控制权直到结束阶段得到。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL)
	e1:SetDescription(aux.Stringid(18963306,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c18963306.cost)
	e1:SetTarget(c18963306.target)
	e1:SetOperation(c18963306.operation)
	c:RegisterEffect(e1)
end
-- 发动代价函数：检查并从这张卡取除1个超量素材。
function c18963306.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义筛选函数：要求怪兽为表侧表示且控制权可以改变。
function c18963306.filter(c)
	return c:IsFaceup() and c:IsControlerCanBeChanged()
end
-- 发动时目标处理函数：校验对方场上是否存在符合条件的可选对象，选择1只并设置控制权转移操作信息。
function c18963306.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c18963306.filter(chkc) end
	-- 检查对方主要怪兽区是否存在至少1只符合条件的表侧表示可取对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(c18963306.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向控制者发送选择提示：请选择要改变控制权的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让控制者选择对方主要怪兽区1只符合条件的怪兽作为对象。
	local g=Duel.SelectTarget(tp,c18963306.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：改变对象组g中1只怪兽的控制权。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
end
-- 效果处理函数：先施加本回合这张卡以外的自己怪兽不能直接攻击的限制，再对对象怪兽施加无效效果、攻击力变3000、卡名变更为银河眼光波龙的效果并直到结束阶段得到控制权。
function c18963306.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个效果的发动后，直到回合结束时这张卡以外的自己怪兽不能直接攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c18963306.atktg)
	e1:SetLabel(e:GetHandler():GetFieldID())
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将不能直接攻击的全局场效果注册给控制者tp，持续到回合结束。
	Duel.RegisterEffect(e1,tp)
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) and tc:IsControlerCanBeChanged() then
		if tc:IsFaceup() then
			-- 使与对象怪兽相关的连锁效果无效化，变里侧时重置。
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- 这个效果得到控制权的怪兽的效果无效化。（施加 EFFECT_DISABLE，持续至结束阶段或离场/变里侧）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
			-- 这个效果得到控制权的怪兽的效果无效化。（真实缺陷 YGO307：施加 EFFECT_DISABLE_EFFECT 时漏设 SetValue(RESET_TURN_SET)）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			-- 设置单卡效果为 EFFECT_DISABLE_EFFECT。（真实缺陷 YGO307：缺少 e3:SetValue(RESET_TURN_SET)；经查 ocgcore processor.cpp 中派生的 EFFECT_DISABLE_CHAIN 其 reset_flag 直接使用 RESET_EVENT | deffect->get_value()，漏设会导致怪兽变为里侧表示时无法正确重置已建立联系的连锁无效状态，应与第47行保持一致补写 SetValue(RESET_TURN_SET)）
			e3:SetCode(EFFECT_DISABLE_EFFECT)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
			-- 攻击力变成3000。（施加 EFFECT_SET_ATTACK_FINAL，持续至结束阶段或离场/变里侧）
			local e4=Effect.CreateEffect(c)
			e4:SetType(EFFECT_TYPE_SINGLE)
			e4:SetCode(EFFECT_SET_ATTACK_FINAL)
			e4:SetValue(3000)
			e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e4)
			-- 卡名当作「银河眼光波龙」使用。（施加 EFFECT_CHANGE_CODE，持续至结束阶段或离场/变里侧）
			local e5=Effect.CreateEffect(c)
			e5:SetType(EFFECT_TYPE_SINGLE)
			e5:SetCode(EFFECT_CHANGE_CODE)
			e5:SetValue(18963306)
			e5:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e5)
		end
		-- 让控制者tp直到结束阶段得到对象怪兽tc的控制权。
		Duel.GetControl(tc,tp,PHASE_END,1)
	end
end
-- 定义不能直接攻击效果的筛选函数：通过 FieldID 排除发动此效果的银河眼光波龙自身。
function c18963306.atktg(e,c)
	return e:GetLabel()~=c:GetFieldID()
end
