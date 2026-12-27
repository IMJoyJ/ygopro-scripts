--蝕みの鱗粉
-- 效果：
-- ①：以自己场上1只昆虫族怪兽为对象才能把这张卡发动。这张卡当作装备卡使用给那只怪兽装备。对方不能向那只自己的装备怪兽以外的昆虫族怪兽攻击。
-- ②：只要这张卡装备中，每次对方把怪兽召唤·特殊召唤或者每次对方把魔法·陷阱·怪兽的效果发动，给对方场上的表侧表示怪兽全部各放置1个鳞粉指示物。对方场上的怪兽的攻击力·守备力下降那怪兽的鳞粉指示物数量×100。
function c13235258.initial_effect(c)
	-- ①：以自己场上1只昆虫族怪兽为对象才能把这张卡发动。这张卡当作装备卡使用给那只怪兽装备。对方不能向那只自己的装备怪兽以外的昆虫族怪兽攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCost(c13235258.cost)
	e1:SetTarget(c13235258.target)
	e1:SetOperation(c13235258.activate)
	c:RegisterEffect(e1)
	-- ②：只要这张卡装备中，每次对方把怪兽召唤·特殊召唤
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetCondition(c13235258.ctcon1)
	e3:SetOperation(c13235258.ctop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	-- 或者每次对方把魔法·陷阱·怪兽的效果发动（通过e5记录连锁发生时本卡在场上存在）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetCode(EVENT_CHAINING)
	e5:SetRange(LOCATION_SZONE)
	-- 设置e5的操作函数为aux.chainreg，在对方发动效果时给本卡添加FLAG_ID_CHAINING标记，用于后续e6确认本卡在连锁发动时已在场上
	e5:SetOperation(aux.chainreg)
	c:RegisterEffect(e5)
	-- 给对方场上的表侧表示怪兽全部各放置1个鳞粉指示物。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e6:SetCode(EVENT_CHAIN_SOLVED)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCondition(c13235258.ctcon2)
	e6:SetOperation(c13235258.ctop)
	c:RegisterEffect(e6)
	-- 对方场上的怪兽的攻击力·守备力下降那怪兽的鳞粉指示物数量×100。
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_FIELD)
	e7:SetCode(EFFECT_UPDATE_ATTACK)
	e7:SetRange(LOCATION_SZONE)
	e7:SetTargetRange(0,LOCATION_MZONE)
	e7:SetCondition(c13235258.atkcon2)
	e7:SetValue(c13235258.atkval)
	c:RegisterEffect(e7)
	local e8=e7:Clone()
	e8:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e8)
end
c13235258.mentioned_counter={
	[0x1045]=true,
}
-- 定义发动代价函数cost：始终允许发动，并注册本连锁内让这张卡留在场上的临时效果，同时监听该连锁是否被无效
function c13235258.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 获取当前连锁的唯一标识cid
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	-- 这张卡当作装备卡使用给那只怪兽装备（在本连锁期间赋予这张卡留在场上的EFFECT_REMAIN_FIELD誓约效果，防止作为通常陷阱在发动处理后直接送墓）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_REMAIN_FIELD)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetReset(RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 若本次发动的连锁被无效，则通过e2触发tgop，取消这张卡留在场上的状态使其正常送去墓地；后续target与activate负责取对象并完成装备与攻击限制效果的赋予
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_DISABLED)
	e2:SetOperation(c13235258.tgop)
	e2:SetLabel(cid)
	e2:SetReset(RESET_CHAIN)
	-- 为玩家tp注册全局临时效果e2，监听本次连锁是否被无效（EVENT_CHAIN_DISABLED）
	Duel.RegisterEffect(e2,tp)
end
-- 定义tgop回调函数：当连锁被无效且为本卡记录的cid时，若本卡仍与该连锁相关联，则调用CancelToGrave(false)使本卡送去墓地
function c13235258.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取被无效连锁ev的唯一标识cid
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid~=e:GetLabel() then return end
	if e:GetOwner():IsRelateToChain(ev) then
		e:GetOwner():CancelToGrave(false)
	end
