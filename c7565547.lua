--力の集約
-- 效果：
-- 选择场上表侧表示存在的1只怪兽发动。场上存在的全部装备卡给选择的怪兽装备。对象不正确的装备卡破坏。
function c7565547.initial_effect(c)
	-- 选择场上表侧表示存在的1只怪兽发动。场上存在的全部装备卡给选择的怪兽装备。对象不正确的装备卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c7565547.target)
	e1:SetOperation(c7565547.operation)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示且类型为装备卡的卡片。
function c7565547.eqfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EQUIP)
end
-- 发动时点与对象检测函数：检查已选对象是否为场上表侧表示怪兽，以及发动条件是否满足。
function c7565547.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查双方怪兽区是否存在至少1只可成为对象的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 并检查双方魔法与陷阱区域是否存在至少1张表侧表示的装备卡。
		and Duel.IsExistingMatchingCard(c7565547.eqfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil) end
	-- 提示发动玩家选择要装备的目标怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从双方怪兽区选择1只表侧表示怪兽作为本效果的取对象目标。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 效果结算函数：获取目标怪兽与全场全部表侧表示装备卡，逐一尝试转移装备给目标怪兽，无法装备的加入待破坏组并破坏；【脚本缺陷/YGO376】循环内 Duel.Equip 第5参数 is_step 误传为 false，导致 EquipComplete() 无待完成装备组而失效。
function c7565547.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果发动时选取的1只表侧表示怪兽对象。
	local tc=Duel.GetFirstTarget()
	local dg=Group.CreateGroup()
	-- 获取双方魔法与陷阱区域中全部表侧表示的装备卡。
	local g=Duel.GetMatchingGroup(c7565547.eqfilter,tp,LOCATION_SZONE,LOCATION_SZONE,nil)
	local ec=g:GetFirst()
	while ec do
		if tc:IsFaceup() and tc:IsRelateToEffect(e) and ec:CheckEquipTarget(tc) then
			-- 将当前装备卡保持原表示形式装备给目标怪兽；【脚本缺陷/YGO376】第5参数 is_step 传了 false（应为 true），导致装备立即单独完成而未入队等待循环外的 Duel.EquipComplete() 统一结算。
			Duel.Equip(tp,ec,tc,false,false)
		else
			dg:AddCard(ec)
		end
		ec=g:GetNext()
	end
	-- 【真实脚本缺陷/YGO376】调用了 Duel.EquipComplete() 试图统一完成批量装备并触发时点，但本函数第30行的 Duel.Equip 第5参数 is_step 传了 false（未入队装备组），因此此调用实际无效且破坏了批量同步装备的预期时点；应将第30行改为 Duel.Equip(tp,ec,tc,false,true)。
	Duel.EquipComplete()
	-- 将因目标离场/里侧表示或装备对象不合法而无法装备的装备卡以效果原因破坏。
	Duel.Destroy(dg,REASON_EFFECT)
end
