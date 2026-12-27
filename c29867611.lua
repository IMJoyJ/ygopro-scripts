--A・∀・MM
-- 效果：
-- ①：以1只自己场上的「惊乐」怪兽或者对方场上的表侧表示怪兽为对象才能把这张卡发动。这张卡当作装备卡使用给那只怪兽装备。
-- ②：装备怪兽的控制者对应的以下效果适用。
-- ●自己：装备怪兽的攻击力上升500。装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡送去墓地。
-- ●对方：装备怪兽的攻击力下降给怪兽装备的自己的「游乐设施」陷阱卡数量×500。
function c29867611.initial_effect(c)
	-- ①：以1只自己场上的「惊乐」怪兽或者对方场上的表侧表示怪兽为对象才能把这张卡发动。这张卡当作装备卡使用给那只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	-- 限制本卡只能在不处于伤害计算及之后的时机发动（伤害步骤的伤害计算前可发动）。
	e1:SetCondition(aux.dscon)
	e1:SetCost(c29867611.cost)
	e1:SetTarget(c29867611.target)
	e1:SetOperation(c29867611.operation)
	c:RegisterEffect(e1)
	-- ②：装备怪兽的控制者对应的以下效果适用。●自己：装备怪兽的攻击力上升500。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(500)
	e2:SetCondition(c29867611.con)
	c:RegisterEffect(e2)
	-- ●自己：装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	-- [确认冗余无效代码 / YGO332] e3 为 EFFECT_TYPE_EQUIP 装备效果，据 ocgcore effect.cpp:79-96，引擎对装备效果的可用性检查永不调用 in_range(handler)，因此 SetRange(LOCATION_SZONE) 属于无效冗余调用（不影响实战功能，删去即可）。
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c29867611.desrepcon)
	e3:SetTarget(c29867611.desreptg)
	e3:SetOperation(c29867611.desrepop)
	c:RegisterEffect(e3)
	-- ●对方：装备怪兽的攻击力下降给怪兽装备的自己的「游乐设施」陷阱卡数量×500。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_ATTACK)
	e4:SetValue(c29867611.atkval)
	e4:SetCondition(c29867611.atkcon)
	c:RegisterEffect(e4)
end
-- 定义陷阱发动时的留场代价处理：赋予自身本次连锁内留在场上的效果，并注册发动被无效时取消留场的监听效果。
function c29867611.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 获取当前连锁的唯一标识CHAININFO_CHAIN_ID。
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	-- 在当前连锁期间赋予这张卡留在场上的临时效果（使陷阱卡在装备处理前不送去墓地）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_REMAIN_FIELD)
	e1:SetProperty(EFFECT_FLAG_OATH+EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 在当前连锁期间注册监听效果：若本连锁被无效则取消这张卡的留场状态。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_DISABLED)
	e2:SetOperation(c29867611.tgop)
	e2:SetLabel(cid)
	e2:SetReset(RESET_CHAIN)
	-- 向全局注册监听连锁无效的持续效果e2。
	Duel.RegisterEffect(e2,tp)
end
-- 定义连锁无效的回调操作：若被无效的正是本卡的连锁且仍与连锁关联，则取消留场标记。
function c29867611.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取被无效连锁ev的唯一标识CHAININFO_CHAIN_ID。
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid~=e:GetLabel() then return end
	if e:GetOwner():IsRelateToChain(ev) then
		e:GetOwner():CancelToGrave(false)
	end
end
-- 定义取对象筛选函数：筛选场上表侧表示的「惊乐」怪兽或对方控制的表侧表示怪兽。
function c29867611.filter(c,tp)
	return c:IsFaceup() and (c:IsSetCard(0x15b) or c:IsControler(1-tp))
end
-- 定义发动目标函数：检查是否已执行留场cost并存在合法装备对象。
function c29867611.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c29867611.filter(chkc,tp) end
	if chk==0 then return e:IsCostChecked()
		-- 检查双方怪兽区是否存在至少1只满足filter条件的表侧表示怪兽可作为对象。
		and Duel.IsExistingTarget(c29867611.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
	-- 向发动方提示“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动方从双方怪兽区选择1只满足filter条件的怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c29867611.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
	-- 设置装备（CATEGORY_EQUIP）的操作信息，对象为这张卡自身1张。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 定义效果处理函数：对象与自身均有效时将这张卡作为装备卡装备给对象并施加装备对象限制；否则取消留场。
function c29867611.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的装备目标怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		if c:IsRelateToEffect(e) and not c:IsStatus(STATUS_LEAVE_CONFIRMED) then
			-- 将这张卡作为发动方的装备卡装备给目标怪兽tc。
			Duel.Equip(tp,c,tc)
			-- 注册装备对象限制效果（EFFECT_EQUIP_LIMIT）：限定这张卡可装备于当前装备对象、自己「惊乐」怪兽或对方怪兽。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c29867611.eqlimit)
			c:RegisterEffect(e1)
		end
	elseif c:IsRelateToEffect(e) and not c:IsStatus(STATUS_LEAVE_CONFIRMED) then
		c:CancelToGrave(false)
	end
end
-- 定义装备对象限制函数：仅允许装备于当前装备怪兽、自己场上的「惊乐」怪兽或对方场上的怪兽。
function c29867611.eqlimit(e,c)
	return e:GetHandler():GetEquipTarget()==c
		or c:IsControler(e:GetHandlerPlayer()) and c:IsSetCard(0x15b)
		or c:IsControler(1-e:GetHandlerPlayer())
end
-- 定义②效果（●自己：攻击力上升500）的适用条件：装备怪兽的控制者为这张卡的控制者自己。
function c29867611.con(e)
	return e:GetHandler():GetEquipTarget():IsControler(e:GetHandlerPlayer())
end
-- 定义代替破坏效果的适用条件：装备怪兽存在且其控制者为自己。
function c29867611.desrepcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:IsControler(tp)
end
-- 定义代替破坏效果的目标判定：确认装备怪兽正因战斗或效果被破坏（非代破）且这张卡自身尚未确认破坏或被战破。
function c29867611.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if chk==0 then return ec and ec:IsReason(REASON_BATTLE+REASON_EFFECT) and not ec:IsReason(REASON_REPLACE)
		and not c:IsStatus(STATUS_DESTROY_CONFIRMED+STATUS_BATTLE_DESTROYED) end
	-- 询问玩家是否使用这张卡的效果代替装备怪兽的破坏。
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- 定义代替破坏的处理函数：将这张卡送去墓地作为破坏的代替。
function c29867611.desrepop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果·代破原因（REASON_EFFECT+REASON_REPLACE）将这张卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT+REASON_REPLACE)
end
-- 定义②效果（●对方：攻击力下降）的适用条件：装备怪兽的控制者为对方。
function c29867611.atkcon(e)
	return e:GetHandler():GetEquipTarget():IsControler(1-e:GetHandlerPlayer())
end
-- 定义计数过滤函数：筛选表侧表示且正在装备怪兽的「游乐设施」陷阱卡。
function c29867611.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x15c) and c:IsType(TYPE_TRAP) and c:GetEquipTarget()
end
-- 定义攻击力下降数值函数：返回自己魔陷区装备怪兽的「游乐设施」陷阱卡数量×(-500)。
function c29867611.atkval(e,c)
	-- 统计自己魔陷区满足atkfilter条件的「游乐设施」陷阱卡数量。
	local ct=Duel.GetMatchingGroupCount(c29867611.atkfilter,e:GetHandlerPlayer(),LOCATION_SZONE,0,nil)
	return ct*-500
end
