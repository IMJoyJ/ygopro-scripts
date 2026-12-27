--No.106 巨岩掌ジャイアント・ハンド
-- 效果：
-- 4星怪兽×2
-- ①：对方场上的怪兽的效果发动时，把这张卡2个超量素材取除，以对方场上1只效果怪兽为对象才能发动。这只怪兽表侧表示存在期间，作为对象的效果怪兽的效果无效化，也不能作表示形式的变更。
function c63746411.initial_effect(c)
	-- 超量召唤素材要求：4星怪兽×2
	aux.AddXyzProcedure(c,nil,4,2)
	c:EnableReviveLimit()
	-- ①：对方场上的怪兽的效果发动时，把这张卡2个超量素材取除，以对方场上1只效果怪兽为对象才能发动。这只怪兽表侧表示存在期间，作为对象的效果怪兽的效果无效化，也不能作表示形式的变更。【真实脚本缺陷 YGO316】target 中无条件声明了 Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)，且本效果确实将对方怪兽效果无效化，但效果 e1 完全省略了 e1:SetCategory(CATEGORY_DISABLE)。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63746411,0))  --"效果无效化"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c63746411.condition)
	e1:SetCost(c63746411.cost)
	e1:SetTarget(c63746411.target)
	e1:SetOperation(c63746411.operation)
	c:RegisterEffect(e1)
end
-- 登记本卡的「No.」怪兽编号为106
aux.xyz_number[63746411]=106
-- ①效果的发动条件：对方在怪兽区域发动怪兽效果时
function c63746411.condition(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:IsActiveType(TYPE_MONSTER)
		-- 检查触发连锁的效果是否从怪兽区域发动
		and Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)==LOCATION_MZONE
end
-- ①效果的发动代价：确认并取除这张卡的2个超量素材
function c63746411.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,2,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,2,2,REASON_COST)
end
-- 对象过滤函数：表侧表示的效果怪兽
function c63746411.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- ①效果的目标处理：选择对方场上1只表侧表示的效果怪兽作为对象并声明效果无效化操作信息
function c63746411.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c63746411.filter(chkc) end
	-- 发动检查时确认对方怪兽区域存在至少1只可成为对象的表侧表示效果怪兽
	if chk==0 then return Duel.IsExistingTarget(c63746411.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家自己选择表侧表示的效果怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家自己从对方怪兽区域选择1只表侧表示的效果怪兽作为对象
	local g=Duel.SelectTarget(tp,c63746411.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：使选中的1只怪兽效果无效化。【真实脚本缺陷 YGO316】此处顶层无条件声明了 CATEGORY_DISABLE，但效果 e1 完全省略了 e1:SetCategory(CATEGORY_DISABLE)，会导致依赖 e:IsHasCategory(CATEGORY_DISABLE) / e:GetCategory() 的检测失效，应在 initial_effect 中为 e1 补上 e1:SetCategory(CATEGORY_DISABLE)。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ①效果的处理函数：若本卡与对象仍表侧表示且有效、对象为效果怪兽且不受免疫影响，则建立永续对象并附加效果无效化与不能改变表示形式效果
function c63746411.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsFaceup() and c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e)
		and tc:IsType(TYPE_EFFECT) and not tc:IsImmuneToEffect(e) then
		c:SetCardTarget(tc)
		-- 这只怪兽表侧表示存在期间，作为对象的效果怪兽的效果无效化（通过 SetCardTarget 与 rcon 条件维持）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCondition(c63746411.rcon)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
		tc:RegisterEffect(e2)
	end
end
-- 永续效果维持条件：效果所有者（本卡）仍将当前卡（对象怪兽）设为永续对象
function c63746411.rcon(e)
	return e:GetOwner():IsHasCardTarget(e:GetHandler())
end
