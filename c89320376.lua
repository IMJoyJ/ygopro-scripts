--星遺物の傀儡
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：以自己场上1只里侧表示怪兽为对象才能发动。那只怪兽变成表侧攻击表示或者表侧守备表示。
-- ②：让自己墓地1只「机怪虫」怪兽回到卡组，以自己场上1只表侧表示怪兽为对象才能发动。那只怪兽变成里侧守备表示。
function c89320376.initial_effect(c)
	-- 卡片发动处理：允许空发或在发动同时直接选择适用①或②的其中一个效果
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c89320376.target)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：以自己场上1只里侧表示怪兽为对象才能发动。那只怪兽变成表侧攻击表示或者表侧守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_POSITION)
	e2:SetDescription(aux.Stringid(89320376,0))  --"里侧表示怪兽变成表侧表示"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCost(c89320376.cost)
	e2:SetTarget(c89320376.postg1)
	e2:SetOperation(c89320376.posop1)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetDescription(aux.Stringid(89320376,1))  --"表侧表示怪兽变成里侧表示"
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e3:SetCost(c89320376.poscost)
	e3:SetTarget(c89320376.postg2)
	e3:SetOperation(c89320376.posop2)
	c:RegisterEffect(e3)
end
-- ①②共用的1回合1次誓约计数检查与登记函数
function c89320376.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合是否尚未使用过「星遗物的傀儡」的①或②效果
	if chk==0 then return Duel.GetFlagEffect(tp,89320376)==0 end
	-- 为玩家登记本回合内有效的已使用标志，限制同名卡①②效果1回合只能发动其中1个
	Duel.RegisterFlagEffect(tp,89320376,RESET_PHASE+PHASE_END,0,1)
end
-- 卡片发动时的对象校验与分支选择：若发动时条件满足且玩家选择同时适用效果，则选择①或②并执行对应的代价、取对象与操作绑定
function c89320376.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		if e:GetLabel()==0 then
			return c89320376.postg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
		else
			return c89320376.postg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
		end
	end
	if chk==0 then return true end
	local b1=c89320376.cost(e,tp,eg,ep,ev,re,r,rp,0) and c89320376.postg1(e,tp,eg,ep,ev,re,r,rp,0)
	local b2=c89320376.poscost(e,tp,eg,ep,ev,re,r,rp,0) and c89320376.postg2(e,tp,eg,ep,ev,re,r,rp,0)
	-- 若①或②任一效果可发动，询问玩家是否在卡片发动的同时直接发动效果（94为系统提示“是否发动效果”）
	if (b1 or b2) and Duel.SelectYesNo(tp,94) then
		local op=0
		if b1 and b2 then
			-- ①和②都可发动时，让玩家在两者之间选择1个
			op=Duel.SelectOption(tp,aux.Stringid(89320376,0),aux.Stringid(89320376,1))  --"里侧表示怪兽变成表侧表示/表侧表示怪兽变成里侧表示"
		elseif b1 then
			-- 仅①可发动时，确认选择①效果（里侧表示怪兽变成表侧表示）
			op=Duel.SelectOption(tp,aux.Stringid(89320376,0))  --"里侧表示怪兽变成表侧表示"
		else
			-- 仅②可发动时，确认选择②效果（表侧表示怪兽变成里侧表示）并偏移序号为1
			op=Duel.SelectOption(tp,aux.Stringid(89320376,1))+1  --"表侧表示怪兽变成里侧表示"
		end
		e:SetLabel(op)
		e:SetProperty(EFFECT_FLAG_CARD_TARGET)
		if op==0 then
			c89320376.cost(e,tp,eg,ep,ev,re,r,rp,1)
			c89320376.postg1(e,tp,eg,ep,ev,re,r,rp,1)
			e:SetOperation(c89320376.posop1)
		else
			c89320376.poscost(e,tp,eg,ep,ev,re,r,rp,1)
			c89320376.postg2(e,tp,eg,ep,ev,re,r,rp,1)
			e:SetOperation(c89320376.posop2)
		end
	else
		e:SetProperty(0)
		e:SetOperation(nil)
	end
