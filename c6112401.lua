--身剣一体
-- 效果：
-- 自己场上存在的怪兽只有表侧表示的名字带有「X-剑士」的怪兽1只的场合才能发动。发动后这张卡变成攻击力上升800的装备卡，给那1只怪兽装备。装备怪兽战斗破坏对方怪兽的场合，从自己卡组抽1张卡。
function c6112401.initial_effect(c)
	-- 自己场上存在的怪兽只有表侧表示的名字带有「X-剑士」的怪兽1只的场合才能发动。发动后这张卡变成攻击力上升800的装备卡，给那1只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCondition(c6112401.condition)
	e1:SetCost(c6112401.cost)
	e1:SetTarget(c6112401.target)
	e1:SetOperation(c6112401.operation)
	c:RegisterEffect(e1)
end
-- 发动条件：不在伤害步骤的伤害计算后阶段，且自己怪兽区只有1只表侧表示的「X-剑士」（0x100d）怪兽时才能发动，并暂存该怪兽到 LabelObject
function c6112401.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 如果当前处于伤害计算后的伤害步骤（PHASE_DAMAGE 且 IsDamageCalculated() 为 true）则不能发动
	if Duel.GetCurrentPhase()==PHASE_DAMAGE and Duel.IsDamageCalculated() then return false end
	-- 获取自己怪兽区域的所有卡片组成的卡片组
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	local tc=g:GetFirst()
	e:SetLabelObject(tc)
	return g:GetCount()==1 and tc:IsFaceup() and tc:IsSetCard(0x100d)
end
-- 发动代价（陷阱装备化惯用写法）：给予自身本连锁内留在场上的效果（EFFECT_REMAIN_FIELD），并注册监听该连锁被无效时取消留场的连续效果
function c6112401.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 获取当前发动连锁的唯一标识 CHAININFO_CHAIN_ID
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	-- 在本次连锁处理期间使这张卡保持留在场上（用于实现发动后变成装备卡）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_REMAIN_FIELD)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetReset(RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 监听本次连锁被无效的事件（EVENT_CHAIN_DISABLED），若该连锁无效则取消这张卡的留场状态使其按常规送去墓地
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_DISABLED)
	e2:SetOperation(c6112401.tgop)
	e2:SetLabel(cid)
	e2:SetReset(RESET_CHAIN)
	-- 将监听连锁无效的连续效果注册到自己玩家区域
	Duel.RegisterEffect(e2,tp)
end
-- 连锁无效回调：匹配触发事件的连锁 ID，若自身仍与该连锁相关联则调用 CancelToGrave(false) 取消留场
function c6112401.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取被无效连锁 ev 的唯一标识 CHAININFO_CHAIN_ID
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid~=e:GetLabel() then return end
	if e:GetOwner():IsRelateToChain(ev) then
		e:GetOwner():CancelToGrave(false)
	end
end
-- 目标设置函数（target）：发动确认时检查已通过代价流程且暂存的怪兽可作为效果对象，并绑定对象与装备操作信息
function c6112401.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	if chk==0 then return e:IsCostChecked()
		and e:GetLabelObject():IsCanBeEffectTarget(e) end
	-- 将 condition 暂存的自己场上唯一的「X-剑士」怪兽设置为当前连锁的对象
	Duel.SetTargetCard(e:GetLabelObject())
	-- 设置当前连锁的操作信息：将这张卡作为装备卡装备（CATEGORY_EQUIP）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 效果处理函数：确认自身仍在魔陷区且与效果相关联、未确认离场后，若对象怪兽仍在场且表侧表示则将其装备给对象，并赋予抽卡效果、加攻效果与装备限制
function c6112401.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_SZONE) then return end
	if not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED) then return end
	-- 获取当前连锁的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为自己玩家控制的装备卡装备给对象怪兽
		Duel.Equip(tp,c,tc)
		-- 装备怪兽战斗破坏对方怪兽的场合，从自己卡组抽1张卡。（注：关联子函数 drcon 存在真实缺陷 YGO398，未校验被破坏怪兽/装备怪兽的控制者）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
		e1:SetCategory(CATEGORY_DRAW)
		e1:SetDescription(aux.Stringid(6112401,0))  --"抽卡"
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetCode(EVENT_BATTLE_DESTROYING)
		e1:SetRange(LOCATION_SZONE)
		e1:SetCondition(c6112401.drcon)
		e1:SetTarget(c6112401.drtg)
		e1:SetOperation(c6112401.drop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- 发动后这张卡变成攻击力上升800的装备卡（对装备怪兽赋予攻击力上升800的永续效果）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		e2:SetValue(800)
		c:RegisterEffect(e2)
		-- 设置不可无效的装备限制效果 EFFECT_EQUIP_LIMIT（按官方 FAQ fid=9290，装备怪兽控制权移给对方后身剑一体不会自毁，故保留当前装备对象合法性检查；若用《移情裁缝》转移则仍须满足自己场上只有1只「X-剑士」）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_EQUIP_LIMIT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetValue(c6112401.eqlimit)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e3)
	else
		c:CancelToGrave(false)
	end
end
-- 装备限制函数：若 c 是当前已装备对象则允许保持装备（符合 FAQ fid=9290 控制权转移后不破坏），否则要求自己场上只有1只怪兽且该怪兽为 c 并带有「X-剑士」字段
function c6112401.eqlimit(e,c)
	if e:GetHandler():GetEquipTarget()==c then return true end
	-- 获取这张卡的控制者自己怪兽区域的所有怪兽
	local g=Duel.GetFieldGroup(e:GetHandlerPlayer(),LOCATION_MZONE,0)
	local tc=g:GetFirst()
	return g:GetCount()==1 and tc==c and c:IsSetCard(0x100d)
end
-- 触发条件函数：检查战斗破坏事件 eg 中是否包含当前装备怪兽（缺陷详见第 99 行）
function c6112401.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查 eg 是否包含装备怪兽（真实缺陷 YGO398：虽然按官方 FAQ fid=9290，装备怪兽控制权移给对方后身剑一体不会自毁，但此处仅判断 eg:IsContains(ec)，未校验装备怪兽控制者 ec:IsControler(tp) 或被破坏怪兽原本控制者 ec:GetBattleTarget():IsPreviousControler(1-tp)；当装备怪兽控制权移给对方并战斗破坏己方怪兽时也会非法触发抽1张卡。正确写法应补充校验被破坏的是对方怪兽或装备怪兽仍由自己控制）
	return eg:IsContains(e:GetHandler():GetEquipTarget())
end
-- 抽卡效果的目标设置函数（target）：设定对象玩家为自己、参数为1并声明 CATEGORY_DRAW 操作信息
function c6112401.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为抽卡数量 1
	Duel.SetTargetParam(1)
	-- 设置当前连锁的操作信息：自己抽1张卡（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 抽卡效果的处理函数：读取对象玩家与抽卡数量并执行效果抽卡
function c6112401.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中读取对象玩家 p 与对象参数（抽卡数量）d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因从卡组抽 d 张卡
	Duel.Draw(p,d,REASON_EFFECT)
end
