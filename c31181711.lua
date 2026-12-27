--超重武者装留グレート・ウォール
-- 效果：
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作守备力上升1200的装备卡使用给那只自己怪兽装备。
-- ②：用这张卡的效果把这张卡装备的怪兽被选择作为攻击对象时，把装备的这张卡送去墓地才能发动。那次攻击无效，装备怪兽的守备力变成0。
function c31181711.initial_effect(c)
	-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作守备力上升1200的装备卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(31181711,0))  --"装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c31181711.eqtg)
	e1:SetOperation(c31181711.eqop)
	c:RegisterEffect(e1)
end
-- 定义①效果的对象筛选函数：筛选表侧表示且卡名含有「超重武者」(0x9a)的怪兽。
function c31181711.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- 定义①效果的对象校验与目标设置函数。
function c31181711.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验分支缺少自身排除（chkc~=e:GetHandler()），与第22/24行Duel.IsExistingTarget/SelectTarget排除自身不一致。当本卡在怪兽区发动①效果时，若对方连锁暗迁士等转移对象的效果，本卡自身满足表侧「超重武者」条件，可能被错误判定为合法的转移对象。正确写法应补充chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c31181711.filter(chkc) end
	-- 检查自己魔法与陷阱区域是否有可用的空格以供装备。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区是否存在除本卡外至少1只表侧表示且可成为对象的「超重武者」怪兽。
		and Duel.IsExistingTarget(c31181711.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动玩家发送选择要装备的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动玩家从自己怪兽区选择1只除本卡外的「超重武者」怪兽作为装备对象。
	Duel.SelectTarget(tp,c31181711.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 定义①效果的结算处理函数：将本卡当作装备卡装备给对象怪兽，并赋予装备限制、守备力提升1200及被攻击时的②效果。
function c31181711.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取发动时指定的目标怪兽。
	local tc=Duel.GetFirstTarget()
	-- 若魔陷区无空位、目标控制者变为对方、变为里侧表示或失去关联，则无法完成装备。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 将本卡以效果送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为装备卡装备给目标怪兽。
	Duel.Equip(tp,c,tc)
	-- 设置装备限制效果（不会被无效），限定仅能装备给「超重武者」怪兽。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c31181711.eqlimit)
	c:RegisterEffect(e1)
	-- 给予装备怪兽守备力上升1200的装备效果。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e2:SetValue(1200)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
	-- ②：用这张卡的效果把这张卡装备的怪兽被选择作为攻击对象时，把装备的这张卡送去墓地才能发动。那次攻击无效，装备怪兽的守备力变成0。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BE_BATTLE_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c31181711.btcon)
	e3:SetCost(c31181711.btcost)
	e3:SetOperation(c31181711.btop)
	e3:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e3)
end
-- 定义装备对象限制函数：返回目标怪兽是否为「超重武者」(0x9a)卡。
function c31181711.eqlimit(e,c)
	return c:IsSetCard(0x9a)
end
-- 定义②效果的发动条件函数：检查被选择为攻击对象的怪兽是否为本卡当前的装备怪兽。
function c31181711.btcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- 定义②效果的发动代价函数：检查本卡能否作为代价送去墓地，记录装备怪兽引用后将本卡送去墓地。
function c31181711.btcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	e:SetLabelObject(e:GetHandler():GetEquipTarget())
	-- 将处于装备状态的本卡作为发动代价送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 定义②效果的结算处理函数：无效该次攻击，并将原装备怪兽的守备力变为0。
function c31181711.btop(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetLabelObject()
	-- 尝试无效此次攻击，且确认先前记录的原装备怪兽仍处于表侧表示。
	if Duel.NegateAttack() and ec:IsFaceup() then
		-- 给予原装备怪兽一个将守备力变为0的单卡效果（标准重置）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_DEFENSE_FINAL)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e1)
	end
end