end
-- ①效果的取对象与校验函数：检查并选择自己场上1只里侧表示怪兽，登记改变表示形式操作信息
function c89320376.postg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFacedown() end
	-- 发动条件检查：确认自己怪兽区是否存在至少1只可作为对象的里侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFacedown,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家提示选择要改变表示形式的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让发动玩家选择自己怪兽区的1只里侧表示怪兽作为对象
	local g=Duel.SelectTarget(tp,Card.IsFacedown,tp,LOCATION_MZONE,0,1,1,nil)
	e:SetLabel(0)
	-- 登记本次发动将改变所选对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
-- ①效果结算函数：若对象仍在场且为里侧表示，让玩家选择变成表侧攻击表示或表侧守备表示
function c89320376.posop1(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFacedown() then
		local pos1=0
		if not tc:IsPosition(POS_FACEUP_ATTACK) then pos1=pos1+POS_FACEUP_ATTACK end
		if not tc:IsPosition(POS_FACEUP_DEFENSE) then pos1=pos1+POS_FACEUP_DEFENSE end
		-- 让玩家在可用的表侧表示形式（表侧攻击/表侧守备）中选择1种
		local pos2=Duel.SelectPosition(tp,tc,pos1)
		-- 将对象怪兽变更为玩家所选的表侧表示形式
		Duel.ChangePosition(tc,pos2)
	end
end
-- ②效果代价素材过滤函数：检查是否为墓地中可返回卡组的「机怪虫」怪兽
function c89320376.cfilter(c)
	-- 【真实缺陷/YGO352】cfilter 仅被 poscost 调用且后续执行 `Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)`，但此处使用了非代价谓词 `IsAbleToDeck()` 而非 `IsAbleToDeckAsCost()`。实际影响：未能正确调用 ocgcore 的 `is_capable_cost_to_deck` 代价判定，在区分效果/代价回卡组限制的场景下可能出现误判。正确写法应改用 `c:IsAbleToDeckAsCost()`。
	return c:IsSetCard(0x104) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- ②效果代价函数：检查本回合未使用限制及墓地是否存在满足条件的「机怪虫」怪兽，支付时将1只洗回卡组
function c89320376.poscost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return c89320376.cost(e,tp,eg,ep,ev,re,r,rp,0)
		-- 检查自己墓地是否存在至少1只符合代价要求的「机怪虫」怪兽
		and Duel.IsExistingMatchingCard(c89320376.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动玩家提示选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动玩家从自己墓地选择1只符合条件的「机怪虫」怪兽
	local g=Duel.SelectMatchingCard(tp,c89320376.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 对被选中作为代价返回的墓地怪兽进行提示展示
	Duel.HintSelection(g)
	-- 以代价原因将所选「机怪虫」怪兽返回卡组并洗牌，随后登记本回合使用次数
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
	c89320376.cost(e,tp,eg,ep,ev,re,r,rp,1)
end
-- ②效果对象怪兽过滤函数：检查怪兽是否为表侧表示且可以变成里侧守备表示
function c89320376.posfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
-- ②效果取对象与校验函数：检查并选择自己场上1只表侧表示怪兽作为对象，登记改变表示形式操作信息
function c89320376.postg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】对象转移校验 `if chkc then` 缺少自己控制者限定 `chkc:IsControler(tp)`，与卡文②「以自己场上1只表侧表示怪兽为对象」以及同函数单侧 `IsExistingTarget(..., LOCATION_MZONE, 0, ...)` 不一致。实际影响：被「暗迁士·霸王」等转移对象效果处理时，可能将对象错误转移到对方场上的表侧怪兽。正确写法应补上 `chkc:IsControler(tp)`。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c89320376.posfilter(chkc) end
	-- 发动条件检查：确认自己怪兽区是否存在至少1只可变为里侧表示的表侧怪兽
	if chk==0 then return Duel.IsExistingTarget(c89320376.posfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家提示选择要改变表示形式的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让发动玩家选择自己怪兽区的1只可变为里侧表示的表侧怪兽作为对象
	local g=Duel.SelectTarget(tp,c89320376.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
	e:SetLabel(1)
	-- 登记本次发动将改变所选对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,1,0,0)
end
-- ②效果结算函数：若对象仍在场且为表侧表示，将其变成里侧守备表示
function c89320376.posop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 将对象怪兽变更为里侧守备表示
		Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
	end
end
