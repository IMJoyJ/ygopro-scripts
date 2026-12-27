--クロノダイバー・リダン
-- 效果：
-- 4星怪兽×2
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：自己·对方的准备阶段才能发动。把对方卡组最上面的卡作为这张卡的超量素材。
-- ②：自己·对方回合可以发动。这张卡的超量素材最多3种类（怪兽·魔法·陷阱）取除。那之后，那些种类的以下效果适用。
-- ●怪兽：这张卡直到结束阶段除外。
-- ●魔法：自己抽1张。
-- ●陷阱：对方场上1张表侧表示卡回到卡组最上面。
local s,id,o=GetID()
-- 初始化卡片效果：设置超量召唤限制与素材条件，并注册①补充超量素材效果和②取除超量素材适用效果。
function c55285840.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加超量召唤手续：使用4星怪兽×2进行超量召唤。
	aux.AddXyzProcedure(c,nil,4,2)
	-- ①：自己·对方的准备阶段才能发动。把对方卡组最上面的卡作为这张卡的超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55285840,0))  --"补充超量素材"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(c55285840.mattg)
	e1:SetOperation(c55285840.matop)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合可以发动。这张卡的超量素材最多3种类（怪兽·魔法·陷阱）取除。那之后，那些种类的以下效果适用。●怪兽：这张卡直到结束阶段除外。●魔法：自己抽1张。●陷阱：对方场上1张表侧表示卡回到卡组最上面。（注意：e2仅设置了CATEGORY_DRAW，未补齐CATEGORY_REMOVE/CATEGORY_TODECK，且第93行RaiseSingleEvent缺少配套RaiseEvent）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55285840,1))  --"取除超量素材"
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,55285840)
	e2:SetTarget(c55285840.target)
	e2:SetOperation(c55285840.operation)
	c:RegisterEffect(e2)
end
-- 效果①的发动检测与目标函数：检查自身是否为超量怪兽以及对方卡组是否有卡，并向对方提示发动了该效果。
function c55285840.mattg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认这张卡仍为超量怪兽且对方卡组至少有1张卡。
	if chk==0 then return e:GetHandler():IsType(TYPE_XYZ) and Duel.GetFieldGroupCount(1-tp,LOCATION_DECK,0)>0 end
	-- 向对方玩家发送提示，显示发动了「补充超量素材」效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- 效果①的处理函数：取对方卡组最上面1张卡，如果这张卡仍在场上且与效果有联系，则不洗切卡组地将该卡作为超量素材重叠；不能作为超量素材时送去墓地。
function c55285840.matop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方卡组最上面的1张卡。
	local g=Duel.GetDecktopGroup(1-tp,1)
	if c:IsRelateToEffect(e) and g:GetCount()==1 then
		local tc=g:GetFirst()
		-- 禁止下一次操作触发卡组洗切检测，以保持对方卡组顺序。
		Duel.DisableShuffleCheck()
		if tc:IsCanOverlay() then
			-- 将获取的对方卡组顶端的卡作为这张卡的超量素材叠放。
			Duel.Overlay(c,g)
		else
			-- 若该卡无法作为超量素材，则以规则原因送去墓地。
			Duel.SendtoGrave(g,REASON_RULE)
		end
	end
end
-- 过滤函数：筛选表侧表示且可以返回卡组的卡。
function c55285840.tgfilter(c)
	return c:IsFaceup() and c:IsAbleToDeck()
end
-- 效果②的发动检测函数：检查这张卡能否通过效果取除至少1个超量素材，且存在至少1种满足对应适用条件的素材（怪兽/魔法/陷阱）。
function c55285840.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		if not c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) then return false end
		local g=c:GetOverlayGroup()
		if g:IsExists(Card.IsType,1,nil,TYPE_MONSTER)
			and c:IsAbleToRemove() then return true end
		if g:IsExists(Card.IsType,1,nil,TYPE_SPELL)
			-- 若超量素材中存在魔法卡，则检查自己能否抽1张卡，满足则允许发动。
			and Duel.IsPlayerCanDraw(tp,1) then return true end
		if g:IsExists(Card.IsType,1,nil,TYPE_TRAP)
			-- 若超量素材中存在陷阱卡，则检查对方场上是否存在表侧表示且可回卡组的卡，满足则允许发动。
			and Duel.IsExistingMatchingCard(c55285840.tgfilter,tp,0,LOCATION_ONFIELD,1,nil) then return true end
		return false
	end
	-- 向对方玩家发送提示，显示发动了「取除超量素材」效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- 组合校验函数：保证所选的取除素材中怪兽、魔法、陷阱各最多1张。
