--炎の平原を駆け抜ける百獣の王
local s,id,o=GetID()
-- 初始化卡片效果，登记卡名关联卡号41463181，设置连接召唤手续与苏生限制，并注册①效果及连接素材检测赋予额外效果的机制。
function s.initial_effect(c)
	-- 登记卡片文本中记述有卡号41463181的卡名。
	aux.AddCodeList(c,41463181)
	-- 设置连接召唤手续：需要3只满足条件的怪兽作为连接素材。
	aux.AddLinkProcedure(c,s.matfilter,3,3)
	c:EnableReviveLimit()
	-- ①：只要这张卡在怪兽区域存在，场上的表侧表示怪兽变成炎属性。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e1:SetValue(ATTRIBUTE_FIRE)
	c:RegisterEffect(e1)
	-- ②：使用卡号41463181的怪兽作为连接素材把这张卡连接召唤成功的场合，赋予这张卡二速弹卡与改变攻击力的效果。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(s.condition)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
	-- 检查连接召唤这张卡时是否使用了卡号41463181的怪兽作为素材，以决定是否赋予②的额外效果。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_MATERIAL_CHECK)
	e3:SetValue(s.valcheck)
	e3:SetLabelObject(e2)
	c:RegisterEffect(e3)
end
-- 过滤条件：可作为连接素材的炎属性效果怪兽。
function s.matfilter(c)
	return c:IsLinkType(TYPE_EFFECT) and c:IsLinkAttribute(ATTRIBUTE_FIRE)
end
-- 定义②效果的触发条件函数：判断这张卡是否为连接召唤出场且连接素材检测标记为1。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK) and e:GetLabel()==1
end
-- 定义②效果的赋权处理函数：为这张卡注册获得的新诱发即时效果及客户端提示标记。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个卡名的此效果1回合只能使用1次。自己·对方的主要阶段，以对方场上1张卡为对象才能发动。那张卡回到卡组。那之后，可以选对方场上1只表侧表示的炎属性怪兽，其攻击力变成与自己墓地1只攻击力与其不同的怪兽相同。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))
	e1:SetCategory(CATEGORY_TODECK+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.tdcon)
	e1:SetTarget(s.tdtg)
	e1:SetOperation(s.tdop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))
end
-- 定义获得效果的发动条件函数：判断当前是否处于主要阶段。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否为主要阶段。
	return Duel.IsMainPhase()
end
-- 定义获得效果的目标选择函数：以对方场上1张可回到卡组的卡为对象。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsAbleToDeck() end
	-- 发动检测：检查对方场上是否存在可回到卡组或额外卡组的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 提示玩家选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 选择对方场上1张可回到卡组的卡作为效果对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息，声明将使对象卡回到卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- 过滤条件：对方场上表侧表示的炎属性怪兽，且自己墓地存在攻击力与其不同的怪兽。
function s.cfilter(c,tp)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE)
		-- 检查自己墓地是否存在与该对方怪兽攻击力不同的怪兽。
		and Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_GRAVE,0,1,nil,c:GetAttack())
end
-- 过滤条件：自己墓地中原本攻击力不为未知且当前攻击力不等于指定值的怪兽。
function s.atkfilter(c,atk)
	return c:IsType(TYPE_MONSTER) and not c:IsAttack(atk) and c:GetTextAttack()>=0
end
-- 定义获得效果的处理函数：将对象卡洗回卡组，并可随后选对方1只炎属性怪兽使其攻击力变为自己墓地1只怪兽的数值。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果指定的对象卡。
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍在场上且与连锁有联系，将其洗回卡组并确认已进入卡组或额外卡组。
	if tc:IsRelateToChain() and tc:IsOnField() and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_DECK+LOCATION_EXTRA)
		-- 检查对方怪兽区是否存在符合攻击力变更条件的表侧表示炎属性怪兽。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,0,LOCATION_MZONE,1,nil,tp)
		-- 询问玩家是否继续执行变更对方怪兽攻击力的追加处理。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 提示玩家选择对方场上表侧表示的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 从对方怪兽区选择1只符合条件的炎属性怪兽。
		local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,0,LOCATION_MZONE,1,1,nil,tp)
		local sc=g:GetFirst()
		if sc then
			-- 插入效果中断，使之后的攻击力变更视为不同时处理。
			Duel.BreakEffect()
			-- 向双方显示被选中的对方怪兽动画。
			Duel.HintSelection(g)
			-- 提示玩家选择自己墓地中用于参照攻击力的怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
			-- 从自己墓地选择1只攻击力与所选对方怪兽不同的怪兽。
			local sg=Duel.SelectMatchingCard(tp,s.atkfilter,tp,LOCATION_GRAVE,0,1,1,nil,sc:GetAttack())
			local ac=sg:GetFirst()
			-- 向双方显示所选墓地怪兽的动画。
			Duel.HintSelection(sg)
			-- 所选对方场上的炎属性怪兽的攻击力变成和所选自己墓地怪兽的攻击力相同。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(ac:GetAttack())
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e1)
		end
	end
end
-- 定义素材检查函数：读取连接素材组，判断是否包含卡号41463181的怪兽并记录标记到连接成功触发效果上。
function s.valcheck(e,c)
	local g=c:GetMaterial()
	if g:IsExists(Card.IsLinkCode,1,nil,41463181) then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end
