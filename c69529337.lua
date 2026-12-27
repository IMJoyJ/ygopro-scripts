--トラミッド・ダンサー
-- 效果：
-- ①：1回合1次，以自己墓地1张「三形金字塔」卡为对象才能发动。那张卡回到卡组，自己场上的岩石族怪兽的攻击力·守备力上升500。
-- ②：对方回合1次，以自己场上1张「三形金字塔」场地魔法卡为对象才能发动。那张卡送去墓地，从卡组把和那张卡卡名不同的1张「三形金字塔」场地魔法卡发动。
function c69529337.initial_effect(c)
	-- ①：1回合1次，以自己墓地1张「三形金字塔」卡为对象才能发动。那张卡回到卡组，自己场上的岩石族怪兽的攻击力·守备力上升500。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69529337,0))  --"攻守变化"
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_TODECK)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c69529337.tdtg)
	e1:SetOperation(c69529337.tdop)
	c:RegisterEffect(e1)
	-- ②：对方回合1次，以自己场上1张「三形金字塔」场地魔法卡为对象才能发动。那张卡送去墓地，从卡组把和那张卡卡名不同的1张「三形金字塔」场地魔法卡发动。【真实脚本缺陷/YGO402】e2漏写了 SetCategory(CATEGORY_TOGRAVE)，尽管target中已设置SetOperationInfo且operation会调用SendtoGrave，但Effect本身未声明CATEGORY_TOGRAVE分类。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69529337,1))  --"场地魔法卡发动"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(c69529337.condition)
	e2:SetTarget(c69529337.target)
	e2:SetOperation(c69529337.operation)
	c:RegisterEffect(e2)
end
-- ①效果对象过滤函数：筛选卡名包含「三形金字塔」（0xe2）且可以返回卡组的卡
function c69529337.tdfilter(c)
	return c:IsSetCard(0xe2) and c:IsAbleToDeck()
end
-- 攻击力·守备力强化过滤函数：筛选场上表侧表示的岩石族怪兽
function c69529337.atkfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_ROCK)
end
-- ①效果发动检查与对象选择函数：检查自己墓地有可回卡组的「三形金字塔」卡且自己场上有表侧岩石族怪兽，选择1张墓地对象
function c69529337.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c69529337.tdfilter(chkc) end
	-- 发动前检查：确认自己墓地存在至少1张可作为对象的「三形金字塔」卡
	if chk==0 then return Duel.IsExistingTarget(c69529337.tdfilter,tp,LOCATION_GRAVE,0,1,nil)
		-- 发动前检查：确认自己场上存在至少1只表侧表示的岩石族怪兽
		and Duel.IsExistingMatchingCard(c69529337.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方玩家显示提示信息：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地选择1张符合条件的「三形金字塔」卡并设为连锁对象
	local g=Duel.SelectTarget(tp,c69529337.tdfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置连锁操作信息：本次效果将执行返回卡组（CATEGORY_TODECK）操作，目标数量为1
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- ①效果处理函数：将对象卡洗回卡组（或额外卡组）后，使自己场上全部表侧表示岩石族怪兽的攻击力·守备力上升500
function c69529337.tdop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的墓地对象卡
	local tc=Duel.GetFirstTarget()
	-- 确认对象仍与效果有联系，将其以效果洗回卡组并检查其是否已回到卡组或额外卡组
	if tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
		-- 获取自己场上全部表侧表示的岩石族怪兽
		local g=Duel.GetMatchingGroup(c69529337.atkfilter,tp,LOCATION_MZONE,0,nil)
		local sc=g:GetFirst()
		while sc do
			-- 创建并赋予单个岩石族怪兽攻击力上升500、守备力上升500的永续效果（不会无效，标准重置）
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(500)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_UPDATE_DEFENSE)
			sc:RegisterEffect(e2)
			sc=g:GetNext()
		end
	end
end
-- ②效果卡组检索过滤函数：筛选卡组中卡名包含「三形金字塔」（0xe2）、可发动且与原场地魔法卡名不同的场地魔法卡
function c69529337.filter(c,tp,code)
	return c:IsType(TYPE_FIELD) and c:IsSetCard(0xe2) and c:GetActivateEffect():IsActivatable(tp,true,true) and not c:IsCode(code)
end
-- ②效果发动条件：判断当前是否为对方回合
function c69529337.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 比较当前回合玩家是否不是效果发动方tp
	return Duel.GetTurnPlayer()~=tp
end
-- ②效果发动检查与对象设置函数：检查自己场地区域的卡是否为表侧「三形金字塔」场地魔法且可送墓并成为对象，同时卡组有不同卡名的可发动「三形金字塔」场地魔法
function c69529337.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己场地区域当前的场地魔法卡
	local tc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
	if chkc then return false end
	if chk==0 then return tc and tc:IsFaceup() and tc:IsSetCard(0xe2) and tc:IsAbleToGrave() and tc:IsCanBeEffectTarget(e)
		-- 发动前检查：确认卡组存在至少1张可发动且与当前场地魔法卡名不同的「三形金字塔」场地魔法卡
		and Duel.IsExistingMatchingCard(c69529337.filter,tp,LOCATION_DECK,0,1,nil,tp,tc:GetCode()) end
	-- 将自己场上的「三形金字塔」场地魔法卡设为连锁对象
	Duel.SetTargetCard(tc)
	-- 设置连锁操作信息：本次效果将把目标场地魔法卡送去墓地（CATEGORY_TOGRAVE）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,tc,1,0,0)
end
-- ②效果处理函数：将目标场地魔法卡送去墓地，然后从卡组把1张卡名不同的「三形金字塔」场地魔法卡直接发动到场地区域
function c69529337.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的场地魔法卡对象
	local tc=Duel.GetFirstTarget()
	-- 【真实脚本缺陷/YGO402】检查目标仍与效果有联系并将其以效果送去墓地（REASON_EFFECT），若成功送墓则继续从卡组发动新场地。注意：e2注册时漏写了 e2:SetCategory(CATEGORY_TOGRAVE)，可能导致依赖 Effect Category 的判定无法识别该效果包含送去墓地。
	if tc:IsRelateToEffect(e) and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 then
		-- 向发动方玩家显示提示信息：请选择要放置到场上的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
		-- 让玩家从卡组选择1张与已送墓场地魔法卡名不同的可发动「三形金字塔」场地魔法卡
		local g=Duel.SelectMatchingCard(tp,c69529337.filter,tp,LOCATION_DECK,0,1,1,nil,tp,tc:GetCode())
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			-- 将选择的场地魔法卡表侧正面移动到自己的场地区域并立即适用效果
			Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
			local te=tc:GetActivateEffect()
			te:UseCountLimit(tp,1,true)
			local tep=tc:GetControler()
			local cost=te:GetCost()
			if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
			-- 手动触发场地魔法卡发动事件（4179255）以通知其他连锁或监听效果
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		end
	end
end
