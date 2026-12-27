--マジック・クロニクル
-- 效果：
-- ①：把手卡全部送去墓地才能把这张卡发动。从卡组把5张魔法·陷阱卡除外。
-- ②：每次对方把魔法卡发动，给这张卡放置1个年代记指示物。
-- ③：把这张卡2个年代记指示物取除才能发动。对方从这张卡的效果除外的卡之中选1张。自己把那张卡加入手卡。
-- ④：魔法与陷阱区域的表侧表示的这张卡从场上离开时，自己受到这张卡的效果除外中的卡数量×500伤害。
function c74402414.initial_effect(c)
	c:EnableCounterPermit(0x25)
	local g=Group.CreateGroup()
	g:KeepAlive()
	-- ①：把手卡全部送去墓地才能把这张卡发动。从卡组把5张魔法·陷阱卡除外。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c74402414.cost)
	e1:SetTarget(c74402414.target)
	e1:SetOperation(c74402414.activate)
	e1:SetLabelObject(g)
	c:RegisterEffect(e1)
	-- ②：每次对方把魔法卡发动，给这张卡放置1个年代记指示物。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetCode(EVENT_CHAINING)
	e0:SetRange(LOCATION_SZONE)
	-- 在连锁发动时调用aux.chainreg给这张卡注册标记，用于确认对方发动魔法卡时这张卡已在场上表侧存在
	e0:SetOperation(aux.chainreg)
	c:RegisterEffect(e0)
	-- ②：每次对方把魔法卡发动，给这张卡放置1个年代记指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_SZONE)
	e2:SetOperation(c74402414.ctop)
	c:RegisterEffect(e2)
	-- ③：把这张卡2个年代记指示物取除才能发动。对方从这张卡的效果除外的卡之中选1张。自己把那张卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(74402414,0))  --"加入手卡"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(c74402414.thcost)
	e3:SetTarget(c74402414.thtg)
	e3:SetOperation(c74402414.thop)
	e3:SetLabelObject(g)
	c:RegisterEffect(e3)
	-- ④：魔法与陷阱区域的表侧表示的这张卡从场上离开时，记录这张卡的效果除外中的卡数量
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_LEAVE_FIELD_P)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetOperation(c74402414.checkop)
	e4:SetLabelObject(g)
	c:RegisterEffect(e4)
	-- ④：魔法与陷阱区域的表侧表示的这张卡从场上离开时，自己受到这张卡的效果除外中的卡数量×500伤害。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e5:SetCode(EVENT_LEAVE_FIELD)
	e5:SetOperation(c74402414.damop)
	e5:SetLabelObject(e4)
	c:RegisterEffect(e5)
end
c74402414.mentioned_counter={
	[0x25]=true,
}
-- 发动①效果的代价函数：检查除这张卡外的所有手卡能否送去墓地，并将它们全部送去墓地
function c74402414.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己手卡中除正在发动的这张卡以外的所有卡
	local hg=Duel.GetMatchingGroup(nil,tp,LOCATION_HAND,0,e:GetHandler())
	if chk==0 then return hg:GetCount()>0 and hg:FilterCount(Card.IsAbleToGraveAsCost,nil)==hg:GetCount() end
	-- 作为发动代价将上述手卡全部送去墓地
	Duel.SendtoGrave(hg,REASON_COST)
