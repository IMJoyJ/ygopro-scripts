--ガーディアンの力
-- 效果：
-- ①：装备怪兽进行战斗的攻击宣言时发动。给这张卡放置1个魔力指示物。
-- ②：装备怪兽的攻击力·守备力上升这张卡的魔力指示物数量×500。
-- ③：装备怪兽被战斗·效果破坏的场合，可以作为代替把自己场上1个魔力指示物取除。
function c1118137.initial_effect(c)
	c:EnableCounterPermit(0x1)
	-- 装备魔法发动的标准取对象装备效果：选择场上1只表侧表示怪兽作为对象并将自身装备
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c1118137.target)
	e1:SetOperation(c1118137.operation)
	c:RegisterEffect(e1)
	-- ①：装备怪兽进行战斗的攻击宣言时发动。给这张卡放置1个魔力指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1118137,0))
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c1118137.ctcon)
	e2:SetTarget(c1118137.cttg)
	e2:SetOperation(c1118137.ctop)
	c:RegisterEffect(e2)
	-- ②：装备怪兽的攻击力上升这张卡的魔力指示物数量×500。（注：e4克隆本效果使守备力同样上升）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(c1118137.atkval)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)
	-- ③：装备怪兽被战斗·效果破坏的场合，可以作为代替把自己场上1个魔力指示物取除。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_EQUIP)
	e5:SetCode(EFFECT_DESTROY_REPLACE)
	e5:SetTarget(c1118137.desreptg)
	e5:SetOperation(c1118137.desrepop)
	c:RegisterEffect(e5)
	-- 设定装备对象限制为任意表侧表示怪兽（Value为1），且该限制不能被无效
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e6:SetCode(EFFECT_EQUIP_LIMIT)
	e6:SetValue(1)
	c:RegisterEffect(e6)
end
c1118137.mentioned_counter={
	[0x1]=true,
}
-- 发动时的取对象校验及设置：选择场上1只表侧表示怪兽并声明装备操作信息
function c1118137.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动时检查双方怪兽区域是否存在至少1只表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家提示“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 取对象选择双方怪兽区域的1只表侧表示怪兽
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置连锁操作信息：预计装备这张卡本身
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备效果处理函数：确认自身与对象均与效果保持联系且对象仍表侧表示时执行装备
function c1118137.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时取对象的目标怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为装备卡装备给目标怪兽
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ①效果的发动条件：判断攻击怪兽或被攻击怪兽是否为装备怪兽
function c1118137.ctcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetEquipTarget()
	-- 检查攻击者或攻击目标是否等于装备对象tc（【诊断核查/YGO330】tc来自GetEquipTarget()未判空；若tc为nil且发生直接攻击导致GetAttackTarget()也为nil，Lua中nil==nil会误判为true。但本卡为纯装备魔法，无对象时会按规则破坏送墓，常规OCG中暂无可触发场景，属防御性修正，规范写法为return tc and (Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc)）
	return Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc
end
-- ①效果的target函数：必发效果始终返回true并声明放置指示物的操作信息
function c1118137.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：预计放置1个魔力指示物(0x1)
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x1)
end
-- ①效果处理函数：若自身仍与效果有联系，则给这张卡放置1个魔力指示物(0x1)
function c1118137.ctop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		e:GetHandler():AddCounter(0x1,1)
	end
end
-- ②效果的数值计算函数：返回这张卡上魔力指示物(0x1)的数量×500
function c1118137.atkval(e,c)
	return e:GetHandler():GetCounter(0x1)*500
end
-- ③效果的替代破坏检查函数：chk==0时确认装备怪兽因战斗或效果即将被破坏（且非替代原因），以及自己场上存在可取除的魔力指示物
function c1118137.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tg=c:GetEquipTarget()
	if chk==0 then return tg and tg:IsReason(REASON_BATTLE+REASON_EFFECT) and not tg:IsReason(REASON_REPLACE)
		-- 检查自己场上是否存在至少1个可因效果取除的魔力指示物(0x1)
		and Duel.IsCanRemoveCounter(tp,1,0,0x1,1,REASON_EFFECT) end
	-- 弹出提示让玩家选择是否适用这张卡的破坏替代效果（96为替代破坏默认提示）
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- ③效果的替代破坏执行函数：从自己场上取除1个魔力指示物
function c1118137.desrepop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果替代原因从自己场上取除1个魔力指示物(0x1)
	Duel.RemoveCounter(tp,1,0,0x1,1,REASON_EFFECT+REASON_REPLACE)
end
