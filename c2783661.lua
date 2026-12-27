--青き眼の威光
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：从手卡·卡组把1只「青眼」怪兽送去墓地，以场上1只表侧表示怪兽为对象才能发动。那只怪兽只要在场上表侧表示存在不能攻击。
function c2783661.initial_effect(c)
	-- ①：从手卡·卡组把1只「青眼」怪兽送去墓地，以场上1只表侧表示怪兽为对象才能发动。那只怪兽只要在场上表侧表示存在不能攻击。（另外卡文限定「这个卡名的卡在1回合只能发动1张」由 EFFECT_COUNT_CODE_OATH 实现）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,2783661+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c2783661.cost)
	e1:SetTarget(c2783661.target)
	e1:SetOperation(c2783661.operation)
	c:RegisterEffect(e1)
end
-- 「青眼」怪兽送墓代价过滤函数（存在缺陷：缺少 c:IsType(TYPE_MONSTER) 判定，详见第 17 行诊断）
function c2783661.filter(c)
	-- 【真实脚本缺陷/隐患·YGO264】卡文限定从手卡·卡组把1只「青眼」『怪兽』送去墓地，但此处仅判定了 c:IsSetCard(0xdd) 而缺少 c:IsType(TYPE_MONSTER)。一旦「青眼」字段存在或后续扩充魔法·陷阱卡，脚本会误允许将非怪兽卡送去墓地作为发动代价。正确做法：补充 c:IsType(TYPE_MONSTER)。
	return c:IsSetCard(0xdd) and c:IsAbleToGraveAsCost()
end
-- 发动代价检查与支付：确认手卡·卡组存在满足 filter 的卡，并在发动时选1张送去墓地作为代价
function c2783661.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认自己手卡或卡组中存在至少1只（脚本实际未限怪兽类型，有隐患）满足 filter 的「青眼」卡
	if chk==0 then return Duel.IsExistingMatchingCard(c2783661.filter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
	-- 向控制者发送提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡或卡组选择1张满足 filter 的「青眼」卡
	local g=Duel.SelectMatchingCard(tp,c2783661.filter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
	-- 以代价原因将所选卡片送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 取对象函数：检查并选择场上1只表侧表示怪兽作为不能攻击效果的对象
function c2783661.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) end
	-- 发动可行性检查：确认双方怪兽区存在至少1只表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向控制者发送提示消息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从双方怪兽区选择1只表侧表示怪兽作为本次效果的对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 效果处理函数：获取对象怪兽，若仍与效果相关且表侧表示则赋予永久不能攻击效果
function c2783661.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁的第一个（唯一）对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 那只怪兽只要在场上表侧表示存在不能攻击。（为目标怪兽注册 EFFECT_CANNOT_ATTACK 效果，随离场/里侧表示等标准条件重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
