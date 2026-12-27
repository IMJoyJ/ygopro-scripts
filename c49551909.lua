--ヒロイック・リベンジ・ソード
-- 效果：
-- 发动后这张卡变成装备卡，给自己场上1只名字带有「英豪」的怪兽装备。装备怪兽的战斗发生的对自己的战斗伤害让对方也承受。此外，和装备怪兽进行战斗的对方怪兽在伤害计算后破坏。
function c49551909.initial_effect(c)
	-- 发动后这张卡变成装备卡，给自己场上1只名字带有「英豪」的怪兽装备。装备怪兽的战斗发生的对自己的战斗伤害让对方也承受。此外，和装备怪兽进行战斗的对方怪兽在伤害计算后破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_BATTLE_PHASE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCost(c49551909.cost)
	e1:SetTarget(c49551909.target)
	e1:SetOperation(c49551909.operation)
	c:RegisterEffect(e1)
end
-- 发动代价/状态处理函数：始终允许通过发动检查，在发动时为自身施加直到连锁结束留在场上的誓约效果，并注册监听当前连锁被无效时取消留场的连续效果
function c49551909.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 获取当前正在处理的连锁的唯一标识CHAININFO_CHAIN_ID
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	-- 发动后这张卡变成装备卡（在连锁期间临时为这张卡赋予EFFECT_REMAIN_FIELD，使其处理完前留在场上而不按普通陷阱送墓）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_REMAIN_FIELD)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetReset(RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 在连锁被无效时取消留场标记（监听EVENT_CHAIN_DISABLED并在连锁ID匹配且仍与该连锁关联时调用CancelToGrave(false)），同时衔接后续对象选择与装备处理
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_DISABLED)
	e2:SetOperation(c49551909.tgop)
	e2:SetLabel(cid)
	e2:SetReset(RESET_CHAIN)
	-- 将创建的全局连续效果e2注册给玩家tp（监听当前连锁是否被无效）
	Duel.RegisterEffect(e2,tp)
end
-- 连锁无效回调处理函数：若被无效的连锁ID与记录的Label匹配，且本卡仍与该连锁保持联系，则取消留场标记（CancelToGrave(false)）
function c49551909.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取被无效的连锁（ev）的唯一标识CHAININFO_CHAIN_ID
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid~=e:GetLabel() then return end
	if e:GetOwner():IsRelateToChain(ev) then
		e:GetOwner():CancelToGrave(false)
	end
end
-- 装备对象筛选函数：筛选表侧表示且卡名带有「英豪」（0x6f）的怪兽
function c49551909.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x6f)
end
-- 发动时的对象检查：确认由代价检查路径触发（e:IsCostChecked()），且自己场上怪兽区存在至少1只符合条件的「英豪」怪兽
function c49551909.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c49551909.filter(chkc) end
	if chk==0 then return e:IsCostChecked()
		-- 检查自己怪兽区是否存在至少1只满足filter且可成为效果对象的「英豪」怪兽
		and Duel.IsExistingTarget(c49551909.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送提示消息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只满足filter的「英豪」怪兽作为连锁对象
	Duel.SelectTarget(tp,c49551909.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置当前连锁的CATEGORY_EQUIP操作信息，目标为这张卡本身（数量1）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 效果处理函数：确认本卡仍在魔陷区、与效果保持联系且未被确认送墓后，将本卡装备给对象怪兽，并动态赋予伤害计算后破坏对方战斗怪兽、战斗伤害双方承受与装备对象限制三个效果；否则取消留场标记
function c49551909.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_SZONE) then return end
	if not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED) then return end
	-- 获取当前连锁指定的第一个对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为自己的装备卡装备给对象怪兽tc
		Duel.Equip(tp,c,tc)
		-- 此外，和装备怪兽进行战斗的对方怪兽在伤害计算后破坏。（动态注册监听EVENT_BATTLED的必发诱发效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
		e1:SetCategory(CATEGORY_DESTROY)
		e1:SetDescription(aux.Stringid(49551909,0))
		e1:SetCode(EVENT_BATTLED)
		e1:SetRange(LOCATION_SZONE)
		e1:SetCondition(c49551909.descon)
		e1:SetTarget(c49551909.destg)
		e1:SetOperation(c49551909.desop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- 装备怪兽的战斗发生的对自己的战斗伤害让对方也承受。（动态注册EFFECT_TYPE_EQUIP类型的EFFECT_ALSO_BATTLE_DAMAGE）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_ALSO_BATTLE_DAMAGE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e2)
		-- 限定装备对象（动态注册不可无效的EFFECT_EQUIP_LIMIT，允许继续装备当前对象或自己场上「英豪」怪兽）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_EQUIP_LIMIT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetValue(c49551909.eqlimit)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e3)
	else
		c:CancelToGrave(false)
	end
end
-- 装备限制判定函数：目标怪兽c必须是当前装备对象，或是由本卡控制者控制的「英豪」（0x6f）怪兽
function c49551909.eqlimit(e,c)
	return e:GetHandler():GetEquipTarget()==c
		or c:IsControler(e:GetHandlerPlayer()) and c:IsSetCard(0x6f)
end
-- 破坏效果发动条件函数：获取装备怪兽ec，当ec作为攻击对象或ec攻击且存在攻击对象（非直接攻击）时触发
function c49551909.descon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 判断被攻击怪兽或攻击怪兽（非直接攻击）是否为装备怪兽ec；【YGO330提示】ec来自GetEquipTarget()且未判空，直接攻击且无装备对象时两侧均为nil会导致nil==nil恒为true，虽因该效果仅在Duel.Equip成功后动态注册而在OCG正常场景下无触发机会，但建议防御性改为ec and (Duel.GetAttackTarget()==ec or (Duel.GetAttacker()==ec and Duel.GetAttackTarget()))
	return Duel.GetAttackTarget()==ec or (Duel.GetAttacker()==ec and Duel.GetAttackTarget())
end
-- 破坏效果对象/信息设置函数：必发效果直接返回true，并登记CATEGORY_DESTROY操作信息为装备怪兽的战斗对象
function c49551909.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的CATEGORY_DESTROY操作信息，目标为装备怪兽的战斗对象（数量1）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler():GetEquipTarget():GetBattleTarget(),1,0,0)
end
-- 破坏效果处理函数：获取装备怪兽的战斗对象bc，若其仍与战斗保持联系则以效果破坏
function c49551909.desop(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetHandler():GetEquipTarget():GetBattleTarget()
	if bc:IsRelateToBattle() then
		-- 以REASON_EFFECT将战斗对象怪兽bc破坏
		Duel.Destroy(bc,REASON_EFFECT)
	end
end
