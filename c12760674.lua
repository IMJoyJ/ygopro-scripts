--モルトシュラーク
-- 效果：
-- 自己场上的通常召唤的怪兽才能装备。
-- ①：装备怪兽不受特殊召唤的对方场上的怪兽发动的效果影响。
-- ②：装备怪兽和特殊召唤的对方怪兽进行战斗的伤害计算时发动。那只对方怪兽的攻击力·守备力只在那次伤害计算时下降装备怪兽的原本攻击力数值。
function c12760674.initial_effect(c)
	-- 发动效果（e1）：自己场上的通常召唤的怪兽才能装备。取自己场上1只表侧表示的通常召唤的怪兽为对象，发动时将这张卡装备给那只怪兽。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c12760674.target)
	e1:SetOperation(c12760674.operation)
	c:RegisterEffect(e1)
	-- 装备限制（e2）：自己场上的通常召唤的怪兽才能装备。通过 EFFECT_EQUIP_LIMIT 限定只能装备给控制者场上通常召唤的怪兽，且该效果不会被无效。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetValue(c12760674.eqlimit)
	c:RegisterEffect(e2)
	-- ①：装备怪兽不受特殊召唤的对方场上的怪兽发动的效果影响。通过 EFFECT_TYPE_EQUIP 赋予装备怪兽 EFFECT_IMMUNE_EFFECT，免疫对方在怪兽区发动的、由特殊召唤的怪兽产生的效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetValue(c12760674.efilter)
	c:RegisterEffect(e3)
	-- ②：装备怪兽和特殊召唤的对方怪兽进行战斗的伤害计算时发动。那只对方怪兽的攻击力·守备力只在那次伤害计算时下降装备怪兽的原本攻击力数值。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c12760674.atkcon)
	e4:SetOperation(c12760674.atkop)
	c:RegisterEffect(e4)
end
-- 装备限制判定函数：返回目标怪兽 c 的控制者是否为本卡控制者（e:GetHandlerPlayer()）且属于通常召唤（SUMMON_TYPE_NORMAL）。
function c12760674.eqlimit(e,c)
	return c:IsControler(e:GetHandlerPlayer()) and c:IsSummonType(SUMMON_TYPE_NORMAL)
end
-- 过滤函数：筛选表侧表示且属于通常召唤（SUMMON_TYPE_NORMAL）的怪兽。
function c12760674.filter(c)
	return c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_NORMAL)
end
-- ①发动时的对象处理函数（target）：校验对象合法性并选择自己场上1只符合条件的怪兽作为装备对象，设置 CATEGORY_EQUIP 操作信息。
function c12760674.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c12760674.filter(chkc) end
	-- 检查自己怪兽区是否存在至少1只满足 c12760674.filter 的可取对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(c12760674.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向操作玩家 tp 发送选择装备对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家 tp 从自己怪兽区选择1只满足 c12760674.filter 的怪兽并设为本次连锁的对象。
	Duel.SelectTarget(tp,c12760674.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置本次连锁的操作信息：CATEGORY_EQUIP，对象为本卡自身（e:GetHandler()），数量1。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动时的结算函数（operation）：若本卡和对象怪兽均与本效果保持联系且对象仍为表侧表示，则将本卡装备给对象怪兽。
function c12760674.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁的第1个对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将本卡 c 作为玩家 tp 的装备卡装备给对象怪兽 tc。
		Duel.Equip(tp,c,tc)
	end
end
-- 免疫过滤函数：判定对方（OwnerPlayer 不同）在怪兽区（LOCATION_MZONE）发动（IsActivated）的、且效果源怪兽是通过特殊召唤（SUMMON_TYPE_SPECIAL）出场的怪兽效果。
function c12760674.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:GetActivateLocation()==LOCATION_MZONE
		and te:IsActivated() and te:GetHandler():IsSummonType(SUMMON_TYPE_SPECIAL)
end
-- ②效果的发动条件函数：获取装备怪兽 ec，确认其参与了本次战斗（攻击者或被攻击者），且战斗对象 tc 为表侧表示的特殊召唤怪兽。
function c12760674.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 若装备怪兽 ec 既不是本次战斗的攻击怪兽也不是攻击对象怪兽，则返回 false。
	if ec~=Duel.GetAttacker() and ec~=Duel.GetAttackTarget() then return false end
	local tc=ec:GetBattleTarget()
	return tc and tc:IsFaceup() and tc:IsSummonType(SUMMON_TYPE_SPECIAL)
end
-- ②效果的结算函数：获取装备怪兽 ec 和其战斗对象 tc，在双方表侧表示时令对方怪兽 tc 的攻击力·守备力在本次伤害计算时下降 ec 的原本攻击力（下限取 0）。
function c12760674.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	-- 【真实脚本缺陷·YGO330】此处未对 ec 判空就直接调用 ec:GetBattleTarget()，而第69行却又写了 if ec and tc 判空（说明作者本身认为 ec 可能为 nil）。若结算时 c:GetEquipTarget() 返回 nil（例如装备对象离场或本卡失去装备状态），此行将直接触发 Lua 运行时崩溃（attempt to index a nil value 'ec'）；应将 if not ec then return end 判空前置到此行之前。
	local tc=ec:GetBattleTarget()
	if ec and tc and ec:IsFaceup() and tc:IsFaceup() then
		local val=math.max(ec:GetBaseAttack(),0)
		-- 创建并注册下降攻击力的单卡效果（随后 Clone 改为 EFFECT_UPDATE_DEFENSE）：在本次伤害计算结束时（RESET_PHASE+PHASE_DAMAGE_CAL）重置。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-val)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE_CAL)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
	end
end
