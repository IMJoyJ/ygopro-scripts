--レッド・リブート
-- 效果：
-- 这张卡也能把基本分支付一半从手卡发动。
-- ①：对方把陷阱卡发动时才能发动。那个发动无效，那张卡直接盖放。那之后，对方可以从卡组把1张陷阱卡在自身的魔法与陷阱区域盖放。这张卡的发动后，直到回合结束时对方不能把陷阱卡发动。
function c23002292.initial_effect(c)
	-- ①：对方把陷阱卡发动时才能发动。那个发动无效，那张卡直接盖放。那之后，对方可以从卡组把1张陷阱卡在自身的魔法与陷阱区域盖放。（注：第44行存在YGO126真缺陷，HINT_SELECTMSG发给了tp而非实际选卡的1-tp）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c23002292.condition)
	e1:SetTarget(c23002292.target)
	e1:SetOperation(c23002292.activate)
	c:RegisterEffect(e1)
	-- 这张卡也能把基本分支付一半从手卡发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e2:SetCost(c23002292.cost)
	e2:SetDescription(aux.Stringid(23002292,1))  --"适用「红色重启」的效果来发动"
	c:RegisterEffect(e2)
end
-- ①效果发动条件：连锁的发动者是对方、该效果属于卡片的发动（EFFECT_TYPE_ACTIVATE）、发动时效果种类为陷阱卡，且该连锁可以被无效。
function c23002292.condition(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE)
		-- 检查当前发动的效果是否为陷阱卡的发动，且满足Duel.IsChainNegatable(ev)可被无效。
		and re:IsActiveType(TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
-- 从手卡发动时的附加代价处理：chk==0时允许发动，实际执行时支付当前基本分的一半（向下取整）。
function c23002292.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 让玩家tp支付当前LP一半（math.floor(Duel.GetLP(tp)/2)）作为基本分代价。
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
end
-- 定义从卡组筛选陷阱卡的过滤器：卡片类型为陷阱卡且无视区域格子限制可被盖放（IsSSetable(true)）。
function c23002292.setfilter(c)
	return c:IsType(TYPE_TRAP) and c:IsSSetable(true)
end
-- ①效果的对象与操作信息处理：发动本身无需额外条件，并登记针对eg中1张卡的无效发动信息（CATEGORY_NEGATE）。
function c23002292.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向引擎登记本连锁将对发动中的那1张陷阱卡执行发动无效处理（CATEGORY_NEGATE）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- ①效果处理：无效对方陷阱卡发动后，若仍在连锁关联中且可转里侧，则取消送墓、直接盖放并触发EVENT_SSET；随后对方可从卡组选1张陷阱卡盖放（第44行存在提示玩家写错的YGO126真缺陷）；最后若本卡是作为陷阱发动，则追加直到回合结束时对方不能发动陷阱卡的限制。
function c23002292.activate(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 尝试无效第ev环的发动，并在无效成功、原陷阱卡仍与自身连锁关联且能转为里侧表示时进入盖放分支。
	if Duel.NegateActivation(ev) and rc:IsRelateToEffect(re) and rc:IsCanTurnSet() then
		rc:CancelToGrave()
		-- 将刚刚无效发动的原陷阱卡直接转为里侧表示盖放（POS_FACEDOWN）。
		Duel.ChangePosition(rc,POS_FACEDOWN)
		-- 手动抛出EVENT_SSET时点，告知引擎该卡已因效果被重新盖放（原因玩家与事件玩家记为tp）。
		Duel.RaiseEvent(rc,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
		-- 获取对方（1-tp）卡组中所有满足setfilter（可盖放的陷阱卡）的卡片组。
		local g=Duel.GetMatchingGroup(c23002292.setfilter,tp,0,LOCATION_DECK,nil)
		-- 若对方卡组存在可盖放的陷阱卡且对方魔陷区有空位，则询问对方（1-tp）是否从卡组盖放1张陷阱卡。
		if g:GetCount()>0 and Duel.GetLocationCount(1-tp,LOCATION_SZONE)>0 and Duel.SelectYesNo(1-tp,aux.Stringid(23002292,0)) then  --"是否从卡组盖放陷阱卡？"
			-- 【真缺陷/YGO126】提示玩家参数写错：据ocgcore libduel.cpp:3773-3778，HINT_SELECTMSG不会翻转玩家ID，会直接把提示写入last_select_hint[tp]并发送MSG_HINT给tp；但上一行SelectYesNo、下一行g:Select与Duel.SSet全由对立玩家1-tp操作，导致实际选卡的对方收不到「请选择要盖放的卡」提示而我方收到错误缓存。应改为Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SET)。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
			local sg=g:Select(1-tp,1,1,nil)
			-- 将对方从卡组选中的那1张陷阱卡盖放到对方（1-tp）的魔法与陷阱区域。
			Duel.SSet(1-tp,sg:GetFirst())
		end
	end
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡的发动后，直到回合结束时对方不能把陷阱卡发动。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetValue(c23002292.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 在Duel中为tp注册该全局场地效果，限制对立玩家（TargetRange(0,1)）直到回合结束时不能发动陷阱卡。
	Duel.RegisterEffect(e1,tp)
end
-- 限制判定函数：当尝试处理的效果属于陷阱卡且为卡片的发动（EFFECT_TYPE_ACTIVATE）时返回true予以禁止。
function c23002292.aclimit(e,re,tp)
	return re:GetHandler():IsType(TYPE_TRAP) and re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
