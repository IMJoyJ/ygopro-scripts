--ガオドレイクのタテガミ
-- 效果：
-- 选择自己场上表侧表示存在的1只名字带有「自然」的怪兽发动。选择的怪兽的攻击力直到结束阶段时变成3000，效果无效化。
function c57201737.initial_effect(c)
	-- 选择自己场上表侧表示存在的1只名字带有「自然」的怪兽发动。选择的怪兽的攻击力直到结束阶段时变成3000，效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c57201737.target)
	e1:SetOperation(c57201737.activate)
	c:RegisterEffect(e1)
end
-- 过滤自己场上表侧表示的「自然」怪兽
function c57201737.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x2a)
end
-- 发动检测与取对象处理：检查并选择自己场上1只表侧表示的「自然」怪兽作为对象，并登记效果无效化操作信息
function c57201737.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c57201737.filter(chkc) end
	-- 检查自己怪兽区是否存在至少1只表侧表示且可成为对象的「自然」怪兽
	if chk==0 then return Duel.IsExistingTarget(c57201737.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向己方客户端发送选择提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从自己怪兽区选择1只满足条件的表侧「自然」怪兽作为对象
	local g=Duel.SelectTarget(tp,c57201737.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记本次连锁包含对所选1只对象怪兽的效果无效化操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 效果处理函数：若对象仍在场上且表侧表示，将其攻击力直到结束阶段变为3000，并施加 EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT 使效果无效化
function c57201737.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 取得发动时选择的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 选择的怪兽的攻击力直到结束阶段时变成3000
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(3000)
		tc:RegisterEffect(e1)
		-- 效果无效化（注册 EFFECT_DISABLE 使怪兽本体效果无效，直至离场、变为里侧或结束阶段重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		-- 效果无效化（注册 EFFECT_DISABLE_EFFECT 使发动的效果被无效，直至离场、变为里侧或结束阶段重置）
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		-- 【缺陷 YGO307】e3 设置 EFFECT_DISABLE_EFFECT 却缺少 e3:SetValue(RESET_TURN_SET)；经查 ocgcore/processor.cpp（第2067/4115行），引擎将 deffect->get_value() 拼入派生 EFFECT_DISABLE_CHAIN 的 reset_flag（RESET_EVENT | deffect->get_value()），缺省为 0 会导致对象怪兽发动效果后被变为里侧表示时，派生的连锁无效效果无法随 RESET_TURN_SET 正确重置，应补充 e3:SetValue(RESET_TURN_SET)
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
	end
end
