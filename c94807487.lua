--ホープ剣スラッシュ
-- 效果：
-- 「希望皇 霍普」怪兽才能装备。
-- ①：装备怪兽不会被效果破坏。
-- ②：只要这张卡在魔法与陷阱区域存在，每次怪兽的攻击无效，给这张卡放置1个希望剑指示物。装备怪兽的攻击力上升这张卡的希望剑指示物数量×500。
-- ③：自己场上的装备怪兽把超量素材取除来让效果发动的场合，这张卡可以当作取除的超量素材中的1个使用。
function c94807487.initial_effect(c)
	c:EnableCounterPermit(0x31)
	-- 「希望皇 霍普」怪兽才能装备。（注册装备魔法卡的发动效果e1，取场上1只表侧表示「希望皇 霍普」怪兽为对象并装备）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c94807487.target)
	e1:SetOperation(c94807487.operation)
	c:RegisterEffect(e1)
	-- ①：装备怪兽不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 装备对象限制：只允许装备给「希望皇 霍普」(0x107f)怪兽（不可被无效）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetValue(c94807487.eqlimit)
	c:RegisterEffect(e3)
	-- ②：只要这张卡在魔法与陷阱区域存在，每次怪兽的攻击无效，给这张卡放置1个希望剑指示物。（注册为不入连锁的诱发永续效果e4）
	local e4=Effect.CreateEffect(c)
	-- 【规范提示 / YGO402（非功能缺陷）】e4是EFFECT_TYPE_CONTINUOUS（不入连锁），SetCategory仅用于入连锁效果；此处e4:SetCategory(CATEGORY_COUNTER)属于冗余写法，不影响放置希望剑指示物的正常处理，可移除。
	e4:SetCategory(CATEGORY_COUNTER)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_ATTACK_DISABLED)
	e4:SetRange(LOCATION_SZONE)
	e4:SetOperation(c94807487.regop)
	c:RegisterEffect(e4)
	-- 装备怪兽的攻击力上升这张卡的希望剑指示物数量×500。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetCode(EFFECT_UPDATE_ATTACK)
	e5:SetValue(c94807487.value)
	c:RegisterEffect(e5)
	-- ③：自己场上的装备怪兽把超量素材取除来让效果发动的场合，这张卡可以当作取除的超量素材中的1个使用。（另注：脚本注释显示aux.Stringid(94807487,0)文本为"放置1个希望剑指示物"，疑似与③效果描述不符）
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(94807487,0))  --"放置1个希望剑指示物"
	e6:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e6:SetCode(EFFECT_OVERLAY_REMOVE_REPLACE)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCondition(c94807487.rcon)
	e6:SetOperation(c94807487.rop)
	c:RegisterEffect(e6)
end
c94807487.mentioned_counter={
	[0x31]=true,
}
-- 定义装备对象限制函数：仅允许「希望皇 霍普」(0x107f)字段的怪兽成为这张卡的装备对象。
function c94807487.eqlimit(e,c)
	return c:IsSetCard(0x107f)
end
-- 定义发动对象的过滤函数：要求是表侧表示的「希望皇 霍普」(0x107f)怪兽。
function c94807487.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x107f)
end
-- 定义装备魔法卡发动时的目标函数：选择双方场上1只表侧表示的「希望皇 霍普」怪兽作为对象，并登记装备操作信息。
function c94807487.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c94807487.filter(chkc) end
	-- 检查双方怪兽区域是否存在至少1只表侧表示的「希望皇 霍普」怪兽可作为装备对象。
	if chk==0 then return Duel.IsExistingTarget(c94807487.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家tp发送选择装备对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家tp从双方怪兽区域选择1只表侧表示的「希望皇 霍普」怪兽作为当前连锁对象。
	Duel.SelectTarget(tp,c94807487.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记当前连锁的装备操作信息（对象为这张卡自身）。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 定义装备魔法卡的处理函数：若这张卡和目标怪兽仍与效果有联系且目标为表侧表示，则将这张卡装备给目标怪兽。
function c94807487.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为装备卡装备给目标怪兽tc。
		Duel.Equip(tp,c,tc)
	end
end
-- 定义e4的处理函数：给这张卡自身放置1个希望剑指示物(0x31)。
function c94807487.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():AddCounter(0x31,1)
end
-- 定义e5的攻击力增益计算函数：返回这张卡当前希望剑指示物(0x31)数量×500。
function c94807487.value(e,c)
	return e:GetHandler():GetCounter(0x31)*500
end
-- 定义e6的替代取除条件函数：当自己装备怪兽以Cost原因取除超量素材、且其余超量素材足够支付剩余数量(ev-1)时允许使用这张卡代替其中1个。
function c94807487.rcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_COST)~=0 and re:GetHandler():IsType(TYPE_XYZ)
		and ep==e:GetOwnerPlayer() and e:GetHandler():GetEquipTarget()==re:GetHandler() and re:GetHandler():GetOverlayCount()>=ev-1
end
-- 定义e6的替代取除操作函数：以Cost原因将这张卡送去墓地作为1个超量素材的替代。
function c94807487.rop(e,tp,eg,ep,ev,re,r,rp)
	-- 以Cost原因把这张卡送去墓地，并返回实际送墓数量给引擎完成替代结算。
	return Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
