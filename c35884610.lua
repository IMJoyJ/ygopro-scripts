--U.A.パワードギプス
-- 效果：
-- 「超级运动员」怪兽才能装备。
-- ①：装备怪兽的攻击力·守备力上升1000，装备怪兽和对方怪兽进行战斗的场合，给与对方的战斗伤害变成2倍。
-- ②：装备怪兽的攻击破坏怪兽的场合才能发动。这次战斗阶段中，装备怪兽只再1次可以攻击。
-- ③：自己准备阶段发动。装备怪兽除外。
-- ④：装备怪兽回到手卡让这张卡被送去墓地的场合才能发动。这张卡回到手卡。
function c35884610.initial_effect(c)
	-- 「超级运动员」怪兽才能装备。（当前实现允许选择双方场上的表侧「超级运动员」怪兽为装备对象）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c35884610.target)
	e1:SetOperation(c35884610.operation)
	c:RegisterEffect(e1)
	-- 「超级运动员」怪兽才能装备。装备对象限制效果，且该限制自身不能被无效
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(c35884610.eqlimit)
	c:RegisterEffect(e2)
	-- ①：装备怪兽的攻击力上升1000（随后通过 e4 克隆实现守备力上升1000）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(1000)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)
	-- ①：装备怪兽和对方怪兽进行战斗的场合，给与对方的战斗伤害变成2倍。（缺陷提示：damcon 未校验战斗双方控制者，装备给对方怪兽时可能误把己方怪兽视为对方怪兽而翻倍对方受到的战斗伤害。）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	e5:SetCondition(c35884610.damcon)
	-- 使用 aux.ChangeBattleDamage(1,DOUBLE_DAMAGE) 将对方(1)受到的战斗伤害改为2倍
	e5:SetValue(aux.ChangeBattleDamage(1,DOUBLE_DAMAGE))
	c:RegisterEffect(e5)
	-- ②：装备怪兽的攻击破坏怪兽的场合才能发动。这次战斗阶段中，装备怪兽只再1次可以攻击。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(35884610,0))  --"连续攻击"
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCode(EVENT_BATTLED)
	e6:SetCondition(c35884610.atcon)
	e6:SetOperation(c35884610.atop)
	c:RegisterEffect(e6)
	-- ③：自己准备阶段发动。装备怪兽除外。
	local e7=Effect.CreateEffect(c)
	e7:SetCategory(CATEGORY_REMOVE)
	e7:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e7:SetRange(LOCATION_SZONE)
	e7:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e7:SetCountLimit(1)
	e7:SetCondition(c35884610.rmcon)
	e7:SetTarget(c35884610.rmtg)
	e7:SetOperation(c35884610.rmop)
	c:RegisterEffect(e7)
	-- ④：装备怪兽回到手卡让这张卡被送去墓地的场合才能发动。这张卡回到手卡。
	local e8=Effect.CreateEffect(c)
	e8:SetDescription(aux.Stringid(35884610,1))  --"返回手卡"
	e8:SetCategory(CATEGORY_TOHAND)
	e8:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e8:SetProperty(EFFECT_FLAG_DELAY)
	e8:SetCode(EVENT_TO_GRAVE)
	e8:SetCondition(c35884610.thcon)
	e8:SetTarget(c35884610.thtg)
	e8:SetOperation(c35884610.thop)
	c:RegisterEffect(e8)
end
-- 装备限制函数：只要卡名含有「超级运动员」(0xb2)即可装备（未限定控制者为自己）
function c35884610.eqlimit(e,c)
	return c:IsSetCard(0xb2)
end
-- 过滤函数：筛选表侧表示且卡名含有「超级运动员」(0xb2)的怪兽
function c35884610.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xb2)
end
-- 装备卡发动的目标检测与选取函数：从双方怪兽区选1只符合条件的「超级运动员」怪兽作为装备对象并登记装备操作信息
function c35884610.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c35884610.filter(chkc) end
	-- 检查双方怪兽区是否存在至少1只符合条件的表侧表示「超级运动员」怪兽
	if chk==0 then return Duel.IsExistingTarget(c35884610.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从双方怪兽区选择1只「超级运动员」怪兽作为装备对象
	Duel.SelectTarget(tp,c35884610.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记将这张卡作为装备卡装备的操作信息
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备卡发动的处理函数：若自身和对象均仍与效果关联且对象表侧表示，则执行装备
function c35884610.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张装备卡装备给对象怪兽tc
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ①的伤害翻倍条件函数：当前仅判断装备怪兽是否存在战斗对象（缺陷：未校验控制者关系，详见 YGO398 诊断）
function c35884610.damcon(e)
	-- 检查装备怪兽当前是否有战斗对象（【静态诊断确认：真实边界缺陷 / YGO398】e2 与 target 均未限定只能装备给己方怪兽，且此处未校验战斗对象或装备怪兽的控制者。若将此卡装备给对方「超级运动员」怪兽（或发生控制权转移）且其与己方怪兽战斗时，此处仍返回 true，导致 aux.ChangeBattleDamage(1,DOUBLE_DAMAGE) 错误地将对方受到的战斗伤害翻倍；应补充控制者校验，如确认 bc:IsControler(1-e:GetHandlerPlayer()) 或按裁定核验装备怪兽控制者。）
	return e:GetHandler():GetEquipTarget():GetBattleTarget()~=nil
end
-- ②效果发动条件函数：装备怪兽的战斗对象因战斗被破坏，且装备怪兽满足可以继续连锁攻击的条件
function c35884610.atcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler():GetEquipTarget()
	local bc=c:GetBattleTarget()
	return bc and bc:IsStatus(STATUS_BATTLE_DESTROYED) and c:IsChainAttackable()
end
-- ②效果处理函数：给装备怪兽赋予本次战斗阶段内可额外攻击1次的单体效果
function c35884610.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetHandler():GetEquipTarget()
	-- 这次战斗阶段中，装备怪兽只再1次可以攻击（注册持续到战斗阶段结束的 EFFECT_EXTRA_ATTACK=1 效果）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EFFECT_EXTRA_ATTACK)
	e1:SetValue(1)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
	tc:RegisterEffect(e1)
end
-- ③效果发动条件函数：限定在自己的准备阶段
function c35884610.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为自己
	return Duel.GetTurnPlayer()==tp
end
-- ③效果发动检测与目标设定函数：必发效果，登记将当前装备怪兽除外的信息
function c35884610.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记将这张卡的装备对象怪兽除外（CATEGORY_REMOVE）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,e:GetHandler():GetEquipTarget(),1,0,0)
end
-- ③效果处理函数：若仍存在装备怪兽，将其以表侧表示除外
function c35884610.rmop(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	if ec then
		-- 将装备怪兽ec以表侧表示、效果原因除外
		Duel.Remove(ec,POS_FACEUP,REASON_EFFECT)
	end
end
-- ④效果发动条件函数：这张卡因失去装备对象（REASON_LOST_TARGET）被送去墓地，且原先的装备怪兽当前位于手卡
function c35884610.thcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_LOST_TARGET) and c:GetPreviousEquipTarget():IsLocation(LOCATION_HAND)
end
-- ④效果发动检测与目标设定函数：检查墓地的这张卡是否能加入手卡并登记回收操作信息
function c35884610.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 登记将这张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ④效果处理函数：若这张卡仍与效果关联，则将其返回手卡
function c35884610.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以效果原因返回持有者手卡
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
