--焔聖騎士－オリヴィエ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从手卡以及自己场上的表侧表示的卡之中把1只战士族·炎属性怪兽或者1张装备魔法卡送去墓地才能发动。这张卡从手卡作为1星怪兽特殊召唤。
-- ②：这张卡在墓地存在的场合，以自己场上1只战士族怪兽为对象才能发动。这张卡当作装备卡使用给那只自己怪兽装备。
-- ③：这张卡的装备怪兽不会成为对方的效果的对象。
function c58346901.initial_effect(c)
	-- ①：从手卡以及自己场上的表侧表示的卡之中把1只战士族·炎属性怪兽或者1张装备魔法卡送去墓地才能发动。这张卡从手卡作为1星怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,58346901)
	e1:SetCost(c58346901.cost)
	e1:SetTarget(c58346901.target)
	e1:SetOperation(c58346901.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，以自己场上1只战士族怪兽为对象才能发动。这张卡当作装备卡使用给那只自己怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,58346902)
	e2:SetTarget(c58346901.eqtg)
	e2:SetOperation(c58346901.eqop)
	c:RegisterEffect(e2)
	-- ③：这张卡的装备怪兽不会成为对方的效果的对象。（缺陷：第28行e3缺少EFFECT_FLAG_IGNORE_IMMUNE）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	-- 【真实缺陷/YGO317】装备类取对象抗性效果e3（EFFECT_CANNOT_BE_EFFECT_TARGET）缺少EFFECT_FLAG_IGNORE_IMMUNE；在ocgcore（card.cpp:3644）中，若装备怪兽本身处于不受其他卡效果影响的全抗状态，没有该标志的装备效果无法正常对其适用，导致对方仍能将该全抗怪兽选为效果对象，应补充e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	-- 指定取对象抗性仅针对对方玩家的效果（aux.tgoval）
	e3:SetValue(aux.tgoval)
	c:RegisterEffect(e3)
end
-- 代价过滤函数：筛选手卡或自己场上表侧表示的战士族·炎属性怪兽或装备魔法卡，且送墓后需保证自己怪兽区有空位
function c58346901.cfilter(c,tp)
	return (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
		and (c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_FIRE)
			or (c:GetType()&(TYPE_EQUIP+TYPE_SPELL))==TYPE_EQUIP+TYPE_SPELL)
		-- 确认卡片可作为代价送去墓地，且假设该卡离场后自己怪兽区空位大于0
		and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
-- ①效果发动代价函数：从手卡与自己场上选择1张符合条件的卡（不包括自身）作为代价送去墓地
function c58346901.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：确认手卡或自己场上存在除自身外至少1张符合代价条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c58346901.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,e:GetHandler(),tp) end
	-- 向自己玩家发送「请选择要送去墓地的卡」的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从手卡与自己场上选择1张符合条件的卡（排除这张卡自身）
	local g=Duel.SelectMatchingCard(tp,c58346901.cfilter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,e:GetHandler(),tp)
	-- 将选中的卡作为代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①效果目标函数：确认这张卡自身可被特殊召唤，并登记特殊召唤操作信息
function c58346901.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，预计特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：从手卡特殊召唤自身，成功后将自身等级变为1星
function c58346901.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡从手卡以表侧表示特殊召唤到自己场上
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 作为1星怪兽特殊召唤（赋予单卡EFFECT_CHANGE_LEVEL=1）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- 装备对象过滤函数：筛选自己场上表侧表示的战士族怪兽
function c58346901.eqfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR)
end
-- ②效果目标函数：确认自己魔陷区有空位且场上存在表侧战士族怪兽，选择1只为对象
function c58346901.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c58346901.eqfilter(chkc) end
	-- 发动检测：确认自己魔法与陷阱区域至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动检测：确认自己怪兽区至少存在1只表侧表示的战士族怪兽可作为对象
		and Duel.IsExistingTarget(c58346901.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送「请选择要装备的卡」的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己怪兽区选择1只表侧表示的战士族怪兽设为连锁对象
	Duel.SelectTarget(tp,c58346901.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记CATEGORY_EQUIP操作信息，表示将这张卡自身作为装备卡装备
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
	-- 登记CATEGORY_LEAVE_GRAVE操作信息，标记本效果涉及从墓地移动自身（用于王家长眠之谷等检测）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ②效果处理函数：将墓地的这张卡当作装备卡装备给对象怪兽，并绑定装备限制
function c58346901.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的自己场上战士族怪兽对象
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsControler(tp) and tc:IsRelateToEffect(e) then
		-- 将这张卡作为装备卡装备给对象怪兽tc，若装备失败则中止后续处理
		if not Duel.Equip(tp,c,tc) then return end
		-- 给装备化后的这张卡绑定EFFECT_EQUIP_LIMIT，限定仅能装备于对象怪兽tc
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetLabelObject(tc)
		e1:SetValue(c58346901.eqlimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- 装备限制回调函数：仅允许装备在LabelObject记录的那只怪兽上
function c58346901.eqlimit(e,c)
	return c==e:GetLabelObject()
end
