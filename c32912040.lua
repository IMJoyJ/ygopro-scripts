--トラミッド・マスター
-- 效果：
-- ①：1回合1次，把自己场上1张表侧表示的「三形金字塔」卡送去墓地，以场上盖放的1张卡为对象才能发动。那张卡破坏。
-- ②：对方回合1次，以自己场上1张「三形金字塔」场地魔法卡为对象才能发动。那张卡送去墓地，从卡组把和那张卡卡名不同的1张「三形金字塔」场地魔法卡发动。
function c32912040.initial_effect(c)
	-- ①：1回合1次，把自己场上1张表侧表示的「三形金字塔」卡送去墓地，以场上盖放的1张卡为对象才能发动。那张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(32912040,0))  --"场上盖放的1张卡破坏"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c32912040.descost)
	e1:SetTarget(c32912040.destg)
	e1:SetOperation(c32912040.desop)
	c:RegisterEffect(e1)
	-- ②：对方回合1次，以自己场上1张「三形金字塔」场地魔法卡为对象才能发动。那张卡送去墓地，从卡组把和那张卡卡名不同的1张「三形金字塔」场地魔法卡发动。【脚本缺陷：e2 未调用 SetCategory，遗漏了 CATEGORY_TOGRAVE；尽管 target 中已设置 SetOperationInfo(0,CATEGORY_TOGRAVE,tc,1,0,0)，但依赖 IsHasCategory(CATEGORY_TOGRAVE) 的效果判定会漏判该效果含送墓分类，应补充 e2:SetCategory(CATEGORY_TOGRAVE)】
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(32912040,1))  --"场地魔法卡发动"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCondition(c32912040.condition)
	e2:SetTarget(c32912040.target)
	e2:SetOperation(c32912040.operation)
	c:RegisterEffect(e2)
end
-- ①效果的代价过滤函数：筛选表侧表示且可作为代价送去墓地的「三形金字塔」卡
function c32912040.costfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe2) and c:IsAbleToGraveAsCost()
end
-- ①效果的代价函数：检查并选择自己场上1张表侧表示的「三形金字塔」卡作为代价送去墓地
function c32912040.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1张满足 costfilter 的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c32912040.costfilter,tp,LOCATION_ONFIELD,0,1,nil) end
	-- 向控制者提示“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己场上选择1张表侧表示且可作为代价送去墓地的「三形金字塔」卡
	local g=Duel.SelectMatchingCard(tp,c32912040.costfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
	-- 将选中的卡以代价原因送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①效果的对象过滤函数：筛选里侧表示（盖放）的卡
function c32912040.desfilter(c)
	return c:IsFacedown()
end
-- ①效果的发动检测与取对象函数：检查并从双方场上选择1张盖放的卡作为破坏对象
function c32912040.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and c32912040.desfilter(chkc) end
	-- 检查双方场上是否存在至少1张盖放且能成为效果对象的卡
	if chk==0 then return Duel.IsExistingTarget(c32912040.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向控制者提示“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场上选择1张盖放的卡作为效果对象
	local g=Duel.SelectTarget(tp,c32912040.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置操作信息：预定破坏 g 中的1张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①效果的处理函数：若对象卡仍与效果关联，则将其以效果破坏
function c32912040.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象卡以效果破坏
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ②效果的卡组过滤函数：筛选卡组中卡名与 code 不同且当前满足发动条件的「三形金字塔」场地魔法卡
function c32912040.filter(c,tp,code)
	return c:IsType(TYPE_FIELD) and c:IsSetCard(0xe2) and c:GetActivateEffect():IsActivatable(tp,true,true) and not c:IsCode(code)
end
-- ②效果的发动条件函数：限定只能在对方回合发动
function c32912040.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方
	return Duel.GetTurnPlayer()~=tp
end
-- ②效果的发动检测与取对象函数：获取自己场地区的卡，检查其是否为表侧表示、属于「三形金字塔」、可送去墓地且可成为效果对象，并确认卡组中存在不同卡名且可发动的「三形金字塔」场地魔法卡
function c32912040.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己场地区域的场地魔法卡
	local tc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
	if chkc then return false end
	if chk==0 then return tc and tc:IsFaceup() and tc:IsSetCard(0xe2) and tc:IsAbleToGrave() and tc:IsCanBeEffectTarget(e)
		-- 并且检查自己卡组中是否存在卡名与 tc 不同且可发动的「三形金字塔」场地魔法卡
		and Duel.IsExistingMatchingCard(c32912040.filter,tp,LOCATION_DECK,0,1,nil,tp,tc:GetCode()) end
	-- 将自己场地区的 tc 设为当前连锁的对象卡
	Duel.SetTargetCard(tc)
	-- 设置操作信息：预定将对象卡 tc 送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,tc,1,0,0)
end
-- ②效果的处理函数：将对象的场地魔法卡送去墓地后，从卡组选择1张与其卡名不同的「三形金字塔」场地魔法卡移到场地区发动
function c32912040.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡
	local tc=Duel.GetFirstTarget()
	-- 若对象卡仍与效果关联，则将其以效果送去墓地并判断是否成功。【脚本缺陷 / YGO402：此处调用了 Duel.SendtoGrave，但 e2 未设置 SetCategory（缺少 CATEGORY_TOGRAVE），尽管 target 中已设 SetOperationInfo；依赖 IsHasCategory(CATEGORY_TOGRAVE) 的效果判定会漏判，应为 e2 补充 e2:SetCategory(CATEGORY_TOGRAVE)】
	if tc:IsRelateToEffect(e) and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 then
		-- 向控制者提示“请选择要放置到场上的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
		-- 从自己卡组选择1张卡名与 tc 不同且可发动的「三形金字塔」场地魔法卡
		local g=Duel.SelectMatchingCard(tp,c32912040.filter,tp,LOCATION_DECK,0,1,1,nil,tp,tc:GetCode())
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			-- 将选中的场地魔法卡以表侧表示移至自己场地区域并立即适用效果
			Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
			local te=tc:GetActivateEffect()
			te:UseCountLimit(tp,1,true)
			local tep=tc:GetControler()
			local cost=te:GetCost()
			if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
			-- 触发场地魔法卡发动事件（EVENT_CHAIN_SOLVED 前的 4179255 场地发动事件），模拟卡片发动处理
			Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
		end
	end
end
