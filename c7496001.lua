--スプリガンズ・ブーティー
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上的表侧表示的超量怪兽因效果从场上离开的场合，以对方场上1只效果怪兽为对象才能发动。这个回合，那只效果怪兽不能把场上发动的效果发动。
-- ②：把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。从自己的卡组·墓地把1张「大沙海 黄金戈尔工达」发动。
function c7496001.initial_effect(c)
	-- 记录此卡效果文本中记载了「大沙海 黄金戈尔工达」（60884672）的卡名。
	aux.AddCodeList(c,60884672)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己场上的表侧表示的超量怪兽因效果从场上离开的场合，以对方场上1只效果怪兽为对象才能发动。这个回合，那只效果怪兽不能把场上发动的效果发动。（注意：actg的chkc分支漏写chkc:IsControler(1-tp)，存在对象转移校验缺陷）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(7496001,0))
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetCountLimit(1,7496001)
	e2:SetCondition(c7496001.actcon)
	e2:SetTarget(c7496001.actg)
	e2:SetOperation(c7496001.actop)
	c:RegisterEffect(e2)
	-- ②：把魔法与陷阱区域的表侧表示的这张卡送去墓地才能发动。从自己的卡组·墓地把1张「大沙海 黄金戈尔工达」发动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(7496001,1))
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,7496002)
	e3:SetCost(c7496001.afcost)
	e3:SetTarget(c7496001.aftg)
	e3:SetOperation(c7496001.afop)
	c:RegisterEffect(e3)
end
-- 过滤因效果从自己怪兽区表侧表示离场的超量怪兽。
function c7496001.actfilter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp)
		and c:IsReason(REASON_EFFECT) and c:GetPreviousTypeOnField()&TYPE_XYZ~=0
end
-- 检查本次离场事件卡片组eg中是否存在满足actfilter的卡，即自己场上的表侧表示超量怪兽因效果离场。
function c7496001.actcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c7496001.actfilter,1,nil,tp)
end
-- 过滤表侧表示的效果怪兽。
function c7496001.cfilter(c)
	return c:IsType(TYPE_EFFECT) and c:IsFaceup()
end
-- ①效果的发动检测与取对象函数：校验已选对象合法性（此处chkc缺少控制者限定，属缺陷），检查对方怪兽区是否存在可取对象的表侧表示效果怪兽并让发动方选择1只作为对象。
function c7496001.actg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实缺陷/YGO304] 对象转移校验if chkc then缺少chkc:IsControler(1-tp)限定，与同函数chk==0及SelectTarget仅限对方怪兽区(0,LOCATION_MZONE)矛盾；当对象被转移效果改指自己场上的表侧效果怪兽时会错误通过校验，应补充and chkc:IsControler(1-tp)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c7496001.cfilter(chkc) end
	-- 发动合法性检查：确认对方怪兽区至少存在1只可成为对象的表侧表示效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(c7496001.cfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动方显示提示信息“请选择要变成不能发动效果的怪兽”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(7496001,2))  --"请选择要变成不能发动效果的怪兽"
	-- 让发动方从对方怪兽区选择1只满足cfilter的效果怪兽作为本次连锁的对象。
	Duel.SelectTarget(tp,c7496001.cfilter,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ①效果的处理函数：获取对象怪兽，若仍与效果关联则赋予其直到回合结束不能发动效果的限制。
function c7496001.actop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 那个回合，那只效果怪兽不能把场上发动的效果发动。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_TRIGGER)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1,true)
	end
end
-- ②效果的代价函数：检查表侧表示的这张卡能否作为代价送去墓地，并将其送去墓地。
function c7496001.afcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将这张卡作为发动代价送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤卡组·墓地中卡号为60884672（「大沙海 黄金戈尔工达」）且其发动效果在当前条件下可被玩家tp无视发动限制/地域限制发动的卡。
function c7496001.affilter(c,tp)
	return c:IsCode(60884672) and c:GetActivateEffect() and c:GetActivateEffect():IsActivatable(tp,true,true)
end
-- ②效果的发动检测函数：检查卡组或墓地是否存在可发动的「大沙海 黄金戈尔工达」。
function c7496001.aftg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己卡组或墓地至少存在1张满足affilter的「大沙海 黄金戈尔工达」。
	if chk==0 then return Duel.IsExistingMatchingCard(c7496001.affilter,tp,LOCATION_GRAVE+LOCATION_DECK,0,1,nil,tp) end
end
-- ②效果的处理函数：从自己卡组或墓地（受王家长眠之谷限制）选1张「大沙海 黄金戈尔工达」直接置入场上并执行其发动流程。
function c7496001.afop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动方显示提示信息“请选择要放置到场上的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 让发动方从自己卡组·墓地中（应用王家长眠之谷过滤器）选择1张满足affilter的卡。
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c7496001.affilter),tp,LOCATION_GRAVE+LOCATION_DECK,0,1,1,nil,tp):GetFirst()
	if tc then
		local field=tc:IsType(TYPE_FIELD)
		if field then
			-- 获取自己场地区域现有的场地魔法卡。
			local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
			if fc then
				-- 若自己场地区域已有场地魔法卡，先将其以规则原因送去墓地。
				Duel.SendtoGrave(fc,REASON_RULE)
				-- 中断当前效果处理，使旧场地魔法卡送墓与新场地魔法卡放置视为不同时处理。
				Duel.BreakEffect()
			end
			-- 将选中的场地魔法卡以表侧表示移动到自己的场地区域并立刻适用其效果。
			Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		else
			-- 若不是场地魔法卡，则以表侧表示移动到自己的魔法与陷阱区域并立刻适用其效果。
			Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		end
		local te=tc:GetActivateEffect()
		te:UseCountLimit(tp,1,true)
		local tep=tc:GetControler()
		local cost=te:GetCost()
		if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
		if field then
			-- 触发场地魔法卡发动事件（4179255），通知依赖场地魔法发动的相关效果。
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		end
	end
end
