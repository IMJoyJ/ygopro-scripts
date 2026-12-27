--再臨の帝王
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己墓地1只攻击力2400/守备力1000的怪兽或者攻击力2800/守备力1000的怪兽为对象才能把这张卡发动。那只怪兽效果无效守备表示特殊召唤，把这张卡装备。这张卡从场上离开时那只怪兽破坏。
-- ②：怪兽上级召唤的场合，装备怪兽可以作为2只的数量解放。
function c98552723.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己墓地1只攻击力2400/守备力1000的怪兽或者攻击力2800/守备力1000的怪兽为对象才能把这张卡发动。那只怪兽效果无效守备表示特殊召唤，把这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,98552723+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c98552723.target)
	e1:SetOperation(c98552723.operation)
	c:RegisterEffect(e1)
	-- 这张卡从场上离开时那只怪兽破坏（离场前记录自身是否处于无效状态，且该检测效果不会被无效）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_LEAVE_FIELD_P)
	e2:SetOperation(c98552723.checkop)
	c:RegisterEffect(e2)
	-- 这张卡从场上离开时那只怪兽破坏（离场时若此前未被无效，则破坏所装备的目标怪兽）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetOperation(c98552723.desop)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
	-- ②：怪兽上级召唤的场合，装备怪兽可以作为2只的数量解放。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_DOUBLE_TRIBUTE)
	e4:SetValue(c98552723.condition)
	c:RegisterEffect(e4)
end
-- 定义特殊召唤对象过滤函数，筛选攻击力2400或2800且守备力1000并可特殊召唤的怪兽
function c98552723.spfilter(c,e,tp)
	-- 【真实缺陷/YGO311】spfilter 调用 c:IsCanBeSpecialSummoned(e,0,tp,false,false) 省略了第6参数 sumpos（默认 POS_FACEUP），但关联的 operation 仅以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤；在存在表示形式封锁、禁止守备表示特召或仅限攻击表示特召的效果下会误判能否发动/选择对象，应补传 POS_FACEUP_DEFENSE。
	return c:IsAttack(2400,2800) and c:IsDefense(1000) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义发动目标检查函数，验证墓地对象合法性与自己怪兽区空位
function c98552723.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c98552723.spfilter(chkc,e,tp) end
	-- 发动检查：确认自己怪兽区域至少有1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动检查：确认自己墓地存在至少1只满足 spfilter 且可成为对象的怪兽
		and Duel.IsExistingTarget(c98552723.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向己方玩家发送选择提示信息“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只满足 spfilter 的怪兽作为连锁对象
	local g=Duel.SelectTarget(tp,c98552723.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记操作信息：特殊召唤所选的1只墓地怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	-- 登记操作信息：将这张卡自身作为装备卡装备
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 定义装备对象限制函数，仅允许装备给该效果的 Owner（即特召出的目标怪兽）
function c98552723.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 定义效果处理函数，将目标怪兽效果无效守备表示特殊召唤并把这张卡装备给它
function c98552723.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的墓地目标怪兽
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
		-- 先分步以表侧守备表示特殊召唤目标怪兽，失败则中止后续处理
		if not Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then return end
		-- 将这张卡作为自己的装备卡装备给刚刚特殊召唤的怪兽
		Duel.Equip(tp,c,tc)
		-- 把这张卡装备（注册不可被无效的 EFFECT_EQUIP_LIMIT 限制其只能装备给目标怪兽）
		local e1=Effect.CreateEffect(tc)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c98552723.eqlimit)
		c:RegisterEffect(e1)
		-- 那只怪兽效果无效（赋予目标怪兽 EFFECT_DISABLE 与克隆后附带 RESET_TURN_SET 的 EFFECT_DISABLE_EFFECT，使其效果持续无效）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		local e3=e2:Clone()
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetValue(RESET_TURN_SET)
		tc:RegisterEffect(e3)
		-- 完成分步特殊召唤流程，触发特殊召唤相关时点与事件
		Duel.SpecialSummonComplete()
	end
end
-- 离场前检测函数：记录这张卡离场前是否已被无效化，存入 label 供后续 desop 判断
function c98552723.checkop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsDisabled() then
		e:SetLabel(1)
	else e:SetLabel(0) end
end
-- 离场时破坏处理函数：若这张卡离场前未被无效，则取得所装备的怪兽并在场上时将其破坏
function c98552723.desop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabelObject():GetLabel()~=0 then return end
	local tc=e:GetHandler():GetFirstCardTarget()
	if tc and tc:IsLocation(LOCATION_MZONE) then
		-- 以效果破坏原装备的目标怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- 定义二重祭品适用条件函数，对任意怪兽的上级召唤均生效
function c98552723.condition(e,c)
	return c:IsType(TYPE_MONSTER)
end
