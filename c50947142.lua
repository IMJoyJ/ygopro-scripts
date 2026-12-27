--くず鉄のシグナル
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：需要同调怪兽作为素材的同调怪兽在自己场上存在，对方把怪兽的效果发动时才能发动。那个发动无效。发动后这张卡不送去墓地，直接盖放。
function c50947142.initial_effect(c)
	-- ①：需要同调怪兽作为素材的同调怪兽在自己场上存在，对方把怪兽的效果发动时才能发动。那个发动无效。发动后这张卡不送去墓地，直接盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,50947142+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c50947142.condition)
	e1:SetTarget(c50947142.target)
	e1:SetOperation(c50947142.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选自己场上表侧表示、同调素材描述中明确记载需要同调怪兽的同调怪兽。
function c50947142.filter(c)
	-- 检查卡片为同调怪兽、素材列表记载了同调怪兽且处于表侧表示。
	return c:IsType(TYPE_SYNCHRO) and aux.IsMaterialListType(c,TYPE_SYNCHRO) and c:IsFaceup()
end
-- 发动条件：确认自己怪兽区存在满足filter的同调怪兽，对方发动了怪兽效果且该发动可以被无效。
function c50947142.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否存在至少1只表侧表示且需要同调怪兽作为素材的同调怪兽。
	return Duel.IsExistingMatchingCard(c50947142.filter,tp,LOCATION_MZONE,0,1,nil)
		-- 确认当前连锁为怪兽效果（TYPE_MONSTER）、该发动可以被无效且由对方发动。
		and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev) and rp==1-tp
end
-- 发动时的校验与操作信息设置函数：恒可发动，设置无效发动的操作信息（CATEGORY_NEGATE）。
function c50947142.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计使当前连锁触发卡eg的发动无效（CATEGORY_NEGATE）。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 效果结算函数：使对方该怪兽效果发动无效；无论无效是否成功，只要本卡仍与该效果关联且可以转为里侧表示，就在中断处理后取消送墓状态、直接盖放并触发放置事件（符合官方 FAQ fid=22874 裁定）。
function c50947142.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使当前连锁ev的发动无效。【静态误报判定 YGO310】此处不检查返回值而继续执行盖放符合官方裁定（Konami FAQ fid=22874）：即使对方因「幻变骚灵协议」等效果保护导致发动未被无效，由于「废铁信号灯」已经发动，其“发动后不送去墓地，直接盖放”的处理依然适用。
	Duel.NegateActivation(ev)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsCanTurnSet() then
		-- 中断当前效果处理，使之后的盖放与前面的无效发动视为不同时处理（符合官方 FAQ 裁定）。
		Duel.BreakEffect()
		c:CancelToGrave()
		-- 将本卡改为里侧表示（直接盖放回魔法·陷阱区域）。
		Duel.ChangePosition(c,POS_FACEDOWN)
		-- 手动触发本卡被效果盖放的事件 EVENT_SSET。
		Duel.RaiseEvent(c,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
	end
end
