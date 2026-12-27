--ドレミコード・フォーマル
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己的灵摆区域有「七音服」卡存在，对方把怪兽的效果·魔法·陷阱卡发动时才能发动。从自己的额外卡组让1只表侧表示的灵摆怪兽回到卡组。那之后，以下效果适用。
-- ●自己场上的灵摆怪兽不受那个对方的效果影响。
-- ●自己的灵摆区域的卡不会被那个对方的效果破坏。
-- ●自己的灵摆区域的卡不能用那个对方的效果除外。
function c92043888.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己的灵摆区域有「七音服」卡存在，对方把怪兽的效果·魔法·陷阱卡发动时才能发动。从自己的额外卡组让1只表侧表示的灵摆怪兽回到卡组。那之后，以下效果适用。（缺陷：e1 漏设 SetCategory(CATEGORY_TODECK)，见第39行诊断）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,92043888+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c92043888.condition)
	e1:SetTarget(c92043888.target)
	e1:SetOperation(c92043888.activate)
	c:RegisterEffect(e1)
end
-- 检查卡片是否是表侧表示的「七音服」（0x162）卡
function c92043888.confilter(c)
	return c:IsFaceup() and c:IsSetCard(0x162)
end
-- 发动条件：自己灵摆区域有表侧表示「七音服」卡，且对方发动了怪兽效果或魔法·陷阱卡的发动
function c92043888.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己灵摆区域是否存在至少1张表侧表示的「七音服」卡
	return Duel.IsExistingMatchingCard(c92043888.confilter,tp,LOCATION_PZONE,0,1,nil)
		and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE)) and rp==1-tp
end
-- 检查卡片是否是额外卡组中表侧表示且可以返回卡组的灵摆怪兽
function c92043888.tdfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToDeck()
end
-- 发动时处理：检查自己额外卡组是否有可返回卡组的表侧表示灵摆怪兽，并设置回卡组操作信息
function c92043888.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查（chk==0）：确认自己额外卡组存在至少1张表侧表示的可回卡组灵摆怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c92043888.tdfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置操作信息：预计将自己额外卡组1张卡返回卡组（CATEGORY_TODECK），但注意 e1 本体漏设了 SetCategory(CATEGORY_TODECK)
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_EXTRA)
end
-- 检查卡片是否是表侧表示的灵摆怪兽/卡（用于确认场上是否仍有适用抗性的对象）
function c92043888.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end
-- 效果处理：从自己额外卡组选1只表侧表示灵摆怪兽返回卡组并洗牌，若成功回到卡组且自己场上有表侧表示灵摆卡，则隔开时点后适用三个抗性效果直到连锁结束
function c92043888.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己额外卡组选择1只表侧表示且可返回卡组的灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,c92043888.tdfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	local tc=g:GetFirst()
	-- 将选中的灵摆怪兽返回卡组并洗牌，且确认其确实位于卡组中。【真实缺陷 YGO402】发动型效果 e1 的 Operation 调用了 Duel.SendtoDeck 且 target 已设 CATEGORY_TODECK 操作信息，但 initial_effect 中漏写了 e1:SetCategory(CATEGORY_TODECK)，会影响依赖 Effect.IsHasCategory(CATEGORY_TODECK) 的判定；应在 e1 初始化处补上 e1:SetCategory(CATEGORY_TODECK)。
	if tc and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_DECK)
		-- 并检查自己场上（怪兽区与魔法陷阱区）是否存在表侧表示的灵摆卡
		and Duel.IsExistingMatchingCard(c92043888.cfilter,tp,LOCATION_ONFIELD,0,1,nil) then
		-- 中断当前效果，使之后的抗性适用处理与返回卡组视为不同时处理
		Duel.BreakEffect()
		-- ●自己场上的灵摆怪兽不受那个对方的效果影响。●自己的灵摆区域的卡不会被那个对方的效果破坏。●自己的灵摆区域的卡不能用那个对方的效果除外。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetTargetRange(LOCATION_MZONE,0)
		-- 设置 e1 的影响对象过滤条件：仅限灵摆怪兽
		e1:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_PENDULUM))
		e1:SetValue(c92043888.efilter)
		e1:SetLabelObject(re)
		-- 【真实缺陷 YGO334】e1 是通过 Duel.RegisterEffect 注册的全局效果（EFFECT_FLAG_FIELD_ONLY），ocgcore 源码（field.cpp）对其重置仅响应 RESET_PHASE 与 RESET_CHAIN，RESET_EVENT 会被引擎忽略。因同时包含 RESET_CHAIN，连锁结束时仍会正常重置，但属于无效冗余标志；应改为 e1:SetReset(RESET_CHAIN)。
		e1:SetReset(RESET_EVENT+RESET_CHAIN)
		-- 为玩家 tp 注册全局抗性效果 e1（自己怪兽区的灵摆怪兽不受对方本次连锁效果影响）
		Duel.RegisterEffect(e1,tp)
		-- 【真实缺陷 YGO334】克隆自 e1，同样继承了无效的 RESET_EVENT 标志（全局效果仅响应 RESET_PHASE / RESET_CHAIN，RESET_EVENT 会被引擎忽略）；应从修正为 RESET_CHAIN 的 e1 克隆或单独重设。
		local e2=e1:Clone()
		e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
		e2:SetTargetRange(LOCATION_PZONE,0)
		-- 为玩家 tp 注册全局抗性效果 e2（自己灵摆区域的卡不会被对方本次连锁效果破坏）
		Duel.RegisterEffect(e2,tp)
		-- 【真实缺陷 YGO334】克隆自 e2，同样继承了无效的 RESET_EVENT 标志（全局效果仅响应 RESET_PHASE / RESET_CHAIN，RESET_EVENT 会被引擎忽略）；应从修正为 RESET_CHAIN 的 e1/e2 克隆或单独重设。
		local e3=e2:Clone()
		e3:SetCode(EFFECT_CANNOT_REMOVE)
		e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e3:SetTargetRange(1,1)
		e3:SetTarget(c92043888.rmlimit)
		-- 为玩家 tp 注册全局抗性效果 e3（自己灵摆区域的卡不能被对方本次连锁效果除外）
		Duel.RegisterEffect(e3,tp)
	end
end
-- 免疫过滤函数：判断来袭效果 re 是否正是被记录的那个对方发动的效果（e:GetLabelObject()）
function c92043888.efilter(e,re)
	return re==e:GetLabelObject()
end
-- 除外限制过滤函数：禁止对方记录的那个效果将控制者为自己且位于灵摆区域的卡以效果原因除外
function c92043888.rmlimit(e,c,tp,r,re)
	return c:IsControler(e:GetHandlerPlayer()) and c:IsLocation(LOCATION_PZONE) and r&REASON_EFFECT~=0 and re and re==e:GetLabelObject()
end
