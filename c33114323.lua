--メタルシルバー・アーマー
-- 效果：
-- ①：只要装备怪兽在自己场上存在，对方不能把装备怪兽以外的双方的场上·墓地·除外状态的怪兽作为效果的对象。
function c33114323.initial_effect(c)
	-- 将此装备魔法卡发动并装备到双方场上1只表侧表示怪兽上
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c33114323.target)
	e1:SetOperation(c33114323.operation)
	c:RegisterEffect(e1)
	-- ①：只要装备怪兽在自己场上存在，对方不能把装备怪兽以外的双方的场上·墓地·除外状态的怪兽作为效果的对象。【脚本缺陷：e2 缺少 EFFECT_FLAG_IGNORE_IMMUNE，全抗怪兽会被跳过而无法适用此取对象限制】
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 设置 e2 的效果属性：含 EFFECT_FLAG_SET_AVAILABLE 以便同样保护里侧表示的卡。【真实脚本缺陷 / YGO317：缺少 EFFECT_FLAG_IGNORE_IMMUNE；ocgcore 的 card::is_capable_be_effect_target 通过 filter_effect 收集 EFFECT_CANNOT_BE_EFFECT_TARGET，而 card::is_affect_by_effect 在未带 EFFECT_FLAG_IGNORE_IMMUNE 时会调用 is_immuned(this) 检查抗性，导致不受魔法效果影响的全抗怪兽无法适用本卡对对方的取对象限制，对方仍可将其选为对象。应改为 e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_IMMUNE)】
	e2:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0x34,0x34)
	e2:SetCondition(c33114323.effcon)
	e2:SetTarget(c33114323.efftg)
	-- 设置取对象抗性的值函数为 aux.tgoval，仅禁止对方玩家将符合条件的怪兽作为效果的对象（自己仍可取对象）
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	-- 设置装备对象限制：允许装备给任何表侧表示怪兽
	local e3=Effect.CreateEffect(c)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 发动检测与取对象函数：检查并从双方场上选择1只表侧表示怪兽作为装备对象
function c33114323.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查双方场上是否存在至少1只表侧表示且能成为效果对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向控制者提示“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从双方场上选择1只表侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：预定将本卡自身作为装备卡进行装备
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动处理函数：若本卡与对象怪兽仍关联效果且对象怪兽为表侧表示，则执行装备
function c33114323.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将本卡装备到对象怪兽 tc 上
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ①效果的适用条件函数：仅当装备怪兽存在且与本卡控制者相同时（即装备怪兽在自己场上存在时）适用
function c33114323.effcon(e)
	local c=e:GetHandler()
	local tc=c:GetEquipTarget()
	return tc and c:GetControler()==tc:GetControler()
end
-- ①效果的影响对象过滤函数：排除装备怪兽本身，限定为怪兽卡，且处于表侧表示或非除外区（即双方的场上表侧/里侧怪兽、墓地怪兽以及表侧表示的除外怪兽）
function c33114323.efftg(e,c)
	return c~=e:GetHandler():GetEquipTarget() and c:IsType(TYPE_MONSTER) and (c:IsFaceup() or not c:IsLocation(LOCATION_REMOVED))
end
