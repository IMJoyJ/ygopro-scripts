--サイバー・レイダー
-- 效果：
-- 这张卡召唤·反转召唤·特殊召唤时，从下列效果中选择1项发动：
-- ●选择场上1张装备在怪兽身上的装备卡并将其破坏。
-- ●选择场上1张装备在怪兽身上的装备卡并将其装备在这张卡身上。
function c39978267.initial_effect(c)
	-- 对应卡片效果原文：这张卡召唤·反转召唤·特殊召唤时，从下列效果中选择1项发动。注册召唤成功时的必发诱发取对象效果e1（可在伤害步骤发动），并克隆给特殊召唤与反转召唤成功时。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(39978267,0))  --"选择效果发动"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c39978267.target)
	e1:SetOperation(c39978267.operation)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 定义破坏分支的过滤函数：筛选当前装备在怪兽身上的装备卡（GetEquipTarget有返回值）。
function c39978267.desfilter(c)
	return c:GetEquipTarget()
end
-- 定义抢夺装备分支的过滤函数：筛选当前装备在怪兽身上，且可以合法装备给目标怪兽ec（CheckEquipTarget）的装备卡。
function c39978267.eqfilter(c,ec)
	return c:GetEquipTarget() and c:CheckEquipTarget(ec)
end
-- 处理对象转移时的目标合法性校验（chkc）：根据发动时记录在Label中的分支编号，分别按破坏分支或装备分支验证转移后的卡是否仍在魔陷区且满足对应滤器。
function c39978267.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		if e:GetLabel()==1 then return chkc:IsLocation(LOCATION_SZONE) and c39978267.desfilter(chkc)
		else return chkc:IsLocation(LOCATION_SZONE) and c39978267.eqfilter(chkc,e:GetHandler()) end
	end
	if chk==0 then return true end
	local sel=0
	-- 检查场上是否存在可破坏的装备卡，若存在则将sel标记位加1。【缺陷/YGO304】本效果带EFFECT_FLAG_CARD_TARGET且下方调用Duel.SelectTarget，但此处使用了Duel.IsExistingMatchingCard，未校验IsCanBeEffectTarget；若场上装备卡均不能成为效果对象，仍会误判该分支可选，导致后续SelectTarget选不到合法对象。应改用Duel.IsExistingTarget。
	if Duel.IsExistingMatchingCard(c39978267.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil) then sel=sel+1 end
	-- 检查场上是否存在可装备给本卡的装备卡，若存在则将sel标记位加2。【缺陷/YGO304】本效果带EFFECT_FLAG_CARD_TARGET且下方调用Duel.SelectTarget，但此处使用了Duel.IsExistingMatchingCard，未校验IsCanBeEffectTarget；若满足条件的装备卡均具有取对象抗性，仍会误判该分支可选，导致后续SelectTarget选不到合法对象。应改用Duel.IsExistingTarget。
	if Duel.IsExistingMatchingCard(c39978267.eqfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil,e:GetHandler()) then sel=sel+2 end
	if sel==3 then
		-- 向己方玩家发送提示信息，准备选择要发动的效果分支。
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(39978267,0))  --"选择效果发动"
		-- 当两个分支都满足条件（sel==3）时，让己方玩家在「破坏装备卡」与「将装备卡装备在这张卡身上」之间选择1项，并将返回值+1记为sel（1或2）。
		sel=Duel.SelectOption(tp,aux.Stringid(39978267,1),aux.Stringid(39978267,2))+1  --"装备卡破坏/装备卡装备在这张卡身上"
	end
	e:SetLabel(sel)
	if sel==1 then
		e:SetCategory(CATEGORY_DESTROY)
		-- 向己方玩家发送提示信息「请选择要破坏的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 从双方魔陷区选择1张满足desfilter条件的装备卡作为破坏效果的对象。
		local g=Duel.SelectTarget(tp,c39978267.desfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil)
		-- 登记本次破坏效果的操作信息：预计破坏所选对象g共1张。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	elseif sel==2 then
		e:SetCategory(0)
		-- 向己方玩家发送提示信息「请选择要装备的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从双方魔陷区选择1张满足eqfilter条件的装备卡作为转移装备的对象。
		local g=Duel.SelectTarget(tp,c39978267.eqfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,nil,e:GetHandler())
	end
end
-- 效果处理函数：根据Label记录的分支编号sel执行对应处理——sel为0则空发结束；sel为1则破坏对象装备卡；否则在对象仍与效果有联系时将其装备给本卡。
function c39978267.operation(e,tp,eg,ep,ev,re,r,rp)
	local sel=e:GetLabel()
	if sel==0 then return end
	-- 获取发动时指定的第1个效果对象tc。
	local tc=Duel.GetFirstTarget()
	if sel==1 then
		if tc and tc:IsRelateToEffect(e) then
			-- 在破坏分支中，以效果为原因将对象装备卡tc破坏。
			Duel.Destroy(tc,REASON_EFFECT)
		end
	else
		local c=e:GetHandler()
		if tc and tc:IsRelateToEffect(e) then
			-- 在装备分支中，将对象装备卡tc作为己方的装备卡装备给本卡c。
			Duel.Equip(tp,tc,c)
		end
	end
end
