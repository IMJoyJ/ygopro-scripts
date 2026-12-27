--古代の機械掌
-- 效果：
-- 名字带有「古代的机械」的怪兽才能装备。和装备怪兽进行战斗的怪兽在那个伤害步骤结束时破坏。
function c40830387.initial_effect(c)
	-- 发动装备魔法卡，选择场上表侧表示的1只名字带有「古代的机械」的怪兽并装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c40830387.target)
	e1:SetOperation(c40830387.operation)
	c:RegisterEffect(e1)
	-- 名字带有「古代的机械」的怪兽才能装备。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(c40830387.eqlimit)
	c:RegisterEffect(e2)
	-- 和装备怪兽进行战斗的怪兽在那个伤害步骤结束时破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(40830387,0))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_DAMAGE_STEP_END)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c40830387.descon)
	e3:SetTarget(c40830387.destg)
	e3:SetOperation(c40830387.desop)
	c:RegisterEffect(e3)
end
-- 装备限制函数：限定只有卡名带有「古代的机械」的怪兽才能装备这张卡。
function c40830387.eqlimit(e,c)
	return c:IsSetCard(0x7)
end
-- 筛选双方场上表侧表示且卡名带有「古代的机械」的怪兽。
function c40830387.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x7)
end
-- 装备发动的目标处理函数：检查并选择双方场上1只表侧表示的「古代的机械」怪兽作为装备对象，并登记装备操作信息。
function c40830387.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c40830387.filter(chkc) end
	-- 检查双方场上是否存在至少1只可成为装备对象的「古代的机械」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c40830387.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送选择提示：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己玩家选择双方场上1只表侧表示的「古代的机械」怪兽作为对象。
	Duel.SelectTarget(tp,c40830387.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预计将这张卡作为装备卡装备。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备发动的结算处理函数：确认本卡与对象怪兽均仍与效果关联且对象表侧表示后，执行装备。
function c40830387.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁取对象的那只怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为自己玩家的装备卡装备给目标怪兽。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 破坏效果的发动条件函数：找出在伤害步骤结束时与装备怪兽进行战斗的对手怪兽存入 LabelObject，并确认其与战斗关联。
function c40830387.descon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	local dt=nil
	-- 如果装备怪兽是攻击怪兽，则将攻击目标设为待破坏怪兽 dt。
	if ec==Duel.GetAttacker() then dt=Duel.GetAttackTarget()
	-- 【防御性提示/YGO330】ec（来自 GetEquipTarget()）未先判空即与 Duel.GetAttackTarget() 用 == 比较；若在无装备对象（ec==nil）且发生直接攻击（GetAttackTarget()==nil）时，Lua 中 nil==nil 恒为 true 会将攻击怪兽误赋给 dt。不过在当前 OCG 规则下纯装备魔法无装备对象时会离场，暂无实际可触发场景，建议防御性写作 elseif ec and ec==Duel.GetAttackTarget() then dt=Duel.GetAttacker() end。
	elseif ec==Duel.GetAttackTarget() then dt=Duel.GetAttacker() end
	e:SetLabelObject(dt)
	return dt and dt:IsRelateToBattle()
end
-- 破坏效果的目标处理函数：必发效果直接返回 true，并设置针对 LabelObject 怪兽的破坏操作信息。
function c40830387.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计破坏与装备怪兽进行战斗的那只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetLabelObject(),1,0,0)
end
-- 破坏效果的结算处理函数：从 LabelObject 取出战斗对手怪兽，若仍与战斗关联则将其破坏。
function c40830387.desop(e,tp,eg,ep,ev,re,r,rp)
	local dt=e:GetLabelObject()
	if dt:IsRelateToBattle() then
		-- 以效果原因破坏与装备怪兽进行战斗的那只怪兽。
		Duel.Destroy(dt,REASON_EFFECT)
	end
end
