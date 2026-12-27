--エナジー・ドレイン
-- 效果：
-- 选择自己场上1只以表侧表示存在的怪兽。此怪兽的攻击力·守备力上升对方手卡数量×200点的数值直到结束阶段为止。
function c56916805.initial_effect(c)
	-- 选择自己场上1只以表侧表示存在的怪兽。此怪兽的攻击力·守备力上升对方手卡数量×200点的数值直到结束阶段为止。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 设置伤害步骤发动条件 aux.dscon，允许在伤害计算前（含伤害步骤开始阶段等）发动，但在伤害计算后不可发动。
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c56916805.target)
	e1:SetOperation(c56916805.activate)
	c:RegisterEffect(e1)
end
-- 发动对象校验与选择函数：检查并选择自己场上1只表侧表示怪兽作为本卡的对象（注：第17行 chkc 校验存在缺陷，详见该行诊断注释）。
function c56916805.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】if chkc 校验缺少 chkc:IsControler(tp) 单侧控制者限定，仅检查怪兽区且表侧表示；这与卡文「选择自己场上1只以表侧表示存在的怪兽」及下方 Duel.IsExistingTarget/SelectTarget 的单侧限定(LOCATION_MZONE,0)矛盾。若被暗迁士等转移对象的效果处理，对象可能被合法转移到对方怪兽上。正确写法应加上 and chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动前检查自己怪兽区是否存在至少1只可成为本效果对象的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送「请选择表侧表示的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己在自己怪兽区选择1只表侧表示怪兽并设为当前连锁的对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
-- 效果处理函数：取得对象怪兽与对方当前手卡数×200的数值，若数值不为0且对象仍与效果关联并保持表侧表示，则使其攻击力与守备力直到结束阶段为止上升该数值。
function c56916805.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 统计对方当前手卡数量并乘以200，作为攻击力·守备力的上升值。
	local val=Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)*200
	if val~=0 and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 此怪兽的攻击力·守备力上升对方手卡数量×200点的数值直到结束阶段为止。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(val)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
	end
end
