--EMオッドアイズ・ユニコーン
-- 效果：
-- ←8 【灵摆】 8→
-- ①：只在这张卡在灵摆区域存在才有1次，自己的「异色眼」怪兽的攻击宣言时，以那只怪兽以外的自己场上1只「娱乐伙伴」怪兽为对象才能发动。那只攻击怪兽的攻击力直到战斗阶段结束时上升作为对象的怪兽的原本攻击力数值。
-- 【怪兽效果】
-- ①：这张卡召唤·特殊召唤成功时，以自己墓地1只「娱乐伙伴」怪兽为对象才能发动。自己回复那只怪兽的攻击力数值的基本分。
function c86157908.initial_effect(c)
	-- 为灵摆怪兽添加灵摆属性（包括灵摆召唤与灵摆区域发动的规则效果）。
	aux.EnablePendulumAttribute(c)
	-- ←8 【灵摆】 8→ ①：只在这张卡在灵摆区域存在才有1次，自己的「异色眼」怪兽的攻击宣言时，以那只怪兽以外的自己场上1只「娱乐伙伴」怪兽为对象才能发动。那只攻击怪兽的攻击力直到战斗阶段结束时上升作为对象的怪兽的原本攻击力数值。
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_NO_TURN_RESET+EFFECT_FLAG_CARD_TARGET)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c86157908.atkcon)
	e2:SetTarget(c86157908.atktg)
	e2:SetOperation(c86157908.atkop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】①：这张卡召唤·特殊召唤成功时，以自己墓地1只「娱乐伙伴」怪兽为对象才能发动。自己回复那只怪兽的攻击力数值的基本分。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_RECOVER)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_CARD_TARGET)
	e3:SetTarget(c86157908.target)
	e3:SetOperation(c86157908.operation)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
-- 灵摆①效果目标过滤函数：筛选表侧表示且卡名带有「娱乐伙伴」的怪兽（注：未额外校验GetBaseAttack()>0，若对象原本攻击力为0时属于潜在边界细节）。
function c86157908.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9f)
end
-- 灵摆①效果发动条件：获取本次攻击宣言的攻击怪兽，确认其控制者为自己且卡名带有「异色眼」。【关于YGO399核实】静态分析提示未校验对方怪兽攻击力>0；此处属规则误报，本卡上升的是作为对象的自己场上「娱乐伙伴」怪兽的原本攻击力(tc:GetBaseAttack())，与对方怪兽攻击力无关，无需在atkcon校验对方攻击力>0。
function c86157908.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次攻击宣言的攻击怪兽。
	local at=Duel.GetAttacker()
	return at:IsControler(tp) and at:IsSetCard(0x99)
end
-- 灵摆①效果目标选择：校验或让玩家选择除攻击怪兽外的自己场上1只表侧表示「娱乐伙伴」怪兽作为效果对象。
function c86157908.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取本次攻击宣言的攻击怪兽。
	local at=Duel.GetAttacker()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c86157908.atkfilter(chkc) and chkc~=at end
	-- 发动条件检查：确认除攻击怪兽at外，自己场上存在至少1只可成为对象的表侧表示「娱乐伙伴」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c86157908.atkfilter,tp,LOCATION_MZONE,0,1,at) end
	-- 提示玩家选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己场上选择1只除攻击怪兽at外的表侧表示「娱乐伙伴」怪兽作为效果对象。
	Duel.SelectTarget(tp,c86157908.atkfilter,tp,LOCATION_MZONE,0,1,1,at)
end
-- 灵摆①效果处理：取得发动时指定的对象卡和攻击怪兽，确认攻击怪兽仍与战斗关联且可攻击、未取消攻击，对象卡仍表侧表示且与效果关联时，令攻击怪兽的攻击力直到战斗阶段结束时上升对象卡原本攻击力数值。
function c86157908.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标卡（作为数值来源的「娱乐伙伴」怪兽）。
	local tc=Duel.GetFirstTarget()
	-- 获取本次攻击宣言的攻击怪兽。
	local at=Duel.GetAttacker()
	if at:IsFaceup() and at:IsRelateToBattle() and at:IsAttackable() and not at:IsStatus(STATUS_ATTACK_CANCELED)
		and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		local atk=tc:GetBaseAttack()
		-- 那只攻击怪兽的攻击力直到战斗阶段结束时上升作为对象的怪兽的原本攻击力数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		at:RegisterEffect(e1)
	end
end
-- 怪兽①效果目标过滤函数：筛选自己墓地中卡名带有「娱乐伙伴」且当前攻击力大于0的怪兽（符合官方裁定不能以攻击力0的怪兽为对象）。
function c86157908.filter(c)
	return c:IsSetCard(0x9f) and c:GetAttack()>0
end
-- 怪兽①效果目标选择与操作信息设置：校验或让玩家选择自己墓地1只攻击力大于0的「娱乐伙伴」怪兽作为对象，并设置回复基本分的操作信息。
function c86157908.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c86157908.filter(chkc) end
	-- 发动条件检查：确认自己墓地存在至少1只攻击力大于0的「娱乐伙伴」怪兽可成为对象。
	if chk==0 then return Duel.IsExistingTarget(c86157908.filter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己墓地选择1只攻击力大于0的「娱乐伙伴」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c86157908.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	local atk=g:GetFirst():GetAttack()
	-- 设置连锁操作信息：预计使自己(tp)回复数值为目标怪兽当前攻击力atk的基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,atk)
end
-- 怪兽①效果处理：取得发动时指定的对象卡，若仍与效果保持关联则使自己回复该怪兽当前攻击力数值的基本分。
function c86157908.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 使自己(tp)以效果原因回复数值为目标怪兽当前攻击力的基本分。
		Duel.Recover(tp,tc:GetAttack(),REASON_EFFECT)
	end
end