function c55285840.check(g)
	return g:FilterCount(Card.IsType,nil,TYPE_MONSTER)<=1
		and g:FilterCount(Card.IsType,nil,TYPE_SPELL)<=1
		and g:FilterCount(Card.IsType,nil,TYPE_TRAP)<=1
end
-- 效果②的处理函数：根据当前可适用的条件汇总候选超量素材，选择最多3种不同种类取除，再按怪兽、魔法、陷阱顺序依次适用对应效果。
function c55285840.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) then return end
	local g=c:GetOverlayGroup()
	local tg=Group.CreateGroup()
	if c:IsAbleToRemove() then
		tg:Merge(g:Filter(Card.IsType,nil,TYPE_MONSTER))
	end
	-- 如果自己当前可以抽1张卡，则将魔法卡超量素材加入可选择取除的候选组。
	if Duel.IsPlayerCanDraw(tp,1) then
		tg:Merge(g:Filter(Card.IsType,nil,TYPE_SPELL))
	end
	-- 如果对方场上存在表侧表示且可返回卡组的卡，则将陷阱卡超量素材加入可选择取除的候选组。
	if Duel.IsExistingMatchingCard(c55285840.tgfilter,tp,0,LOCATION_ONFIELD,1,nil) then
		tg:Merge(g:Filter(Card.IsType,nil,TYPE_TRAP))
	end
	-- 提示自己玩家选择要取除的超量素材。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)  --"请选择要取除的超量素材"
	local sg=tg:SelectSubGroup(tp,c55285840.check,false,1,3)
	if not sg then return end
	-- 将选中的超量素材以效果原因送去墓地（实现取除超量素材）。注：[YGO402]静态分析提示缺少CATEGORY_TOGRAVE，但此处系取除超量素材的常规实现，通常不设CATEGORY_TOGRAVE。
	Duel.SendtoGrave(sg,REASON_EFFECT)
	-- 【静态缺陷 YGO365】手动触发单体EVENT_DETACH_MATERIAL但缺少配套的全局事件Duel.RaiseEvent(c,EVENT_DETACH_MATERIAL,...)，且r/rp/ep/ev全传0；在ocgcore的operations.cpp中，SendtoGrave移走超量素材已在GLOBALFLAG_DETACH_EVENT开启时自动触发单体与全局事件，此处手动仅发单体事件既可能重复触发单体事件，又在全局标志未开时导致监听全局去除超量素材事件的效果无法触发。
	Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)
	if sg:IsExists(Card.IsType,1,nil,TYPE_MONSTER) then
		-- 中断当前效果处理，使取除素材与后续●怪兽效果视为不同时处理。
		Duel.BreakEffect()
		-- 将这张卡暂时除外；若除外成功且自身原本卡名为「时间潜行者·表盘修复师」，则准备注册结束阶段返回的延时效果。
		if Duel.Remove(c,0,REASON_EFFECT+REASON_TEMPORARY)~=0 and c:GetOriginalCode()==id then
			-- ●怪兽：这张卡直到结束阶段除外。●魔法：自己抽1张。●陷阱：对方场上1张表侧表示卡回到卡组最上面。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetReset(RESET_PHASE+PHASE_END)
			e1:SetLabelObject(c)
			e1:SetCountLimit(1)
			e1:SetOperation(c55285840.retop)
			-- 在当前回合注册于结束阶段将这张卡返回场上的连续效果。
			Duel.RegisterEffect(e1,tp)
		end
	end
	if sg:IsExists(Card.IsType,1,nil,TYPE_SPELL) then
		-- 中断当前效果处理，使前面的处理与抽卡视为不同时处理。
		Duel.BreakEffect()
		-- 自己从卡组抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
	if sg:IsExists(Card.IsType,1,nil,TYPE_TRAP) then
		-- 中断当前效果处理，使前面的处理与返回卡组视为不同时处理。
		Duel.BreakEffect()
		-- 提示自己玩家选择要返回对方卡组最上面的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 从对方场上选择1张表侧表示且可以返回卡组的卡。
		local dg=Duel.SelectMatchingCard(tp,c55285840.tgfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
		-- 将选中的对方场上表侧表示卡以效果原因返回其持有者卡组最上面。注：[YGO402]e2:SetCategory仅设置了CATEGORY_DRAW，漏写了CATEGORY_TODECK（怪兽素材分支的临时除外也未包含CATEGORY_REMOVE），会影响仅检查e:GetCategory()的效果判定或AI。
		Duel.SendtoDeck(dg,nil,SEQ_DECKTOP,REASON_EFFECT)
	end
end
-- 结束阶段回归处理函数：将LabelObject记录的这张卡返回场上。
function c55285840.retop(e,tp,eg,ep,ev,re,r,rp)
	-- 把暂时除外的这张卡返回到场上。
	Duel.ReturnToField(e:GetLabelObject())
end