end
-- 定义过滤器函数filter：筛选表侧表示且种族为昆虫族的怪兽
function c13235258.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT)
end
-- 定义target函数：检查对象合法性（自己怪兽区表侧表示昆虫族怪兽），发动时需确认e:IsCostChecked()且自己场上存在符合条件的怪兽
function c13235258.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c13235258.filter(chkc) end
	if chk==0 then return e:IsCostChecked()
		-- 检查自己怪兽区是否存在至少1只表侧表示的昆虫族怪兽可供选择为对象
		and Duel.IsExistingTarget(c13235258.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向玩家tp发送选择提示“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家tp从自己怪兽区选择1只表侧表示的昆虫族怪兽作为装备对象
	Duel.SelectTarget(tp,c13235258.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置本次连锁的操作信息为将这张卡本身作为装备卡进行装备（CATEGORY_EQUIP）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 定义activate效果处理函数：确认这张卡仍在魔陷区、与本效果关联且未处于离场确认状态，随后若对象仍表侧在场则装备并注册装备限制与禁止攻击目标效果，否则送去墓地
function c13235258.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_SZONE) then return end
	if not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED) then return end
	-- 获取发动时选择的唯一目标怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为玩家tp的装备卡装备给tc
		Duel.Equip(tp,c,tc)
		-- 注册装备对象限制效果EFFECT_EQUIP_LIMIT：限定本卡只能装备给当前装备怪兽或自己场上的昆虫族怪兽
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(c13235258.eqlimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- 对方不能向那只自己的装备怪兽以外的昆虫族怪兽攻击。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
		e2:SetRange(LOCATION_SZONE)
		e2:SetTargetRange(0,LOCATION_MZONE)
		e2:SetCondition(c13235258.atkcon1)
		e2:SetValue(c13235258.atktg)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e2)
	else
		c:CancelToGrave(false)
	end
end
-- 定义eqlimit判定函数：合法装备对象为当前已装备的怪兽，或自己控制者场上的昆虫族怪兽
function c13235258.eqlimit(e,c)
	return e:GetHandler():GetEquipTarget()==c
		or c:IsControler(e:GetHandlerPlayer()) and c:IsRace(RACE_INSECT)
end
-- 定义atkcon1条件函数：仅当本卡当前有装备怪兽且该怪兽在自己（本卡控制者）场上时，攻击目标限制生效
function c13235258.atkcon1(e)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and ec:GetControler()==e:GetHandlerPlayer()
end
-- 定义atktg函数：规定除装备怪兽以外、自己场上的其他表侧表示昆虫族怪兽不能被对方选为攻击对象
function c13235258.atktg(e,c)
	return c~=e:GetHandler():GetEquipTarget() and c:IsFaceup() and c:IsRace(RACE_INSECT)
end
-- 定义cfilter函数：检查怪兽是否是由指定玩家tp召唤/特殊召唤的
function c13235258.cfilter(c,tp)
	return c:IsSummonPlayer(tp)
end
-- 定义ctcon1条件函数：本卡处于装备状态，且本次召唤·特殊召唤的怪兽中存在由对方召唤的怪兽
function c13235258.ctcon1(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipTarget() and eg:IsExists(c13235258.cfilter,1,nil,1-tp)
end
-- 定义ctop操作函数：提示发动本卡效果后，取得对方场上全部表侧表示怪兽，逐一放置1个鳞粉指示物（0x1045）
function c13235258.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方显示本卡（13235258）的效果发动提示动画（不入连锁）
	Duel.Hint(HINT_CARD,0,13235258)
	-- 取得对方怪兽区所有表侧表示怪兽组g；注：静态诊断YGO319提示此处仅用Card.IsFaceup而未校验IsCanAddCounter，但本效果为不入连锁的永续效果且无需玩家选择，不存在空发问题，ocgcore底层AddCounter会自动跳过无法放置指示物的怪兽，故属误报
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		tc:AddCounter(0x1045,1)
		tc=g:GetNext()
	end
end
-- 定义ctcon2条件函数：本卡处于装备状态、连锁处理结束的效果由对方（ep~=tp）发动，且本卡在连锁发动时已通过aux.chainreg记录过标记
function c13235258.ctcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipTarget() and ep~=tp and e:GetHandler():GetFlagEffect(FLAG_ID_CHAINING)>0
end
-- 定义atkcon2条件函数：仅当本卡处于装备状态时，攻击力·守备力下降效果才生效
function c13235258.atkcon2(e)
	return e:GetHandler():GetEquipTarget()
end
-- 定义atkval数值函数：返回目标怪兽上的鳞粉指示物（0x1045）数量乘以-100
function c13235258.atkval(e,c)
	return c:GetCounter(0x1045)*-100
end
