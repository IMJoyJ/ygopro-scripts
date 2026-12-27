--セレンの呪眼
-- 效果：
-- 「咒眼」怪兽才能装备。这个卡名的③的效果1回合只能使用1次。
-- ①：装备怪兽不会被战斗以及对方的效果破坏，不会成为对方的效果的对象。
-- ②：每次自己把装备怪兽的效果或者这张卡以外的「咒眼」魔法·陷阱卡发动才发动。装备怪兽的攻击力上升500，自己失去500基本分。
-- ③：支付1000基本分，从自己墓地把「太阴之咒眼」以外的1张「咒眼」魔法·陷阱卡除外才能发动。墓地的这张卡在自己场上盖放。
function c44133040.initial_effect(c)
	-- 「咒眼」怪兽才能装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c44133040.target)
	e1:SetOperation(c44133040.operation)
	c:RegisterEffect(e1)
	-- 注册装备对象限制效果：仅「咒眼」(0x129)怪兽可以装备这张卡
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetValue(c44133040.eqlimit)
	c:RegisterEffect(e2)
	-- ①：装备怪兽不会被战斗以及对方的效果破坏，不会成为对方的效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 设定装备怪兽不会被对方效果破坏的判定函数aux.indoval
	e4:SetValue(aux.indoval)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 设定装备怪兽不会成为对方效果对象的判定函数aux.tgoval（注：背景速查条目的伪代码漏了1-，实际引擎为对方rp不等于己方时生效）
	e5:SetValue(aux.tgoval)
	c:RegisterEffect(e5)
	-- ②：每次自己把装备怪兽的效果或者这张卡以外的「咒眼」魔法·陷阱卡发动才发动。装备怪兽的攻击力上升500，自己失去500基本分。
	local e7=Effect.CreateEffect(c)
	e7:SetDescription(aux.Stringid(44133040,0))  --"攻击力上升并失去基本分"
	e7:SetCategory(CATEGORY_ATKCHANGE)
	e7:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e7:SetCode(EVENT_CHAINING)
	e7:SetRange(LOCATION_SZONE)
	e7:SetCondition(c44133040.atkcon)
	e7:SetOperation(c44133040.atkop)
	c:RegisterEffect(e7)
	-- 这个卡名的③的效果1回合只能使用1次。③：支付1000基本分，从自己墓地把「太阴之咒眼」以外的1张「咒眼」魔法·陷阱卡除外才能发动。墓地的这张卡在自己场上盖放。
	local e8=Effect.CreateEffect(c)
	e8:SetDescription(aux.Stringid(44133040,1))  --"这张卡在自己场上盖放"
	e8:SetCategory(CATEGORY_SSET)
	e8:SetType(EFFECT_TYPE_IGNITION)
	e8:SetRange(LOCATION_GRAVE)
	-- 【真实缺陷/YGO327】e8的SetCountLimit使用了与本卡卡号(44133040)无关的ID 52840268（本地脚本库中甚至不存在c52840268.lua，疑似历史占位符或复制遗漏）；这会导致本卡③效果与任何共用52840268的代码错误共享每回合1次限制，应改为e8:SetCountLimit(1,44133040)
	e8:SetCountLimit(1,52840268)
	e8:SetCost(c44133040.setcost)
	e8:SetTarget(c44133040.settg)
	e8:SetOperation(c44133040.setop)
	c:RegisterEffect(e8)
end
-- 装备对象筛选函数：筛选表侧表示且卡名带有「咒眼」(0x129)字段的怪兽
function c44133040.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x129)
end
-- 发动目标函数：校验场上存在可装备的「咒眼」怪兽，选择1只并设置装备操作信息
function c44133040.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c44133040.filter(chkc) end
	-- 校验双方怪兽区是否存在至少1只表侧表示的「咒眼」怪兽
	if chk==0 then return Duel.IsExistingTarget(c44133040.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动方玩家发送“请选择要装备的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择双方怪兽区1只表侧表示的「咒眼」怪兽作为当前连锁对象
	Duel.SelectTarget(tp,c44133040.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的装备操作信息（对象为本卡自身，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动处理函数：确认本卡与对象均有效且对象仍为表侧表示后执行装备
function c44133040.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的唯一效果对象怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将本卡作为装备卡装备给对象怪兽tc
		Duel.Equip(tp,c,tc)
	end
end
-- 装备限制函数：判定待检查怪兽是否属于「咒眼」(0x129)字段
function c44133040.eqlimit(e,c)
	return c:IsSetCard(0x129)
end
-- ②效果触发条件函数：判断是否是自己发动了装备怪兽的怪兽效果，或发动了这张卡以外的「咒眼」魔法·陷阱卡的卡的发动
function c44133040.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=re:GetHandler()
	return rp==tp
		and ((re:IsActiveType(TYPE_MONSTER) and c:GetEquipTarget()==rc)
			or (re:IsHasType(EFFECT_TYPE_ACTIVATE) and rc:IsSetCard(0x129) and rc~=c))
end
-- ②效果处理函数：确认装备怪兽存在且本卡仍与本效果有联系后，赋予装备怪兽攻击力上升500并让己方失去500基本分
function c44133040.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if ec and c:IsRelateToEffect(e) then
		-- 为装备怪兽注册永续单体效果：攻击力永久上升500（离场或里侧后重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e1)
		-- 将控制者当前基本分减少500点（属于失去基本分而非效果伤害）
		Duel.SetLP(tp,Duel.GetLP(tp)-500)
	end
end
-- ③效果代价筛选函数：筛选「咒眼」魔法·陷阱卡、卡名不是「太阴之咒眼」(44133040)且可作为代价除外的卡
function c44133040.costfilter(c)
	return c:IsSetCard(0x129) and c:IsType(TYPE_SPELL+TYPE_TRAP) and not c:IsCode(44133040) and c:IsAbleToRemoveAsCost()
end
-- ③效果代价函数：校验能否支付1000LP且墓地有符合条件的卡，随后支付1000LP并选择墓地1张卡表侧除外
function c44133040.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 校验控制者能否支付1000点基本分，且自己墓地是否存在至少1张符合条件的「咒眼」魔法·陷阱卡
	if chk==0 then return Duel.CheckLPCost(tp,1000) and Duel.IsExistingMatchingCard(c44133040.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 让控制者支付1000点基本分
	Duel.PayLPCost(tp,1000)
	-- 向控制者发送“请选择要除外的卡”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1张符合条件的「咒眼」魔法·陷阱卡存入卡片组g
	local g=Duel.SelectMatchingCard(tp,c44133040.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将卡片组g以表侧表示作为发动代价除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ③效果目标函数：校验墓地的本卡当前是否可以盖放，并设置离开墓地的操作信息
function c44133040.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable() end
	-- 设置当前连锁的离开墓地操作信息（对象为本卡自身，数量为1）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ③效果处理函数：确认本卡仍与本效果有联系后，将墓地的本卡盖放到自己场上
function c44133040.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将墓地的本卡盖放到控制者的魔法与陷阱区域
		Duel.SSet(tp,c)
	end
end
