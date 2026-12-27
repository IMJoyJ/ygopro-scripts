--ドラグマ・ジェネシス
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以1只自己或者对方的除外状态的融合·同调·超量·连接怪兽和与那只怪兽相同种类（融合·同调·超量·连接）的对方场上1只效果怪兽为对象才能发动。那只除外状态的怪兽回到额外卡组，那只对方场上的怪兽的效果无效。
function c56588755.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以1只自己或者对方的除外状态的融合·同调·超量·连接怪兽和与那只怪兽相同种类（融合·同调·超量·连接）的对方场上1只效果怪兽为对象才能发动。那只除外状态的怪兽回到额外卡组，那只对方场上的怪兽的效果无效。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOEXTRA+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,56588755+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c56588755.target)
	e1:SetOperation(c56588755.activate)
	c:RegisterEffect(e1)
end
-- 第1对象过滤函数：筛选表侧除外、属于融合·同调·超量·连接之一、可回额外卡组且对方场上存在同种类可无效效果怪兽的卡
function c56588755.filter(c,tp)
	local ctype=bit.band(c:GetType(),TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
	return c:IsFaceup() and ctype~=0 and c:IsAbleToExtra()
		-- 确认对方怪兽区存在与该除外怪兽相同种类（融合·同调·超量·连接）且可成为对象并被无效的效果怪兽
		and Duel.IsExistingTarget(c56588755.filter2,tp,0,LOCATION_MZONE,1,nil,ctype)
end
-- 第2对象过滤函数：筛选与给定种类ctype相同且表侧表示、未被无效的效果怪兽
function c56588755.filter2(c,ctype)
	-- 检查怪兽是否属于对应种类ctype并通过aux.NegateEffectMonsterFilter检测
	return c:IsType(ctype) and aux.NegateEffectMonsterFilter(c)
end
-- 效果目标函数：分别取1只除外状态的额外种类怪兽和对方场上1只同种类效果怪兽为对象，登记LabelObject与操作信息
function c56588755.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动前检查：确认双方除外区中存在满足filter条件的融合·同调·超量·连接怪兽
	if chk==0 then return Duel.IsExistingTarget(c56588755.filter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil,tp) end
	-- 向自己弹出提示：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从双方除外区中选择1只融合·同调·超量·连接怪兽作为第1个对象
	local g=Duel.SelectTarget(tp,c56588755.filter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,1,nil,tp)
	local ctype=bit.band(g:GetFirst():GetType(),TYPE_FUSION+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
	-- 向自己弹出提示：请选择要无效的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 从对方怪兽区选择1只与第1对象同种类的效果怪兽作为第2个对象
	local dg=Duel.SelectTarget(tp,c56588755.filter2,tp,0,LOCATION_MZONE,1,1,nil,ctype)
	e:SetLabelObject(g:GetFirst())
	-- 设置当前连锁的操作信息：将第1对象怪兽返回额外卡组
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,g,1,0,0)
	-- 设置当前连锁的操作信息：将第2对象怪兽的效果无效
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,dg,1,0,0)
end
-- 效果处理函数：先将除外状态的对象怪兽回额外卡组，成功后将对方场上对象怪兽的效果无效（另第40行local tg未后续使用属冗余变量）
function c56588755.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的全部对象卡组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tg=g:Filter(Card.IsRelateToEffect,nil,e)
	local tc1=e:GetLabelObject()
	local tc2=g:GetFirst()
	if tc1==tc2 then tc2=g:GetNext() end
	-- 确认第1对象仍与效果关联，将其返回持有者额外卡组并确认确实已进入额外卡组
	if tc1:IsRelateToEffect(e) and Duel.SendtoDeck(tc1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc1:IsLocation(LOCATION_EXTRA) then
		if tc2:IsRelateToEffect(e) and tc2:IsFaceup() and tc2:IsControler(1-tp) and not tc2:IsDisabled() then
			-- 那只对方场上的怪兽的效果无效（注册EFFECT_DISABLE使怪兽本体效果无效）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc2:RegisterEffect(e1)
			-- 那只对方场上的怪兽的效果无效（注册EFFECT_DISABLE_EFFECT使发动的效果无效，但缺少RESET_TURN_SET设置）。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			-- 【真实脚本缺陷/YGO307】单卡无效化效果e2(EFFECT_DISABLE_EFFECT)缺少e2:SetValue(RESET_TURN_SET)；经查D:\Git\ygopro\ocgcore\processor.cpp第2060-2069与4109-4117行，引擎用RESET_EVENT | deffect->get_value()生成衍生EFFECT_DISABLE_CHAIN的reset_flag，缺少SetValue(RESET_TURN_SET)时get_value()返回0，导致怪兽变为里侧表示时衍生的连锁无效状态无法按RESET_TURN_SET正确重置，应补充e2:SetValue(RESET_TURN_SET)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc2:RegisterEffect(e2)
		end
	end
end
