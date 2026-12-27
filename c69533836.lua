--魂を刻む右
-- 效果：
-- 自己场上的龙族同调怪兽才能装备。
-- ①：这张卡装备的「红莲魔龙」不受对方发动的效果影响。
-- ②：1回合1次，自己主要阶段才能发动。对方场上的全部怪兽的攻击力变成和装备怪兽相同。
-- ③：1回合1次，装备怪兽进行战斗的攻击宣言时，以对方墓地1只怪兽为对象才能发动。那只怪兽除外。装备怪兽的攻击力直到回合结束时上升除外的怪兽的攻击力数值。
local s,id,o=GetID()
-- 注册卡片「刻魂之右」的全部效果与关联卡名列表（红莲魔龙 70902743）
function s.initial_effect(c)
	-- 在卡密数据中记录本卡记载有「红莲魔龙」（70902743）卡名，供相关检索效果识别
	aux.AddCodeList(c,70902743)
	-- 发动这张装备魔法卡，以自己场上的1只龙族同调怪兽为对象将这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(s.eqtg)
	e1:SetOperation(s.eqop)
	c:RegisterEffect(e1)
	-- 限制这张卡只能装备给控制者场上的龙族同调怪兽（EFFECT_EQUIP_LIMIT）。
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetValue(s.eqlimit)
	c:RegisterEffect(e2)
	-- ①：这张卡装备的「红莲魔龙」不受对方发动的效果影响。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetValue(s.immval)
	c:RegisterEffect(e3)
	-- ②：1回合1次，自己主要阶段才能发动。对方场上的全部怪兽的攻击力变成和装备怪兽相同。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))
	e4:SetCategory(CATEGORY_ATKCHANGE)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1)
	e4:SetTarget(s.atktg)
	e4:SetOperation(s.atkop)
	c:RegisterEffect(e4)
	-- ③：1回合1次，装备怪兽进行战斗的攻击宣言时，以对方墓地1只怪兽为对象才能发动。那只怪兽除外。装备怪兽的攻击力直到回合结束时上升除外的怪兽的攻击力数值。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(id,1))
	e5:SetCategory(CATEGORY_REMOVE+CATEGORY_ATKCHANGE)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCountLimit(1)
	e5:SetCondition(s.atkcon2)
	e5:SetTarget(s.atktg2)
	e5:SetOperation(s.atkop2)
	c:RegisterEffect(e5)
end
-- 装备对象限制函数：检查目标怪兽是否由本卡控制者操控，且为龙族同调怪兽
function s.eqlimit(e,c)
	return c:IsControler(e:GetHandlerPlayer()) and c:IsType(TYPE_SYNCHRO)
		and c:IsRace(RACE_DRAGON)
end
-- 装备目标过滤函数：筛选自己场上属于龙族的同调怪兽
function s.eqfilter(c,tp)
	return c:IsControler(tp) and c:IsType(TYPE_SYNCHRO)
		and c:IsRace(RACE_DRAGON)
end
-- e1装备魔法发动的对象检查与选择函数：选择自己场上的1只龙族同调怪兽设为对象并设置装备操作信息
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.eqfilter(chkc,tp) end
	-- 发动前检查：确认自己怪兽区存在至少1只符合条件的龙族同调怪兽
	if chk==0 then return Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向发动方玩家显示提示信息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只龙族同调怪兽并设为连锁对象
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 设置连锁操作信息：本次效果将执行装备（CATEGORY_EQUIP）操作，将这张卡装备给对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- e1装备魔法处理函数：确认双方均仍与效果有联系且目标表侧表示后，执行装备操作
function s.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡作为装备卡装备给目标怪兽
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ①效果免疫判定函数：若装备怪兽是「红莲魔龙」（70902743）且效果为对方发动的效果，则不受其影响
function s.immval(e,re)
	local qc=e:GetHandler():GetEquipTarget()
	return re:IsActivated() and e:GetHandlerPlayer()~=re:GetOwnerPlayer() and qc and qc:IsCode(70902743)
