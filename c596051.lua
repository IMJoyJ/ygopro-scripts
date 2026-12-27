--毒蛇の牙
-- 效果：
-- 选择场上表侧表示存在的1只怪兽发动。选择的怪兽的守备力直到结束阶段时下降500。
function c596051.initial_effect(c)
	-- 选择场上表侧表示存在的1只怪兽发动。选择的怪兽的守备力直到结束阶段时下降500。（按官方裁定，可在伤害步骤开始至伤害计算前发动；「结束阶段时」按「回合结束时」处理）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DEFCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 限制在伤害步骤内只能在伤害计算前发动（aux.dscon）
	e1:SetCondition(aux.dscon)
	e1:SetTarget(c596051.target)
	e1:SetOperation(c596051.activate)
	c:RegisterEffect(e1)
end
-- Target函数：检查并取对象选择场上1只表侧表示怪兽；【真实脚本缺陷/YGO381】chkc、IsExistingTarget及SelectTarget均缺少IsDefenseAbove(0)过滤，会非法指定无守备力的连接怪兽
function c596051.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动前检查场上是否存在表侧表示怪兽（缺少IsDefenseAbove(0)过滤，会导致只有连接怪兽时仍可非法发动）
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 发送选择表侧表示卡片的客户端提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 【真实脚本缺陷/YGO381】纯守备力变更效果在此直接使用Card.IsFaceup过滤而缺少c:IsDefenseAbove(0)（chkc和IsExistingTarget同漏），会非法指定无守备力的连接怪兽；应自定义过滤器同时检查c:IsFaceup() and c:IsDefenseAbove(0)
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- Operation函数：若目标怪兽仍与本效果有联系且为表侧表示，则赋予其守备力下降500的单卡效果
function c596051.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的目标怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 选择的怪兽的守备力直到结束阶段时下降500。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_DEFENSE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(-500)
		tc:RegisterEffect(e1)
	end
end
