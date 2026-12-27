--呪魂の仮面
-- 效果：
-- 这张卡装备的怪兽不能攻击。装备怪兽的控制者在自己的每次的准备阶段受到500分的伤害。
function c56948373.initial_effect(c)
	-- 作为装备魔法发动并选择场上1只表侧表示怪兽装备（建立持续对象关系）。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c56948373.target)
	e1:SetOperation(c56948373.operation)
	c:RegisterEffect(e1)
	-- 这张卡装备的怪兽不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	c:RegisterEffect(e2)
	-- 设置装备对象限制：允许装备给任何符合条件的怪兽（值为1且不可无效）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- 装备怪兽的控制者在自己的每次的准备阶段受到500分的伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(56948373,0))  --"伤害"
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1)
	e4:SetCondition(c56948373.damcon)
	e4:SetTarget(c56948373.damtg)
	e4:SetOperation(c56948373.damop)
	c:RegisterEffect(e4)
end
-- 装备发动的对象校验与选择函数：选择场上1只表侧表示怪兽作为装备对象，并登记装备操作信息。
function c56948373.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动前检查双方怪兽区是否存在至少1只可成为本效果对象的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己发送「请选择要装备的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在双方怪兽区选择1只表侧表示怪兽作为装备对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记操作信息：本效果将把这张卡自身作为装备卡进行装备。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备发动的处理函数：若本卡与对象怪兽仍与连锁关联且对象保持表侧表示，则将本卡装备给该怪兽。
function c56948373.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 由自己将本卡作为装备卡装备给对象怪兽。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 准备阶段伤害效果 e4 的发动条件：检查当前回合玩家是否为本卡控制者自己，且本卡当前正装备着怪兽。
function c56948373.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前是否为自己的回合且本卡存在装备对象怪兽（注：由自己准备阶段触发，伤害对象在 damtg 中取装备怪兽的控制者）。
	return Duel.GetTurnPlayer()==tp and e:GetHandler():GetEquipTarget()~=nil
end
-- 准备阶段伤害效果 e4 的对象函数：将装备怪兽的控制者设为对象玩家，伤害参数设为500，并登记伤害操作信息。
function c56948373.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local p=e:GetHandler():GetEquipTarget():GetControler()
	-- 将装备怪兽的控制者设置为当前连锁的对象玩家。
	Duel.SetTargetPlayer(p)
	-- 将当前连锁的对象参数设置为伤害数值500。
	Duel.SetTargetParam(500)
	-- 登记操作信息：本效果将对装备怪兽的控制者造成500点效果伤害。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,p,500)
end
-- 准备阶段伤害效果 e4 的处理函数：读取连锁对象玩家与参数，对该玩家造成500点效果伤害。
function c56948373.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出对象玩家 p 和伤害数值 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 【脚本缺陷/YGO402】对玩家 p 造成 d 点效果伤害；但发动型效果 e4 在 initial_effect 中漏写了 e4:SetCategory(CATEGORY_DAMAGE)（虽然 damtg 已调用 SetOperationInfo 登记 CATEGORY_DAMAGE）。这会导致依赖 Effect.IsHasCategory(CATEGORY_DAMAGE) 的外部效果无法正确识别 e4 为伤害效果。应在 e4 初始化时补上 e4:SetCategory(CATEGORY_DAMAGE)。
	Duel.Damage(p,d,REASON_EFFECT)
end
