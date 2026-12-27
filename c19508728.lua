--月鏡の盾
-- 效果：
-- ①：这张卡的装备怪兽和对方怪兽进行战斗的伤害计算时发动。装备怪兽的攻击力·守备力只在伤害计算时变成进行战斗的对方怪兽的攻击力和守备力之内较高方的数值＋100。
-- ②：表侧表示的这张卡从场上送去墓地的场合，支付500基本分发动。这张卡回到卡组最上面或者最下面。
function c19508728.initial_effect(c)
	-- 装备魔法卡的发动：以场上1只表侧表示怪兽为对象，将这张卡装备给它。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c19508728.target)
	e1:SetOperation(c19508728.activate)
	c:RegisterEffect(e1)
	-- 设置装备对象限制：允许装备给任意表侧表示怪兽，且此限制效果不能被无效。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ①：这张卡的装备怪兽和对方怪兽进行战斗的伤害计算时发动。装备怪兽的攻击力·守备力只在伤害计算时变成进行战斗的对方怪兽的攻击力和守备力之内较高方的数值＋100。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c19508728.atkcon)
	e3:SetOperation(c19508728.atkop)
	c:RegisterEffect(e3)
	-- ②：表侧表示的这张卡从场上送去墓地的场合，支付500基本分发动。这张卡回到卡组最上面或者最下面。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TODECK)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCondition(c19508728.tdcon)
	e4:SetCost(c19508728.tdcost)
	e4:SetTarget(c19508728.tdtg)
	e4:SetOperation(c19508728.tdop)
	c:RegisterEffect(e4)
end
-- 发动时的目标函数：检查场上是否有表侧表示怪兽，选择1只作为装备对象并登记装备操作信息。
function c19508728.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动条件检查：确认双方怪兽区域至少有1只表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送选择提示：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在双方场上选择1只表侧表示怪兽作为连锁对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记将这张卡装备出去的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动时的处理函数：若自身和对象均仍保持联系且对象仍为表侧表示，则将这张卡装备给对象怪兽。
function c19508728.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 执行装备操作，将这张卡装备给对象怪兽。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ①效果的发动条件：检查装备怪兽是否正在与对方表侧表示怪兽进行战斗。
function c19508728.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- [真实脚本缺陷/YGO330] 未先对 ec 判空就直接调用 ec:GetBattleTarget()，而第54行又对 ec 做了判空；若 ec 为 nil（如未装备状态被评估）将在此提前触发运行时崩溃，应将 `ec and` 校验前置。
	local tc=ec:GetBattleTarget()
	return ec and tc and tc:IsFaceup() and tc:IsControler(1-tp)
end
-- ①效果的处理函数：计算对方战斗怪兽攻击力与守备力中的较高值并加100，在伤害计算期间将装备怪兽的攻守都设定为该数值。
function c19508728.atkop(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- [真实脚本缺陷/YGO330] 未先对 ec 判空就直接调用 ec:GetBattleTarget()，而第59行又对 ec 做了判空；若处理时装备怪兽已离场或解除装备导致 ec 为 nil，将在此提前触发运行时崩溃，应将 `if not ec then return end` 前置。
	local tc=ec:GetBattleTarget()
	if ec and tc and ec:IsFaceup() and tc:IsFaceup() then
		local val=math.max(tc:GetAttack(),tc:GetDefense())
		-- 装备怪兽的攻击力·守备力只在伤害计算时变成进行战斗的对方怪兽的攻击力和守备力之内较高方的数值＋100。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(val+100)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE_CAL)
		ec:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
		ec:RegisterEffect(e2)
	end
end
-- ②效果的发动条件：检查这张卡送去墓地前是否以表侧表示存在于场上。
function c19508728.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousLocation(LOCATION_ONFIELD)
end
-- ②效果的代价函数：检查并支付500基本分。
function c19508728.tdcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：确认自己玩家能否支付500基本分。
	if chk==0 then return Duel.CheckLPCost(tp,500) end
	-- 让自己在发动时支付500基本分作为代价。
	Duel.PayLPCost(tp,500)
end
-- ②效果的目标函数：必发效果直接返回true，并登记自身返回卡组的操作信息。
function c19508728.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记将这张卡自身返回卡组的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：若这张卡仍在墓地保持联系，则选择放回卡组最上面或最下面。
function c19508728.tdop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 让自己在“卡组最上面”（0）和“卡组最下面”（1）之间选择一项。
		local opt=Duel.SelectOption(tp,aux.Stringid(19508728,0),aux.Stringid(19508728,1))  --"卡组最上面/卡组最下面"
		-- 根据所选位置（opt=0卡组顶，opt=1卡组底）将这张卡以效果原因返回持有者卡组。
		Duel.SendtoDeck(e:GetHandler(),nil,opt,REASON_EFFECT)
	end
end
