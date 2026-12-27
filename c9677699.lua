--ガラスの靴
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：装备怪兽的种族是天使族的场合，装备怪兽的攻击力上升1000。天使族以外的场合，装备怪兽不能攻击，攻击力下降1000。
-- ②：装备怪兽被破坏让这张卡被送去墓地的场合，以自己场上1只「灰姑娘」为对象才能发动。那只自己的「灰姑娘」把这张卡装备。
function c9677699.initial_effect(c)
	-- 装备魔法卡的发动处理：以场上1只表侧表示怪兽为对象并给其装备这张卡
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c9677699.target)
	e1:SetOperation(c9677699.operation)
	c:RegisterEffect(e1)
	-- ①：装备怪兽的种族是天使族的场合，装备怪兽的攻击力上升1000。天使族以外的场合，装备怪兽的攻击力下降1000。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(c9677699.value)
	c:RegisterEffect(e2)
	-- 天使族以外的场合，装备怪兽不能攻击
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_CANNOT_ATTACK)
	e3:SetCondition(c9677699.atcon)
	c:RegisterEffect(e3)
	-- 这个卡名的②的效果1回合只能使用1次。②：装备怪兽被破坏让这张卡被送去墓地的场合，以自己场上1只「灰姑娘」为对象才能发动。那只自己的「灰姑娘」把这张卡装备。【缺陷：e4 漏设 EFFECT_FLAG_CARD_TARGET】
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(9677699,0))
	e4:SetCategory(CATEGORY_EQUIP)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	-- 【严重缺陷 YGO301】效果 e4 漏设 EFFECT_FLAG_CARD_TARGET：卡文②明确记载“以自己场上1只「灰姑娘」为对象才能发动”，且目标函数 c9677699.eqtg 调用了 Duel.IsExistingTarget/SelectTarget 并实现了 chkc 校验，但此处仅设置了 EFFECT_FLAG_DELAY。缺少 EFFECT_FLAG_CARD_TARGET 会导致引擎不将该效果视为取对象效果，从而绕过“不能成为效果对象”的抗性判定并破坏对象转移（如暗迁士）及对象提示逻辑。正确写法应改为 e4:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)。
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCountLimit(1,9677699)
	e4:SetCondition(c9677699.eqcon)
	e4:SetTarget(c9677699.eqtg)
	e4:SetOperation(c9677699.operation)
	c:RegisterEffect(e4)
	-- 装备限制效果：无限制（所有表侧表示怪兽均可装备，且此效果不会被无效）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_EQUIP_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(1)
	c:RegisterEffect(e5)
end
-- 卡发动时的目标函数：校验并选择场上1只表侧表示怪兽作为装备对象，登记自身装备操作信息
function c9677699.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动校验：检查双方怪兽区域是否存在至少1只表侧表示且可成为对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向控制者发送选择提示：“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择双方怪兽区域1只表侧表示怪兽作为装备对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记将这张卡装备的操作信息
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 卡发动与效果②共用的处理函数：若自身和对象均仍与效果关联且对象表侧表示，则将这张卡装备给对象怪兽
function c9677699.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为装备卡装备给目标怪兽
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- 效果①攻击力增减数值计算函数：装备怪兽是天使族时返回+1000，否则返回-1000
function c9677699.value(e,c)
	local ec=e:GetHandler():GetEquipTarget()
	if ec:IsRace(RACE_FAIRY) then
		return 1000
	else
		return -1000
	end
end
-- 效果①不能攻击的适用条件函数：检查存在装备怪兽且其种族不是天使族
function c9677699.atcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and not ec:IsRace(RACE_FAIRY)
end
-- 效果②的发动条件函数：检查这张卡是否因失去装备对象而送去墓地，且原装备怪兽是因破坏而离场
function c9677699.eqcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetPreviousEquipTarget()
	return c:IsReason(REASON_LOST_TARGET) and ec:IsReason(REASON_DESTROY)
end
-- 过滤函数：筛选表侧表示且卡名为「灰姑娘」（78527720）的怪兽
function c9677699.eqfilter(c)
	return c:IsFaceup() and c:IsCode(78527720)
end
-- 效果②的目标函数：检查魔陷区是否有空位以及自己场上是否存在可成为对象的表侧表示「灰姑娘」（注：e4 需配合补上 EFFECT_FLAG_CARD_TARGET）
function c9677699.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c9677699.eqfilter(chkc) end
	-- 发动校验：检查自己魔法与陷阱区域是否存在至少1个可用空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动校验：检查自己怪兽区域是否存在至少1只可成为对象的表侧表示「灰姑娘」
		and Duel.IsExistingTarget(c9677699.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向控制者发送选择提示：“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择自己怪兽区域1只表侧表示「灰姑娘」作为效果对象
	Duel.SelectTarget(tp,c9677699.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记将这张卡装备的操作信息
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
	-- 登记涉及从墓地离开（将墓地的这张卡装备）的操作信息
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
