--氷水艇キングフィッシャー
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：以自己场上1只水属性怪兽为对象才能发动。从自己的手卡·场上把这张卡当作装备卡使用给那只怪兽装备。
-- ②：有这张卡装备的「冰水」怪兽可以用守备表示的状态作出攻击。那个场合，装备怪兽用守备力当作攻击力使用进行伤害计算。
-- ③：以持有装备怪兽的守备力以下的攻击力的对方场上1只怪兽为对象才能发动。这张卡特殊召唤，作为对象的怪兽回到手卡。
function c66749546.initial_effect(c)
	-- ①：以自己场上1只水属性怪兽为对象才能发动。从自己的手卡·场上把这张卡当作装备卡使用给那只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(66749546,0))
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c66749546.eqtg)
	e1:SetOperation(c66749546.eqop)
	c:RegisterEffect(e1)
	-- ②：有这张卡装备的「冰水」怪兽可以用守备表示的状态作出攻击。那个场合，装备怪兽用守备力当作攻击力使用进行伤害计算。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_DEFENSE_ATTACK)
	e2:SetCondition(c66749546.dacon)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- ③：以持有装备怪兽的守备力以下的攻击力的对方场上1只怪兽为对象才能发动。这张卡特殊召唤，作为对象的怪兽回到手卡。（脚本缺陷：e3声明了EFFECT_FLAG_CARD_TARGET，但其目标函数c66749546.sptg缺少chkc参数与对象转移校验，见第73行说明）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1,66749546)
	e3:SetTarget(c66749546.sptg)
	e3:SetOperation(c66749546.spop)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选表侧表示的水属性怪兽
function c66749546.filter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER)
end
-- ①效果的目标函数：校验魔法与陷阱区域有空位、自身满足场上唯一性且存在除自身以外的自己场上表侧表示水属性怪兽，并支持chkc对象转移校验
function c66749546.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c66749546.filter(chkc) and chkc~=c end
	-- 检查自己魔法与陷阱区域是否有可用空位（大于0）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		and e:GetHandler():CheckUniqueOnField(tp)
		-- 检查自己怪兽区域是否存在至少1只除自身以外满足filter条件且可成为对象的怪兽
		and Duel.IsExistingTarget(c66749546.filter,tp,LOCATION_MZONE,0,1,c) end
	-- 向操作者tp发送选择提示“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让操作者tp在自己怪兽区域选择1只除自身以外的表侧表示水属性怪兽作为对象
	Duel.SelectTarget(tp,c66749546.filter,tp,LOCATION_MZONE,0,1,1,c)
end
-- ①效果的处理函数：确认自身及对象状态合法后，将这张卡当作装备卡装备给对象怪兽，否则送去墓地
function c66749546.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取本次连锁指定的装备对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 检查魔法与陷阱区无空位、对象已转移控制权或变为里侧表示、对象与效果失去联系，或自身不满足场上唯一性
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) or not c:CheckUniqueOnField(tp) then
		-- 条件不满足时，将这张卡用效果送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡作为操作者tp的装备卡装备给对象怪兽tc，若装备失败则结束处理
	if not Duel.Equip(tp,c,tc) then return end
	-- 注册装备限制效果：限定这张卡只能装备给刚才选中的那只怪兽（tc），且该限制不会被无效
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c66749546.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
end
-- 装备限制判定函数：仅当装备对象c等于LabelObject中记录的怪兽时返回true
function c66749546.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- ②效果的适用条件：检查当前装备怪兽是否为「冰水」怪兽（字段0x16c）
function c66749546.dacon(e,ctp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetEquipTarget():IsSetCard(0x16c)
end
-- ③效果的过滤函数：筛选表侧表示、攻击力在def以下且可以返回手卡的怪兽
function c66749546.spfilter(c,def)
	return c:IsFaceup() and c:IsAttackBelow(def) and c:IsAbleToHand()
end
-- 【真实脚本缺陷 / YGO304】③效果Target函数缺少chkc参数与if chkc then ... end对象转移校验。e3带有EFFECT_FLAG_CARD_TARGET并调用Duel.SelectTarget，当发生对象转移或engine以chkc!=nil回调校验时，函数会误入chk==0分支，仅判定场上是否存在任意合法目标而不校验目标chkc本身（可能导致转移到对方不合法怪兽或己方/里侧怪兽）。应补充chkc参数及校验：if chkc then return ec and ec:IsDefenseAbove(0) and chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c66749546.spfilter(chkc,ec:GetDefense()) end
function c66749546.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	if chk==0 then return ec and ec:IsDefenseAbove(0)
		-- 检查自己怪兽区域是否有空位，且这张卡可以被特殊召唤
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查对方怪兽区域是否存在至少1只可成为对象、攻击力在装备怪兽守备力以下且能返回手卡的表侧表示怪兽
		and Duel.IsExistingTarget(c66749546.spfilter,tp,0,LOCATION_MZONE,1,nil,ec:GetDefense()) end
	-- 向操作者tp发送选择提示“请选择要返回手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让操作者tp在对方怪兽区域选择1只攻击力在装备怪兽守备力以下的表侧表示怪兽作为对象
	local g=Duel.SelectTarget(tp,c66749546.spfilter,tp,0,LOCATION_MZONE,1,1,nil,ec:GetDefense())
	-- 设置操作信息：将这张卡特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	-- 设置操作信息：将对象怪兽g返回手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ③效果的处理函数：若这张卡仍与效果有关联，则先将其特殊召唤到自己场上，成功后若对象怪兽仍有关联则将其返回手卡
function c66749546.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 获取本次连锁指定为对象的对方怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 以表侧表示特殊召唤这张卡到自己场上，若特殊召唤成功且对象怪兽tc仍与效果有关联则继续处理
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 and tc:IsRelateToEffect(e) then
		-- 将作为对象的怪兽tc用效果返回持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
