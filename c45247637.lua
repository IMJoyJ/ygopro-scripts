--薔薇の刻印
-- 效果：
-- 从自己墓地把1只植物族怪兽除外，以对方场上1只表侧表示怪兽为对象才能把这张卡发动。
-- ①：得到装备怪兽的控制权。
-- ②：自己结束阶段发动。这张卡的①的效果直到下次的自己准备阶段无效。
function c45247637.initial_effect(c)
	-- 从自己墓地把1只植物族怪兽除外，以对方场上1只表侧表示怪兽为对象才能把这张卡发动。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_CONTROL+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCost(c45247637.cost)
	e1:SetTarget(c45247637.target)
	e1:SetOperation(c45247637.operation)
	c:RegisterEffect(e1)
	-- ②：自己结束阶段发动。这张卡的①的效果直到下次的自己准备阶段无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(45247637,0))  --"控制权转移"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c45247637.retcon)
	e2:SetOperation(c45247637.retop)
	c:RegisterEffect(e2)
	-- ①：得到装备怪兽的控制权。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_SET_CONTROL)
	e4:SetCondition(c45247637.ctcon)
	e4:SetValue(c45247637.ctval)
	c:RegisterEffect(e4)
	-- 定义这张装备魔法卡的装备对象限制：可装备对方场上的怪兽或已经装备的怪兽（防止得到控制权后因控制者变更导致装备自毁）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_EQUIP_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c45247637.eqlimit)
	c:RegisterEffect(e5)
end
-- 发动代价的墓地筛选函数：筛选自己墓地可被除外的植物族怪兽
function c45247637.costfilter(c)
	-- 检查卡片是否是植物族且能否被除外。【真实缺陷/YGO352】：该函数仅用于cost中配合Duel.Remove(...,REASON_COST)支付代价，但错误使用了非代价谓词c:IsAbleToRemove()而非c:IsAbleToRemoveAsCost()。在涉及「不能作为代价除外」或仅拦截REASON_COST/REASON_EFFECT差异的卡效环境下，判定语义不准确，应改为c:IsAbleToRemoveAsCost()
	return c:IsRace(RACE_PLANT) and c:IsAbleToRemove()
end
-- 发动代价函数：从自己墓地选择1只植物族怪兽作为代价表侧除外
function c45247637.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只满足costfilter条件的植物族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c45247637.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送选择要除外的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只植物族怪兽
	local g=Duel.SelectMatchingCard(tp,c45247637.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的植物族怪兽表侧表示作为代价（REASON_COST）除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 发动对象的怪兽筛选函数：必须是表侧表示怪兽
function c45247637.filter(c)
	return c:IsFaceup()
end
-- 取对象与发动检查函数：检查对方场上是否有表侧表示怪兽并设置控制权转移与自身装备的操作信息
function c45247637.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c45247637.filter(chkc) end
	-- 检查对方怪兽区是否存在至少1只可成为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(c45247637.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送选择要改变控制权的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 从对方怪兽区选择1只表侧表示怪兽作为本次连锁的对象
	local g=Duel.SelectTarget(tp,c45247637.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：预计获得作为对象的怪兽的控制权
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
	-- 设置当前连锁的操作信息：预计把这张卡自身装备出去
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备对象限制判断函数：对象控制者与装备卡控制者不同，或该怪兽已经是这张卡的装备对象时允许装备
function c45247637.eqlimit(e,c)
	return e:GetHandlerPlayer()~=c:GetControler() or e:GetHandler():GetEquipTarget()==c
end
-- 卡的发动处理函数：若自身与对象怪兽仍有关联且对象为表侧表示，则将这张卡装备给对象怪兽
function c45247637.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁取对象的那1只对方怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 将这张卡作为自己玩家的装备卡装备给目标怪兽tc
		Duel.Equip(tp,c,tc)
	end
end
-- ②效果的发动条件函数：限制在自己的结束阶段发动
function c45247637.retcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否是这张卡的控制者（自己）
	return tp==Duel.GetTurnPlayer()
end
-- ②效果的处理函数：给这张卡注册一个持续到下次自己准备阶段的标识效果，使①效果在该期间无效
function c45247637.retop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(45247637,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,0,1)
end
-- ①效果（控制权转移）的生效条件函数：这张卡不存在②效果施加的无效化标识时才适用
function c45247637.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(45247637)==0
end
-- ①效果的控制权设置值函数：将装备怪兽的控制权归于这张卡的控制者
function c45247637.ctval(e,c)
	return e:GetHandlerPlayer()
end