end
-- 过滤函数：筛选可以除外的魔法·陷阱卡
function c74402414.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToRemove()
end
-- 发动①效果的对象/信息函数：检查卡组是否存在至少5张可除外的魔法·陷阱卡并设置除外操作信息
function c74402414.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否有至少5张满足条件的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c74402414.filter,tp,LOCATION_DECK,0,5,nil) end
	-- 设置本次连锁从自己卡组除外5张卡的操作信息（CATEGORY_REMOVE）
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,5,tp,LOCATION_DECK)
end
-- 发动①效果的处理函数：从卡组选5张魔法·陷阱卡表侧除外并记录标记到Group中
function c74402414.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己卡组中所有可除外的魔法·陷阱卡
	local g=Duel.GetMatchingGroup(c74402414.filter,tp,LOCATION_DECK,0,nil)
	if g:GetCount()<5 then return end
	-- 提示自己玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local rg=g:Select(tp,5,5,nil)
	-- 将选中的5张魔法·陷阱卡以表侧表示效果除外【静态诊断YGO402真实缺陷：e1的target已设置SetOperationInfo(0,CATEGORY_REMOVE,...)且本行执行Duel.Remove，但e1注册时漏写了e1:SetCategory(CATEGORY_REMOVE)，会导致依赖Effect.GetCategory检测除外效果的卡片或AI无法识别本卡发动包含除外效果，应在e1补上SetCategory(CATEGORY_REMOVE)】
	Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
	local tc=rg:GetFirst()
	while tc do
		tc:RegisterFlagEffect(74402414,RESET_EVENT+RESETS_STANDARD,0,0)
		tc=rg:GetNext()
	end
	e:GetLabelObject():Clear()
	e:GetLabelObject():Merge(rg)
end
-- ②效果处理：若对方发动了魔法卡且本卡在连锁发动时已在场上（有FLAG_ID_CHAINING标记），则给本卡放置1个年代记指示物
function c74402414.ctop(e,tp,eg,ep,ev,re,r,rp)
	if rp==1-tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL) and e:GetHandler():GetFlagEffect(FLAG_ID_CHAINING)>0 then
		e:GetHandler():AddCounter(0x25,1)
	end
end
-- ③效果的代价函数：检查并从本卡取除2个年代记指示物
function c74402414.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x25,2,REASON_COST) end
	e:GetHandler():RemoveCounter(tp,0x25,2,REASON_COST)
end
-- 过滤函数：筛选带有本卡标记（由本卡效果除外）且可以加入手卡的卡
function c74402414.thfilter(c)
	return c:GetFlagEffect(74402414)~=0 and c:IsAbleToHand()
end
-- ③效果的取对象函数：由对方从本卡效果除外的卡中选择1张作为对象并设置加入手卡的操作信息
function c74402414.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return e:GetLabelObject():IsContains(chkc) and c74402414.thfilter(chkc) end
	if chk==0 then return e:GetLabelObject():IsExists(c74402414.thfilter,1,nil) end
	-- 提示对方玩家选择要让控制者加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	local g=e:GetLabelObject():FilterSelect(1-tp,c74402414.thfilter,1,1,nil)
	e:GetLabelObject():Sub(g)
	-- 将对方选中的那1张卡设为本次连锁的对象
	Duel.SetTargetCard(g)
	-- 设置本次连锁从除外区将1张卡加入自己手卡的操作信息（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
-- ③效果的处理函数：将对象卡加入自己手卡并向对方展示确认
function c74402414.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将该对象卡以效果加入其持有者的手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家展示加入手卡的那张卡以供确认
		Duel.ConfirmCards(1-tp,tc)
	end
end
-- 过滤函数：筛选仍带有本卡标记（即仍处于被本卡效果除外状态）的卡
function c74402414.dfilter(c)
	return c:GetFlagEffect(74402414)~=0
end
-- 离场前检查函数：统计被本卡效果除外且尚未离区的卡数量，若本卡已无效或未生效则记为0，存入Label供e5使用
function c74402414.checkop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabelObject():FilterCount(c74402414.dfilter,nil)
	local c=e:GetHandler()
	if c:IsDisabled() or not c:IsStatus(STATUS_EFFECT_ENABLED) or ct==0 then
		e:SetLabel(0)
	else e:SetLabel(ct) end
end
-- ④效果处理：若离场前记录的数量大于0且离场前控制者为tp，则给予该玩家数量×500的效果伤害
function c74402414.damop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=e:GetLabelObject():GetLabel()
	if ct>0 and c:IsPreviousControler(tp) then
		-- 对tp造成（本卡效果除外中的卡数量×500）点效果伤害
		Duel.Damage(tp,ct*500,REASON_EFFECT)
	end
end
