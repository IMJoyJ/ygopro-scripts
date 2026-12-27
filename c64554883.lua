--No.25 重装光学撮影機フォーカス・フォース
-- 效果：
-- 6星怪兽×2
-- ①：1回合1次，把这张卡1个超量素材取除，以对方场上1只5星以上的效果怪兽为对象才能发动。那只对方怪兽的效果直到回合结束时无效。这个效果在对方回合也能发动。
function c64554883.initial_effect(c)
	-- 添加超量召唤手续：使用 2 只 6 星怪兽叠放召唤（对应卡文「6星怪兽×2」）。
	aux.AddXyzProcedure(c,nil,6,2)
	c:EnableReviveLimit()
	-- ①：1回合1次，把这张卡1个超量素材取除，以对方场上1只5星以上的效果怪兽为对象才能发动。那只对方怪兽的效果直到回合结束时无效。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(64554883,0))  --"效果无效"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c64554883.cost)
	e1:SetTarget(c64554883.target)
	e1:SetOperation(c64554883.operation)
	c:RegisterEffect(e1)
end
-- 在 aux.xyz_number 表中登记本卡为 No.25 超量怪兽。
aux.xyz_number[64554883]=25
-- 效果 e1 的发动代价（Cost）函数：检查并取除自身 1 个超量素材。
function c64554883.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 目标过滤函数：检查怪兽等级是否为 5 以上且符合可被无效的表侧表示效果怪兽条件。
function c64554883.filter(c)
	-- 同时满足等级 5 以上（IsLevelAbove(5)）和 aux.NegateEffectMonsterFilter（表侧表示、未被无效且为效果怪兽）。
	return c:IsLevelAbove(5) and aux.NegateEffectMonsterFilter(c)
end
-- 效果 e1 的目标（Target）函数：校验转对象合法性，确认对方怪兽区存在满足条件的对象并选取 1 只登记操作信息。
function c64554883.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c64554883.filter(chkc) end
	-- 发动前检测：检查对方怪兽区至少存在 1 只满足 filter 条件的怪兽可以成为对象。
	if chk==0 then return Duel.IsExistingTarget(c64554883.filter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向玩家 tp 发送选择提示：请选择要无效的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家 tp 从对方怪兽区选择 1 只满足 filter 条件的怪兽作为对象。
	local g=Duel.SelectTarget(tp,c64554883.filter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 登记连锁操作信息：预计使对象怪兽 g（1 只）的效果无效。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 效果 e1 的处理（Operation）函数：确认对象仍为对方场上表侧表示、与效果有联系且可被无效后，授予持续至回合结束的 EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT（e2 缺少 SetValue(RESET_TURN_SET)，见 id=16）。
function c64554883.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsControler(1-tp) and tc:IsCanBeDisabledByEffect(e) then
		-- 那只对方怪兽的效果直到回合结束时无效。（授予 EFFECT_DISABLE 无效化其场上效果）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那只对方怪兽的效果直到回合结束时无效。（授予 EFFECT_DISABLE_EFFECT 无效化其发动的效果，但缺少 SetValue(RESET_TURN_SET)）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- [Warning / YGO307] 真实脚本缺陷：e2 (EFFECT_DISABLE_EFFECT) 缺少 e2:SetValue(RESET_TURN_SET)。经核查 ocgcore 源码 processor.cpp:2067（negeff->reset_flag = RESET_EVENT | deffect->get_value()），未设置 value 时 deffect->get_value() 为 0，对象怪兽在被无效期间发动效果后若变为里侧表示，派生的 EFFECT_DISABLE_CHAIN 不会随 RESET_TURN_SET 重置，仍会错误地无效化该效果。应补上 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
