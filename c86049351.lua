--ラスト・カウンター
-- 效果：
-- 自己场上的名字带有「燃烧拳击手」的怪兽和对方怪兽进行战斗的攻击宣言时才能发动。那次攻击无效，那只自己怪兽送去墓地。自己场上1只名字带有「燃烧拳击手」的怪兽的攻击力上升那只对方怪兽的原本攻击力数值，和那只对方怪兽进行伤害计算。那之后，自己受到这张卡的效果上升的攻击力数值的伤害。
function c86049351.initial_effect(c)
	-- 自己场上的名字带有「燃烧拳击手」的怪兽和对方怪兽进行战斗的攻击宣言时才能发动。那次攻击无效，那只自己怪兽送去墓地。自己场上1只名字带有「燃烧拳击手」的怪兽的攻击力上升那只对方怪兽的原本攻击力数值，和那只对方怪兽进行伤害计算。那之后，自己受到这张卡的效果上升的攻击力数值的伤害。【脚本缺陷提示】e1未调用SetCategory声明CATEGORY_TOGRAVE+CATEGORY_DAMAGE（见YGO402），且target中未调用Duel.SetOperationInfo声明送墓与伤害信息。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c86049351.condition)
	e1:SetTarget(c86049351.target)
	e1:SetOperation(c86049351.activate)
	c:RegisterEffect(e1)
end
-- 发动条件：确认存在攻击目标且战斗双方均为表侧表示，识别出我方参与战斗的「燃烧拳击手」怪兽并用SetLabelObject记录，供后续target与activate引用。
function c86049351.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次攻击宣言的攻击怪兽。
	local tc=Duel.GetAttacker()
	-- 获取本次攻击宣言的攻击目标怪兽。
	local at=Duel.GetAttackTarget()
	if not at or tc:IsFacedown() or at:IsFacedown() then return false end
	if not tc:IsControler(tp) then tc=at end
	e:SetLabelObject(tc)
	return tc:IsControler(tp) and tc:IsLocation(LOCATION_MZONE) and tc:IsSetCard(0x1084)
end
-- 过滤函数：筛选表示形式符合pos且卡名带有「燃烧拳击手」的怪兽。
function c86049351.filter(c,pos)
	return c:IsPosition(pos) and c:IsSetCard(0x1084)
end
-- 发动目标检查：确认除当前参与战斗的我方「燃烧拳击手」怪兽外，自己场上还存在至少1只可参与后续伤害计算的「燃烧拳击手」怪兽（对方怪兽为攻击目标时要求我方怪兽为表侧攻击表示）。【脚本缺陷提示】此处未调用Duel.SetOperationInfo声明CATEGORY_TOGRAVE与CATEGORY_DAMAGE，可能导致依赖操作信息的连锁/判定异常。
function c86049351.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local tc=e:GetLabelObject()
		local bc=tc:GetBattleTarget()
		local pos=POS_FACEUP
		-- 若对方怪兽是被攻击的一方（即我方发起攻击），则后续被选来替代战斗的我方「燃烧拳击手」怪兽必须为表侧攻击表示。
		if bc==Duel.GetAttackTarget() then pos=POS_FACEUP_ATTACK end
		-- 检查自己场上除tc外是否存在至少1只符合表示形式pos的「燃烧拳击手」怪兽。
		return Duel.IsExistingMatchingCard(c86049351.filter,tp,LOCATION_MZONE,0,1,tc,pos)
	end
end
-- 效果处理：无效本次攻击且战斗双方仍与战斗关联、对方怪兽为表侧表示时，将tc送去墓地，另选自己场上1只「燃烧拳击手」怪兽使其攻击力上升对方原本攻击力，与对方进行伤害计算，中断效果后自己受到上升攻击力数值的效果伤害。
function c86049351.activate(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	local bc=tc:GetBattleTarget()
	-- 尝试无效本次攻击，并确认我方tc与对方bc均仍与战斗关联且bc为表侧表示。
	if Duel.NegateAttack() and tc:IsRelateToBattle() and bc:IsRelateToBattle() and bc:IsFaceup() then
		-- 将我方参与战斗的「燃烧拳击手」怪兽tc以效果原因送去墓地。【真实脚本缺陷 / YGO402】e1未调用SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)声明送墓分类，且target未设置CATEGORY_TOGRAVE的SetOperationInfo；正确做法是在e1初始化时补充SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)，并在target中补充对应SetOperationInfo，以免检查该分类的效果/判定无法正确识别。
		Duel.SendtoGrave(tc,REASON_EFFECT)
		local pos=POS_FACEUP
		-- 若对方怪兽bc原本是攻击目标，则限定替代战斗的我方「燃烧拳击手」怪兽必须为表侧攻击表示。
		if bc==Duel.GetAttackTarget() then pos=POS_FACEUP_ATTACK end
		-- 提示玩家选择效果的对象。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
		-- 让玩家从自己场上选择1只符合表示形式pos的「燃烧拳击手」怪兽作为替代战斗并提升攻击力的怪兽。
		local g=Duel.SelectMatchingCard(tp,c86049351.filter,tp,LOCATION_MZONE,0,1,1,nil,pos)
		local sc=g:GetFirst()
		local atk=bc:GetBaseAttack()
		if atk<0 then atk=0 end
		-- 自己场上1只名字带有「燃烧拳击手」的怪兽的攻击力上升那只对方怪兽的原本攻击力数值，
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		sc:RegisterEffect(e1)
		-- 若对方怪兽bc原本是被攻击方，则交换bc与sc引用，使后续Duel.CalculateDamage(bc,sc)保持由我方sc作为攻击方发起计算。
		if bc==Duel.GetAttackTarget() then bc,sc=sc,bc end
		if bc:IsAttackable() and not bc:IsImmuneToEffect(e) and not sc:IsImmuneToEffect(e) then
			-- 令bc与sc（根据前一行交换结果确定攻守双方）立即进行一次战斗伤害计算。
			Duel.CalculateDamage(bc,sc)
			-- 中断当前效果处理（使前后的战斗伤害计算与接下来的效果伤害视为不同时处理）。
			Duel.BreakEffect()
			-- 给予自己(tp)数值为本次上升攻击力atk的效果伤害。【真实脚本缺陷 / YGO402】e1未调用SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)声明伤害分类，且target未设置CATEGORY_DAMAGE的SetOperationInfo；正确做法是在e1初始化时补充SetCategory(CATEGORY_TOGRAVE+CATEGORY_DAMAGE)，并在target中补充对应SetOperationInfo，以免依赖CATEGORY_DAMAGE的卡片（如伤害免疫/反弹/连锁检测类效果）无法正确识别。
			Duel.Damage(tp,atk,REASON_EFFECT)
		end
	end
end
