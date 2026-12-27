--実力伯仲
-- 效果：
-- 选择自己以及对方场上表侧攻击表示存在的效果怪兽各1只才能发动。选择的2只怪兽的效果无效。那之后，只要选择的2只怪兽在场上表侧攻击表示存在，选择的怪兽不会被战斗破坏，不受这张卡以外的卡的效果影响，也不能作攻击和表示形式的变更。
function c65384188.initial_effect(c)
	-- 选择自己以及对方场上表侧攻击表示存在的效果怪兽各1只才能发动。选择的2只怪兽的效果无效。那之后，只要选择的2只怪兽在场上表侧攻击表示存在，选择的怪兽不会被战斗破坏，不受这张卡以外的卡的效果影响，也不能作攻击和表示形式的变更。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c65384188.target)
	e1:SetOperation(c65384188.activate)
	c:RegisterEffect(e1)
end
-- 定义取对象过滤函数：目标怪兽必须是表侧攻击表示，且满足可被无效的效果怪兽条件(aux.NegateEffectMonsterFilter)
function c65384188.filter(c)
	-- 检查卡片c是否为表侧攻击表示，并且属于可被无效的效果怪兽
	return c:IsPosition(POS_FACEUP_ATTACK) and aux.NegateEffectMonsterFilter(c)
end
-- 检查发动条件并选择对象：要求自己和对方场上各有至少1只满足filter的表侧攻击表示效果怪兽，并分别各取1只作为对象
function c65384188.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动前检查自己场上是否存在至少1只满足filter的表侧攻击表示效果怪兽
	if chk==0 then return Duel.IsExistingTarget(c65384188.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 发动前检查对方场上是否存在至少1只满足filter的表侧攻击表示效果怪兽
		and Duel.IsExistingTarget(c65384188.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己(tp)发送选择提示：请选择表侧攻击表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUPATTACK)  --"请选择表侧攻击表示的怪兽"
	-- 从自己场上选择1只满足filter的表侧攻击表示效果怪兽作为对象
	Duel.SelectTarget(tp,c65384188.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 向自己(tp)发送选择提示：请选择表侧攻击表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUPATTACK)  --"请选择表侧攻击表示的怪兽"
	-- 从对方场上选择1只满足filter的表侧攻击表示效果怪兽作为对象
	Duel.SelectTarget(tp,c65384188.filter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 执行卡片效果处理：若2只对象仍与本效果关联且表侧表示，则分别无效其效果；若2只均成功被无效且均未变为守备表示，则在BreakEffect后为双方各自赋予只要彼此保持表侧攻击表示就持续生效的战破抗性、效果免疫、不能改表示形式与不能攻击的限制
function c65384188.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁所选取的2个对象怪兽tc1和tc2
	local tc1,tc2=Duel.GetFirstTarget()
	if tc1:IsRelateToEffect(e) and tc1:IsFaceup() and tc2:IsRelateToEffect(e) and tc2:IsFaceup() then
		local a=0
		-- 创建的2只怪兽效果无效中的EFFECT_DISABLE部分：选择的2只怪兽的效果无效。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		-- 创建的2只怪兽效果无效中的EFFECT_DISABLE_EFFECT部分：选择的2只怪兽的效果无效。【脚本缺陷/YGO307】e2（以及第45行克隆得到的e4）未设置SetValue(RESET_TURN_SET)。按ygopro ocgcore实现(processor.cpp:4115)，EFFECT_DISABLE_EFFECT的value会作为reset标志合入EFFECT_DISABLE_CHAIN，缺失RESET_TURN_SET会导致怪兽发动效果后被转为里侧表示时，其已入连锁的效果仍不会重置无效状态。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【脚本缺陷/YGO307】此处为e2（第45行e4克隆自e2）设置EFFECT_DISABLE_EFFECT时缺少e2:SetValue(RESET_TURN_SET)。在ocgcore(processor.cpp:4115)中，deffect->get_value()会直接并入EFFECT_DISABLE_CHAIN的reset_flag；未设置RESET_TURN_SET时，怪兽若变为里侧表示，其连锁中效果的无效标志不会随里侧化正确重置。正确写法是在e2注册前补充e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		if tc1:IsCanBeDisabledByEffect(e) then
			tc1:RegisterEffect(e1)
			tc1:RegisterEffect(e2)
			a=a+1
		end
		if tc2:IsCanBeDisabledByEffect(e) then
			local e3=e1:Clone()
			local e4=e2:Clone()
			tc2:RegisterEffect(e3)
			tc2:RegisterEffect(e4)
			a=a+1
		end
		if tc1:IsDefensePos() or tc2:IsDefensePos() or a~=2 then return end
		-- 中断当前效果处理(Duel.BreakEffect)，使后续赋予抗性与限制的处理视为与前面无效效果不同时发生
		Duel.BreakEffect()
		c65384188.reg(c,tc1,tc2)
		c65384188.reg(c,tc2,tc1)
	end
end
-- 辅助注册函数：为tc1添加标识65384188、监听表示形式变更的连续效果，以及依赖双方均保有该标识才生效的不会被战破、不能变更表示形式、不能攻击和免疫其他卡效果这4项效果
function c65384188.reg(c,tc1,tc2)
	tc1:RegisterFlagEffect(65384188,RESET_EVENT+RESETS_STANDARD,0,0)
	-- 那之后，只要选择的2只怪兽在场上表侧攻击表示存在，……（通过监听EVENT_CHANGE_POS在怪兽离开表侧攻击表示时清除标识，使后续效果失效）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHANGE_POS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetOperation(c65384188.posop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	tc1:RegisterEffect(e1)
	-- 选择的怪兽不会被战斗破坏，不受这张卡以外的卡的效果影响，也不能作攻击和表示形式的变更。（此处注册战破抗性作为模板效果e2，随后克隆出其余3项）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetCondition(c65384188.effcon)
	e2:SetValue(1)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	e2:SetLabelObject(tc2)
	tc1:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_CANNOT_CHANGE_POSITION)
	tc1:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetCode(EFFECT_CANNOT_ATTACK)
	tc1:RegisterEffect(e4)
	local e5=e2:Clone()
	e5:SetCode(EFFECT_IMMUNE_EFFECT)
	e5:SetValue(c65384188.efilter)
	tc1:RegisterEffect(e5)
end
-- 表示形式变更时的处理：若这张卡不再处于表侧攻击表示且带有标识65384188，则清除该标识以解除双方关联的保护与限制
function c65384188.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetFlagEffect(65384188)~=0 and not c:IsPosition(POS_FACEUP_ATTACK) then
		c:ResetFlagEffect(65384188)
	end
end
-- 生效条件检查：仅当这张卡与关联的另一只怪兽(LabelObject)都仍然保有标识65384188（即均维持在表侧攻击表示）时返回true
function c65384188.effcon(e)
	return e:GetHandler():GetFlagEffect(65384188)~=0 and e:GetLabelObject():GetFlagEffect(65384188)~=0
end
-- 免疫过滤函数：使受影响的怪兽不受这张卡（e:GetOwner()）以外的卡的效果影响
function c65384188.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end