end
-- ②效果过滤函数：筛选攻击力与当前装备怪兽不同的表侧表示怪兽
function s.atkfilter(c,atk)
	return c:IsFaceup() and c:GetAttack()~=atk
end
-- ②效果发动检查函数：确认存在装备怪兽且对方场上有至少1只攻击力与装备怪兽不同的表侧怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local qc=e:GetHandler():GetEquipTarget()
	-- 发动前检查：确认装备怪兽存在且对方场上至少有1只攻击力与其不同的表侧表示怪兽
	if chk==0 then return qc and Duel.IsExistingMatchingCard(s.atkfilter,tp,0,LOCATION_MZONE,1,nil,qc:GetAttack()) end
end
-- ②效果处理函数：获取装备怪兽当前的攻击力，将对方场上全部表侧怪兽的攻击力变为该数值
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local qc=e:GetHandler():GetEquipTarget()
	if qc and qc:IsType(TYPE_MONSTER) and qc:IsFaceup() then
		local atk=qc:GetAttack()
		-- 获取对方场上全部攻击力与装备怪兽不同的表侧表示怪兽组
		local g=Duel.GetMatchingGroup(s.atkfilter,tp,0,LOCATION_MZONE,nil,atk)
		-- 遍历对方场上需要修改攻击力的每只怪兽
		for tc in aux.Next(g) do
			-- 为目标怪兽赋予将攻击力暂时变为装备怪兽当前攻击力数值的效果（EFFECT_SET_ATTACK_FINAL，不会无效，标准重置）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(atk)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
	end
end
-- ③效果发动条件函数：判断当前攻击宣言的战斗中，攻击方或被攻击方是否为装备怪兽。注：第101行未对 GetEquipTarget() 返回值 tc 判空（详见该行说明）
function s.atkcon2(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetEquipTarget()
	-- 【防御性提示/YGO330】判断攻击方或被攻击方是否为装备怪兽 tc。若 tc 为 nil 且为直接攻击（GetAttackTarget() 亦为 nil），Lua 中 nil==nil 会求值为 true；建议防御性写法先判空 tc and (...)。当前 OCG 规则下本卡为纯装备魔法，无装备对象时会依规则破坏，暂无实际可触发场景。
	return Duel.GetAttacker()==tc or Duel.GetAttackTarget()==tc
end
-- ③效果墓地目标过滤函数：筛选对方墓地中攻击力不为0且可以除外的怪兽
function s.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove() and not c:IsAttack(0)
end
-- ③效果发动检查与对象选择函数：检查并选择对方墓地1只符合条件的怪兽设为对象，设置除外操作信息
function s.atktg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and s.rmfilter(chkc) end
	-- 发动前检查：确认对方墓地存在至少1只符合rmfilter条件的怪兽
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向发动方玩家显示提示信息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从对方墓地选择1只符合条件的怪兽并设为连锁对象
	local g=Duel.SelectTarget(tp,s.rmfilter,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 设置连锁操作信息：本次效果将执行除外（CATEGORY_REMOVE）操作，目标为所选的1只对方墓地怪兽
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,1-tp,LOCATION_GRAVE)
end
-- ③效果处理函数：将对象怪兽除外，若成功且装备怪兽表侧在场、该怪兽攻击力大于0，则装备怪兽攻击力直到回合结束时上升该数值
function s.atkop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对方墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	local qc=c:GetEquipTarget()
	-- 确认目标仍与效果有联系并将其表侧除外（REASON_EFFECT），若成功除外则继续处理攻击力上升
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 then
		local atk=tc:GetAttack()
		if qc:IsFaceup() and c:IsRelateToEffect(e) and atk>0 then
			-- 为装备怪兽赋予直到回合结束时攻击力上升所除外怪兽攻击力数值的效果（EFFECT_UPDATE_ATTACK）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(atk)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			qc:RegisterEffect(e1)
		end
	end
end
