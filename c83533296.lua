--転生炎獣の炎軍
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：可以从以下效果选择1个发动。
-- ●以自己的墓地·除外状态的3只炎属性怪兽为对象才能发动。那3只之内的2只回到卡组，剩下的1只特殊召唤。这个效果特殊召唤的怪兽在这个回合效果无效化，不能攻击。
-- ●持有和原本攻击力不同攻击力的炎属性的仪式·融合·同调·超量·连接怪兽在自己场上存在的场合，以场上1张卡为对象才能发动。那张卡破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册「转生炎兽的炎军」的两个可选发动效果（e1墓地·除外炎属性3只回2特招1、e2场上1张卡破坏），均设同名卡1回合1次限制（注：两处 SetCountLimit 均遗漏了 +EFFECT_COUNT_CODE_OATH，见诊断）。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：可以从以下效果选择1个发动。●以自己的墓地·除外状态的3只炎属性怪兽为对象才能发动。那3只之内的2只回到卡组，剩下的1只特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"回收除外的怪兽"
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	-- 【真实脚本缺陷·YGO263】卡文明文「这个卡名的卡在1回合只能发动1张」属于卡片的发动次数限制；在 ocgcore/processor.cpp 中，只有携带 EFFECT_COUNT_CODE_OATH 标志的效果在发动被无效时才会调用 dec_effect_code 退回次数。此处 e1:SetCountLimit(1,id)（以及第26行的 e2:SetCountLimit(1,id)）均缺少 +EFFECT_COUNT_CODE_OATH，导致发动被神之宣告等无效后仍错误计次、本回合无法再发动第2张同名卡，正确写法应改为 SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)。
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ●持有和原本攻击力不同攻击力的炎属性的仪式·融合·同调·超量·连接怪兽在自己场上存在的场合，以场上1张卡为对象才能发动。那张卡破坏。（注：第26行 e2:SetCountLimit(1,id) 同样缺少 +EFFECT_COUNT_CODE_OATH，发动被无效时会错误计次。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"场上卡破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 过滤要返回卡组的对象：必须是表侧表示或处于墓地的炎属性怪兽（注：非怪兽区中仅含 IsAttribute，实务上通常仅怪兽带属性）且可返回卡组。
function s.filter1(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsFaceupEx() and c:IsAbleToDeck()
end
-- 过滤要特殊召唤的对象：必须是可特殊召唤的表侧/墓地炎属性卡，且排除自身后墓地·除外区还至少有2张可作为回卡组对象的卡片。
function s.filter2(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsFaceupEx() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查排除候选特招目标 c 后，墓地与除外区中是否仍至少存在2张满足 filter1 且可作为效果对象的卡片。
		and Duel.IsExistingTarget(s.filter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,c)
end
-- 第一个●效果的发动合法性检查：确认自己怪兽区有空位，且存在1只可特招目标及2只可回卡组目标。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己怪兽区域是否至少有1个可用的空位用于特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地与除外区是否存在满足 filter2 条件（同时确保能再选出2只回卡组对象）的卡片。
		and Duel.IsExistingTarget(s.filter2,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向玩家显示选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地·除外区选择1张满足 filter2 条件的卡作为要特殊召唤的对象。
	local g1=Duel.SelectTarget(tp,s.filter2,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 向玩家显示选择提示：请选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地·除外区选择除已选特招对象外的2张满足 filter1 条件的卡作为要返回卡组的对象。
	local g2=Duel.SelectTarget(tp,s.filter1,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,2,2,g1:GetFirst())
	-- 设置当前连锁的操作信息：登记2张要返回卡组的对象卡（CATEGORY_TODECK）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g2,2,0,0)
	-- 设置当前连锁的操作信息：登记1张要特殊召唤的对象卡（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g1,1,0,0)
end
-- 第一个●效果的处理：确认3个对象全部仍与连锁关联后，先将指定2只洗回卡组，成功后再经 BreakEffect 将剩余1只特殊召唤，并赋予其本回合效果无效与不能攻击。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中所有仍与效果保持关联的目标卡集合。
	local g=Duel.GetTargetsRelateToChain()
	if #g~=3 then return end
	-- 从操作信息中取出登记为返回卡组的2张目标卡集合。
	local ex,g1=Duel.GetOperationInfo(0,CATEGORY_TODECK)
	-- 从操作信息中取出登记为特殊召唤的1张目标卡集合。
	local ex,g2=Duel.GetOperationInfo(0,CATEGORY_SPECIAL_SUMMON)
	if g1:GetFirst():IsRelateToEffect(e) and g1:GetNext():IsRelateToEffect(e) then
		local tc=g2:GetFirst()
		-- 将目标2只卡片洗回持有者卡组，若成功移动至少1张且特招目标仍与效果关联则继续后续处理。
		if Duel.SendtoDeck(g1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and tc:IsRelateToEffect(e) then
			-- 中断当前效果处理时点，使之后的特殊召唤与前面的回卡组视为不同时处理（会产生错时点）。
			Duel.BreakEffect()
			-- 分步特殊召唤剩余的1只炎属性怪兽到自己场上表侧表示。
			Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
			-- 这个效果特殊召唤的怪兽在这个回合效果无效化，不能攻击。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			tc:RegisterEffect(e2)
			local e3=e1:Clone()
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_CANNOT_ATTACK)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
			-- 结束分步特殊召唤流程，完成该怪兽的特殊召唤。
			Duel.SpecialSummonComplete()
		end
	end
end
-- 过滤第二个●效果的发动条件怪兽：检查自己场上的炎属性仪式·融合·同调·超量·连接怪兽，且当前攻击力与原本攻击力不同。
function s.desfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsType(TYPE_FUSION+TYPE_RITUAL+TYPE_SYNCHRO+TYPE_XYZ+TYPE_LINK)
		and c:GetAttack()~=c:GetBaseAttack()
end
-- 第二个●效果的发动条件：检查自己怪兽区域是否存在满足条件的炎属性怪兽。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否存在至少1只满足 s.desfilter 条件的怪兽。
	return Duel.IsExistingMatchingCard(s.desfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 第二个●效果的发动合法性检查与取对象：选择场上1张卡并登记破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 检查双方场上是否存在至少1张可作为效果对象的卡片。
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向玩家显示选择提示：请选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择1张卡作为破坏对象。
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：登记1张预计破坏的目标卡（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 第二个●效果的处理：若对象卡仍与效果关联，则将其以效果破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选中的场上目标卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标卡以效果破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
