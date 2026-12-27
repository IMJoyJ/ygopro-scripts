--ラプターズ・アルティメット・メイス
-- 效果：
-- 「急袭猛禽」怪兽才能装备。
-- ①：装备怪兽的攻击力上升1000。
-- ②：装备怪兽被选择作为比装备怪兽攻击力高的怪兽的攻击对象时才能发动。从卡组把1张「升阶魔法」魔法卡加入手卡，那次战斗发生的对自己的战斗伤害变成0。
function c87609391.initial_effect(c)
	-- 「急袭猛禽」怪兽才能装备。注册发动装备魔法的取对象效果
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c87609391.target)
	e1:SetOperation(c87609391.operation)
	c:RegisterEffect(e1)
	-- ①：装备怪兽的攻击力上升1000。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(1000)
	c:RegisterEffect(e2)
	-- 设置装备对象限制（EFFECT_EQUIP_LIMIT）：仅限「急袭猛禽」（0xba）字段怪兽
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetValue(c87609391.eqlimit)
	c:RegisterEffect(e3)
	-- ②：装备怪兽被选择作为比装备怪兽攻击力高的怪兽的攻击对象时才能发动。从卡组把1张「升阶魔法」魔法卡加入手卡
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_BE_BATTLE_TARGET)
	e4:SetCondition(c87609391.thcon)
	e4:SetTarget(c87609391.thtg)
	e4:SetOperation(c87609391.thop)
	c:RegisterEffect(e4)
end
-- 装备限制判断函数：对象怪兽需带有「急袭猛禽」（0xba）字段
function c87609391.eqlimit(e,c)
	return c:IsSetCard(0xba)
end
-- 装备对象过滤函数：表侧表示的「急袭猛禽」（0xba）怪兽
function c87609391.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xba)
end
-- 装备魔法发动的Target函数：校验转移对象并选择双方场上1只「急袭猛禽」怪兽
function c87609391.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c87609391.filter(chkc) end
	-- 检查双方主要怪兽区是否存在可装备的表侧「急袭猛禽」怪兽
	if chk==0 then return Duel.IsExistingTarget(c87609391.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动者tp发送选择装备对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动者tp从双方主要怪兽区选择1只满足filter的怪兽作为对象
	Duel.SelectTarget(tp,c87609391.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置当前连锁的操作信息：将本卡作为CATEGORY_EQUIP处理
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备魔法发动的Operation函数：确认双方关联且目标表侧后执行装备
function c87609391.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的装备对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将本卡作为装备卡装备给目标怪兽tc
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ②效果的发动条件：被选为攻击对象的卡是装备怪兽，且存在攻击力高于装备怪兽的攻击怪兽
function c87609391.thcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local ec=e:GetHandler():GetEquipTarget()
	-- 获取此次战斗宣言攻击的怪兽at
	local at=Duel.GetAttacker()
	return tc==ec and at and at:GetAttack()>ec:GetAttack()
end
-- 检索过滤函数：「升阶魔法」（0x95）魔法卡且能加入手卡
function c87609391.thfilter(c)
	return c:IsSetCard(0x95) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- ②效果的Target函数：检查卡组是否存在可检索的「升阶魔法」魔法卡
function c87609391.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足thfilter的卡片
	if chk==0 then return Duel.IsExistingMatchingCard(c87609391.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的Operation函数：检索1张「升阶魔法」魔法卡加入手卡并给攻击怪兽此次战斗施加免伤效果
function c87609391.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者tp发送选择加入手卡的卡片的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让控制者tp从自己卡组选择1张满足thfilter的卡片
	local g=Duel.SelectMatchingCard(tp,c87609391.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「升阶魔法」魔法卡以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认刚刚从卡组加入手卡的卡片
		Duel.ConfirmCards(1-tp,g)
		local c=e:GetHandler()
		-- 重新获取当前攻击的怪兽tc
		local tc=Duel.GetAttacker()
		if tc:IsRelateToBattle() and tc:IsFaceup() and tc:IsAttackable() then
			-- 那次战斗发生的对自己的战斗伤害变成0。创建并注册全局免伤持续效果
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
			e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
			e1:SetTargetRange(1,0)
			e1:SetValue(1)
			e1:SetCondition(c87609391.damcon)
			-- 【脚本缺陷 YGO334】在非伤害计算时点（EVENT_BE_BATTLE_TARGET）的回调中为全局效果 e1 设置了裸 RESET_PHASE+PHASE_DAMAGE_CAL 重置；若该次攻击被无效、发生战斗回卷或怪兽离场导致未进入伤害计算阶段，PHASE_DAMAGE_CAL 不会触发，该免伤效果将永久泄漏残留，建议补充 +PHASE_DAMAGE / +PHASE_BATTLE / +PHASE_END
			e1:SetReset(RESET_PHASE+PHASE_DAMAGE_CAL)
			e1:SetLabelObject(tc)
			-- 将该免伤效果e1作为全局玩家效果注册给控制者tp
			Duel.RegisterEffect(e1,tp)
		end
	end
end
-- 免伤效果生效条件函数：当前攻击怪兽必须与被记录的LabelObject一致
function c87609391.damcon(e)
	-- 判断记录的攻击怪兽是否等于当前Duel.GetAttacker()
	return e:GetLabelObject()==Duel.GetAttacker()
end
