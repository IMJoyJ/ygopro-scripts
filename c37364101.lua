--ストイック・チャレンジ
-- 效果：
-- 持有超量素材的超量怪兽才能装备。装备怪兽的攻击力上升自己场上的超量素材数量×600的数值，和对方怪兽的战斗给与对方基本分的战斗伤害变成2倍。此外，装备怪兽不能把效果发动。这张卡在对方的结束阶段时送去墓地。这张卡从场上离开时，装备怪兽破坏。「克己挑战」在自己场上只能有1张表侧表示存在。
function c37364101.initial_effect(c)
	c:SetUniqueOnField(1,0,37364101)
	-- 持有超量素材的超量怪兽才能装备。（卡的发动效果，以场上1只持有超量素材的表侧表示怪兽为对象将这张卡装备给它）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c37364101.target)
	e1:SetOperation(c37364101.operation)
	c:RegisterEffect(e1)
	-- 设定装备限制：只有持有超量素材的怪兽才能装备这张卡。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(c37364101.eqlimit)
	c:RegisterEffect(e2)
	-- 装备怪兽的攻击力上升自己场上的超量素材数量×600的数值。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(c37364101.atkval)
	c:RegisterEffect(e3)
	-- 装备怪兽和对方怪兽的战斗给与对方基本分的战斗伤害变成2倍。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_CHANGE_BATTLE_DAMAGE)
	e4:SetCondition(c37364101.damcon)
	-- 设置战斗伤害变更数值：将给予对方的战斗伤害变为2倍
	e4:SetValue(aux.ChangeBattleDamage(1,DOUBLE_DAMAGE))
	c:RegisterEffect(e4)
	-- 此外，装备怪兽不能把效果发动。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetCode(EFFECT_CANNOT_TRIGGER)
	c:RegisterEffect(e5)
	-- 这张卡在对方的结束阶段时送去墓地。（注：YGO402警告——本效果e6的tgtg已设置CATEGORY_TOGRAVE的OperationInfo且tgop调用Duel.SendtoGrave，但e6漏写了SetCategory(CATEGORY_TOGRAVE)，详见id 27）
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(37364101,0))  --"送去墓地"
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e6:SetCode(EVENT_PHASE+PHASE_END)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCountLimit(1)
	e6:SetCondition(c37364101.tgcon)
	e6:SetTarget(c37364101.tgtg)
	e6:SetOperation(c37364101.tgop)
	c:RegisterEffect(e6)
	-- 这张卡从场上离开时，装备怪兽破坏。
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e7:SetCode(EVENT_LEAVE_FIELD)
	e7:SetOperation(c37364101.desop)
	c:RegisterEffect(e7)
end
-- 装备限制判定函数：检查目标怪兽是否持有至少1个超量素材
function c37364101.eqlimit(e,c)
	return c:GetOverlayCount()>0
end
-- 装备对象筛选函数：表侧表示且持有至少1个超量素材的怪兽
function c37364101.filter(c)
	return c:IsFaceup() and c:GetOverlayCount()>0
end
-- e1的目标处理函数：检查双方怪兽区域是否存在持有超量素材的表侧表示怪兽，选取1只作为对象并登记装备操作信息
function c37364101.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c37364101.filter(chkc) end
	-- 检查双方怪兽区域是否存在至少1只满足条件的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(c37364101.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 设置选择提示信息为“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选取双方怪兽区域1只持有超量素材的表侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,c37364101.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记操作信息：将这张卡装备给目标怪兽
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- e1的效果处理函数：确认这张卡与目标怪兽均仍与效果有联系且目标为表侧表示时，执行装备操作
function c37364101.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为装备卡装备给目标怪兽
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 攻击力增益数值计算函数：自己场上所有超量素材总数乘以600
function c37364101.atkval(e,c)
	-- 返回自己场上的超量素材数量×600作为攻击力提升值
	return Duel.GetOverlayCount(e:GetHandlerPlayer(),1,0)*600
end
-- 战斗伤害加倍的适用条件：确认装备怪兽正在与对方怪兽进行战斗（存在战斗对象）
function c37364101.damcon(e)
	return e:GetHandler():GetEquipTarget():GetBattleTarget()~=nil
end
-- e6的发动条件：当前回合玩家为对方
function c37364101.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是这张卡的控制者
	return Duel.GetTurnPlayer()~=tp
end
-- e6的目标处理函数：确认必发并登记将这张卡送去墓地的操作信息
function c37364101.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：将这张卡1张送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,e:GetHandler(),1,0,0)
end
-- e6的效果处理函数：确认这张卡仍与效果保持联系时，将其以效果送去墓地
function c37364101.tgop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡以效果送去墓地（真实脚本缺陷/元数据遗漏，YGO402：e6为必发且唯一效果就是将自身送去墓地，tgtg第81行已明确设置CATEGORY_TOGRAVE的OperationInfo，但e6定义处漏写了e6:SetCategory(CATEGORY_TOGRAVE)，会导致依赖effect:GetCategory()判定送墓效果的交互无法正确识别。正确写法：在e6注册处补上e6:SetCategory(CATEGORY_TOGRAVE)）
		Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT)
	end
end
-- e7的效果处理函数：这张卡离场时，若先前装备的怪兽仍在怪兽区域则将其破坏
function c37364101.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	if tc and tc:IsLocation(LOCATION_MZONE) then
		-- 用效果破坏先前装备的那只怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
