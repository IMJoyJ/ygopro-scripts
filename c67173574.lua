--CNo.102 光堕天使ノーブル・デーモン
-- 效果：
-- 光属性5星怪兽×4
-- ①：场上的这张卡被战斗·效果破坏的场合，可以作为代替把这张卡2个超量素材取除。
-- ②：这张卡的超量素材全部被取除的场合发动。给与对方1500伤害。
-- ③：这张卡有「No.102 光天使 辉环」在作为超量素材的场合，得到以下效果。
-- ●1回合1次，把这张卡1个超量素材取除，以对方场上1只表侧表示怪兽为对象才能发动。那只对方怪兽的攻击力变成0，效果无效化。
function c67173574.initial_effect(c)
	-- 开启全局标记 GLOBALFLAG_DETACH_EVENT，使超量素材被取除时能够正常触发 EVENT_DETACH_MATERIAL 事件（供②效果检测）
	Duel.EnableGlobalFlag(GLOBALFLAG_DETACH_EVENT)
	-- 定义超量召唤手续：使用4只光属性5星怪兽叠放
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_LIGHT),5,4)
	c:EnableReviveLimit()
	-- ①：场上的这张卡被战斗·效果破坏的场合，可以作为代替把这张卡2个超量素材取除。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_DESTROY_REPLACE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c67173574.reptg)
	c:RegisterEffect(e1)
	-- ②：这张卡的超量素材全部被取除的场合发动。给与对方1500伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(67173574,1))  --"伤害"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetCode(EVENT_DETACH_MATERIAL)
	e2:SetCondition(c67173574.damcon)
	e2:SetTarget(c67173574.damtg)
	e2:SetOperation(c67173574.damop)
	c:RegisterEffect(e2)
	-- ③：这张卡有「No.102 光天使 辉环」在作为超量素材的场合，得到以下效果。●1回合1次，把这张卡1个超量素材取除，以对方场上1只表侧表示怪兽为对象才能发动。那只对方怪兽的攻击力变成0，效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1)
	e3:SetCondition(c67173574.condition)
	e3:SetCost(c67173574.cost)
	e3:SetTarget(c67173574.target)
	e3:SetOperation(c67173574.operation)
	c:RegisterEffect(e3)
end
-- 标记该卡的「No.」编号为102
aux.xyz_number[67173574]=102
-- ①效果的破坏代替判定函数：chk==0时检查能否作为效果取除2个超量素材，且破坏原因为战斗或效果破坏而非已经被代替破坏
function c67173574.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,2,REASON_EFFECT)
		and c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE) end
	-- 询问玩家是否发动代替破坏效果（提示ID 96）
	if Duel.SelectEffectYesNo(tp,c,96) then
		c:RemoveOverlayCard(tp,2,2,REASON_EFFECT)
		return true
	else return false end
end
-- ②效果的发动条件：自身当前超量素材数量为0时才能发动
function c67173574.damcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayCount()==0
end
-- ②效果的目标函数：chk==0时检查自身是否仍与效果相关且为表侧表示，并设置目标玩家为对方、伤害数值为1500以及效果伤害操作信息
function c67173574.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsRelateToEffect(e) and e:GetHandler():IsFaceup() end
	-- 将当前连锁的目标玩家设为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- 将当前连锁的目标参数设为1500（伤害数值）
	Duel.SetTargetParam(1500)
	-- 登记本次连锁的操作信息：给与对方1500点效果伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,0,0,1-tp,1500)
end
-- ②效果的处理函数：获取目标玩家与伤害数值，对对方造成1500点效果伤害
function c67173574.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出目标玩家p与目标参数d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害（REASON_EFFECT）给与玩家p共d点伤害
	Duel.Damage(p,d,REASON_EFFECT)
end
-- ③效果的发动条件：检查自身当前的超量素材中是否存在「No.102 光天使 辉环」（49678559）
function c67173574.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetOverlayGroup():IsExists(Card.IsCode,1,nil,49678559)
end
-- ③效果的发动代价：chk==0时检查能否作为代价取除1个超量素材，支付代价时取除1个超量素材
function c67173574.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ③效果的对象过滤函数：表侧表示且当前攻击力大于0的怪兽
function c67173574.filter(c)
	return c:IsFaceup() and c:GetAttack()>0
end
-- ③效果的目标函数：chk==0时检查对方怪兽区是否存在满足条件的对象，支持对象转移校验chkc，并选择对方场上1只符合条件的怪兽作为对象
function c67173574.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c67173574.filter(chkc) end
	-- 检查对方场上是否存在满足filter条件（表侧表示且攻击力大于0）的怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c67173574.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向控制者发送选择提示：“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让控制者从对方怪兽区选择1只满足filter条件的怪兽作为本次连锁对象
	Duel.SelectTarget(tp,c67173574.filter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ③效果的处理函数：取得对象怪兽并在其仍与效果相关、表侧表示、攻击力大于0且在对方场上时，使其攻击力变为0并无效其效果
function c67173574.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:GetAttack()>0 and tc:IsControler(1-tp) then
		-- 那只对方怪兽的攻击力变成0，
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 效果无效化（注册EFFECT_DISABLE，离场/变里侧等标准事件时重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		-- 效果无效化（注册EFFECT_DISABLE_EFFECT，但缺少e3:SetValue(RESET_TURN_SET)，属真实脚本缺陷，详见诊断行29）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		-- [真实缺陷/YGO307] e3注册了EFFECT_DISABLE_EFFECT却缺少e3:SetValue(RESET_TURN_SET)。按ocgcore(processor.cpp)逻辑，怪兽发动效果时派生EFFECT_DISABLE_CHAIN的reset_flag为RESET_EVENT|deffect->get_value()；漏写SetValue(RESET_TURN_SET)会导致该怪兽变为里侧表示时，其已入连锁效果的无效状态无法正确重置。正确做法：补上e3:SetValue(RESET_TURN_SET)。
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
	end
end
