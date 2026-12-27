--アルティメット・バースト
-- 效果：
-- ①：以自己场上1只融合召唤的「青眼究极龙」为对象才能发动。这个回合，那只怪兽在同1次的战斗阶段中可以作3次攻击，那只怪兽攻击的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动。
function c43845801.initial_effect(c)
	-- 记录本卡文本中记载了卡名「青眼究极龙」(23995346)
	aux.AddCodeList(c,23995346)
	-- ①：以自己场上1只融合召唤的「青眼究极龙」为对象才能发动。这个回合，那只怪兽在同1次的战斗阶段中可以作3次攻击，那只怪兽攻击的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCondition(c43845801.condition)
	e1:SetTarget(c43845801.target)
	e1:SetOperation(c43845801.activate)
	c:RegisterEffect(e1)
end
-- 效果发动条件函数：判断是否满足发动前提
function c43845801.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查回合玩家当前是否能够进入战斗阶段
	return Duel.IsAbleToEnterBP()
end
-- 目标筛选函数：筛选表侧表示、以融合召唤方式出场、卡名为「青眼究极龙」(23995346)且尚未受到增加攻击次数效果影响的怪兽
function c43845801.filter(c)
	return c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_FUSION)
		and c:IsCode(23995346) and not c:IsHasEffect(EFFECT_EXTRA_ATTACK)
end
-- 发动目标函数：合法性校验、取对象提示并选择1只自己场上的对象怪兽
function c43845801.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c43845801.filter(chkc) end
	-- 校验自己怪兽区是否存在至少1只满足条件的「青眼究极龙」作为效果对象
	if chk==0 then return Duel.IsExistingTarget(c43845801.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方玩家发送“请选择效果的对象”的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择自己怪兽区1只符合条件的「青眼究极龙」并设为当前连锁的效果对象
	Duel.SelectTarget(tp,c43845801.filter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果处理函数：确认对象仍与本效果有联系后，赋予其3次攻击能力并注册攻击封锁全局效果
function c43845801.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一效果对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 这个回合，那只怪兽在同1次的战斗阶段中可以作3次攻击
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那只怪兽攻击的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e2:SetCode(EFFECT_CANNOT_ACTIVATE)
		e2:SetTargetRange(0,1)
		e2:SetLabelObject(tc)
		e2:SetValue(1)
		e2:SetCondition(c43845801.actcon)
		-- 【真实缺陷/YGO334】e2是通过Duel.RegisterEffect注册的全局效果，仅响应RESET_PHASE/RESET_CHAIN，此处混入的RESET_EVENT+RESETS_STANDARD会被引擎忽略、属无效冗余标志；虽有RESET_PHASE+PHASE_END兜底不致永久泄漏，但应改为e2:SetReset(RESET_PHASE+PHASE_END)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		-- 将限制对方发动效果的永续全局效果e2注册到决斗场地
		Duel.RegisterEffect(e2,tp)
	end
end
-- 封锁效果的适用条件函数：判断当前攻击怪兽是否为指定的那只「青眼究极龙」
function c43845801.actcon(e)
	-- 检查当前进行攻击的卡是否与e2的LabelObject记录的对象怪兽为同一张卡
	return Duel.GetAttacker()==e:GetLabelObject()
end
