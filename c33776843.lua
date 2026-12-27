--CNo.15 ギミック・パペット－シリアルキラー
-- 效果：
-- 9星怪兽×3
-- ①：1回合1次，把这张卡1个超量素材取除，以对方场上1张卡为对象才能发动。那张卡破坏。这个效果把怪兽破坏的场合，再给与对方那只怪兽的原本攻击力数值的伤害。
function c33776843.initial_effect(c)
	-- 添加超量召唤手续：使用3只9星怪兽进行叠放召唤。
	aux.AddXyzProcedure(c,nil,9,3)
	c:EnableReviveLimit()
	-- ①：1回合1次，把这张卡1个超量素材取除，以对方场上1张卡为对象才能发动。那张卡破坏。这个效果把怪兽破坏的场合，再给与对方那只怪兽的原本攻击力数值的伤害。（【脚本缺陷/YGO402】e1的SetCategory仅设置了CATEGORY_DESTROY，未包含CATEGORY_DAMAGE。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33776843,0))  --"破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c33776843.cost)
	e1:SetTarget(c33776843.target)
	e1:SetOperation(c33776843.operation)
	c:RegisterEffect(e1)
end
-- 在全局aux.xyz_number表中登记此卡为No.15（供编号相关效果识别）。
aux.xyz_number[33776843]=15
-- e1的发动代价函数，检查此卡能否取除1个超量素材；支付代价时从自身取除1个超量素材。
function c33776843.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- e1的目标函数，验证并选取对方场上1张卡作为破坏对象，设置破坏操作信息，并在对象为原本攻击力大于0的怪兽时额外声明伤害操作信息。
function c33776843.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 发动前检查（chk==0）：确认对方场上至少存在1张可作为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向当前玩家发送选择提示，界面显示「请选择要破坏的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择对方场上1张卡作为本效果的取对象目标。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息，声明本效果将破坏刚才选中的1张目标卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	local tc=g:GetFirst()
	if tc:IsLocation(LOCATION_MZONE) and math.max(0,tc:GetTextAttack())>0 then
	-- 当目标卡位于怪兽区且其卡面原本攻击力大于0时，设置操作信息声明本效果将给予对方伤害（数值在结算时计算，此处暂填0）。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0) end
end
-- e1的效果处理函数，破坏目标卡后，若其原本位于怪兽区且原本攻击力大于0，则中断效果处理并给与对方该原本攻击力数值的伤害。
function c33776843.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选取的目标卡。
	local tc=Duel.GetFirstTarget()
	-- 判断目标卡是否仍与本效果有联系、是否成功将其以效果破坏，并且其被破坏前是否位于怪兽区。
	if tc:IsRelateToEffect(e) and Duel.Destroy(tc,REASON_EFFECT)~=0 and tc:IsPreviousLocation(LOCATION_MZONE) then
		local atk=math.max(0,tc:GetTextAttack())
		if atk>0 then
			-- 调用Duel.BreakEffect()，使破坏与之后的伤害视为不同时处理（符合卡文「再给与」的时序）。
			Duel.BreakEffect()
			-- 【真实脚本缺陷/YGO402】结算处调用了Duel.Damage且target在满足条件时也设置了CATEGORY_DAMAGE操作信息，但第10行e1:SetCategory(CATEGORY_DESTROY)漏掉了CATEGORY_DAMAGE。虽然依赖Duel.GetOperationInfo的效果在选取怪兽为对象时仍可识别伤害，但依赖效果SetCategory判定的交互（如IsHasCategory检查）可能无法将其识别为含伤害的效果；正确写法应将第10行改为e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)。
			Duel.Damage(1-tp,atk,REASON_EFFECT)
		end
	end
end
