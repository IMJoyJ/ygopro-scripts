--野性解放
-- 效果：
-- 选择场上1只兽族·兽战士族怪兽才能发动。选择的兽族·兽战士族怪兽的攻击力上升那只怪兽的守备力数值。受到这个效果影响的怪兽在结束阶段时破坏。
function c61166988.initial_effect(c)
	-- 选择场上1只兽族·兽战士族怪兽才能发动。选择的兽族·兽战士族怪兽的攻击力上升那只怪兽的守备力数值。受到这个效果影响的怪兽在结束阶段时破坏。（注：activate结算缺少IsRelateToEffect关联检查，详见第31行）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c61166988.target)
	e1:SetOperation(c61166988.activate)
	c:RegisterEffect(e1)
end
-- 定义过滤函数filter，筛选满足守备力大于0且为兽族或兽战士族的表侧表示怪兽
function c61166988.filter(c)
	-- 检查怪兽是否为表侧表示、守备力大于0（aux.nzdef），且种族属于兽族或兽战士族
	return aux.nzdef(c) and c:IsRace(RACE_BEAST+RACE_BEASTWARRIOR)
end
-- 效果e1的Target回调：处理对象转移校验、发动可行性检查并选择场上1只目标怪兽
function c61166988.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c61166988.filter(chkc) end
	-- 发动时检查场上是否存在至少1只满足filter条件且可成为效果对象的怪兽
	if chk==0 then return Duel.IsExistingTarget(c61166988.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家显示「请选择表侧表示的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家从双方场上怪兽区域选择1只符合filter条件的怪兽作为效果对象
	Duel.SelectTarget(tp,c61166988.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 效果e1的Operation回调：提升目标怪兽攻击力并为其附加结束阶段自毁效果（注：缺少tc:IsRelateToEffect(e)检查）
function c61166988.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁中指定的第一个对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRace(RACE_BEAST+RACE_BEASTWARRIOR) then
		-- 选择的兽族·兽战士族怪兽的攻击力上升那只怪兽的守备力数值。（以处理时守备力固定数值，持续至回合结束）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(tc:GetDefense())
		-- 【缺陷 YGO351】此处直接向取对象目标tc注册攻击力上升效果e1（及后续自毁效果e2），但上层if仅判断tc and tc:IsFaceup() and tc:IsRace(...)，缺少tc:IsRelateToEffect(e)关联检查。若连锁中对象离场又回场/翻里再翻表或处于表侧除外状态，仍会被错误施加效果。应改为if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRace(RACE_BEAST+RACE_BEASTWARRIOR) then
		tc:RegisterEffect(e1)
		-- 受到这个效果影响的怪兽在结束阶段时破坏。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_END)
		e2:SetRange(LOCATION_MZONE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e2:SetCountLimit(1)
		e2:SetOperation(c61166988.desop)
		tc:RegisterEffect(e2)
	end
end
-- 定义结束阶段破坏目标怪兽的延迟操作函数desop
function c61166988.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 在结束阶段时将挂有该效果的目标怪兽以效果原因破坏
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
