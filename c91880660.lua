--仇すれば通図
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：双方玩家在自己主要阶段才能发动。把最多有对方场上的卡数量的卡从自己卡组上面翻开，从那之中选1张加入手卡。那之后，剩下的卡以及自己1张手卡用喜欢的顺序回到卡组下面。
-- ②：这张卡的①的效果是1次有9张以上翻开的玩家在那个回合的结束阶段才能发动。对方的场上·墓地的卡全部回到卡组。
local s,id,o=GetID()
-- 卡片初始化函数：注册场地魔法的发动空效果 e1、双方玩家可在自己主要阶段发动的①效果 e4，以及翻开9张以上后可在结束阶段发动的②效果 e6。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：双方玩家在自己主要阶段才能发动。把最多有对方场上的卡数量的卡从自己卡组上面翻开，从那之中选1张加入手卡。那之后，剩下的卡以及自己1张手卡用喜欢的顺序回到卡组下面。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))  --"加入手卡"
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_FZONE)
	e4:SetProperty(EFFECT_FLAG_BOTH_SIDE+EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCountLimit(1,id)
	e4:SetTarget(s.drtg)
	e4:SetOperation(s.drop)
	c:RegisterEffect(e4)
	-- ②：这张卡的①的效果是1次有9张以上翻开的玩家在那个回合的结束阶段才能发动。对方的场上·墓地的卡全部回到卡组。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(id,1))  --"回到卡组"
	e6:SetCategory(CATEGORY_TODECK)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_PHASE+PHASE_END)
	e6:SetCountLimit(1)
	e6:SetProperty(EFFECT_FLAG_BOTH_SIDE)
	e6:SetRange(LOCATION_FZONE)
	e6:SetCondition(s.tdcon)
	e6:SetTarget(s.tdtg)
	e6:SetOperation(s.tdop)
	c:RegisterEffect(e6)
end
-- ①效果的目标检查函数：确认卡组有卡且对方场上的卡数量对应的卡组顶端卡片中至少有1张可以加入手卡，并将当前连锁的目标玩家设为发动者 tp。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计对方场上的卡的数量 ct，作为最多可翻开卡数的上限。
	local ct=Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)
	if chk==0 then
		-- 若自己卡组数量为0，则无法发动该效果，返回 false。
		if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return false end
		-- 获取自己卡组最上方最多 ct 张卡组成卡片组 g，用于检查是否存在可加入手卡的卡。
		local g=Duel.GetDecktopGroup(tp,ct)
		local result=g:FilterCount(Card.IsAbleToHand,nil)>0
		return result
	end
	-- 将当前连锁的对象玩家设置为发动者 tp。
	Duel.SetTargetPlayer(tp)
	-- 设置操作信息：效果处理预计将1张卡从卡组加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_DECK)
end
-- ①效果的处理函数前半段：取得目标玩家 p，计算对方场上卡数与自己卡组数的较小值作为本次可宣言翻开的上限 ct，并构建 1 到 ct 的可选数字表。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁信息中获取对象玩家 p。
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 重新统计对方场上的卡的数量 ct。
	local ct=Duel.GetFieldGroupCount(p,0,LOCATION_ONFIELD)
	-- 统计玩家 p 卡组剩余卡数 dt。
	local dt=Duel.GetFieldGroupCount(p,LOCATION_DECK,0)
	ct=math.min(ct,dt)
	if ct==0 then return end
	local t={}
	for i=1,ct do t[i]=i end
	-- 让玩家 p 宣言一个 1 至 ct 之间的数字 ac 作为本次要翻开的卡数。
	local ac=Duel.AnnounceNumber(p,table.unpack(t))
	-- 公开确认玩家 p 卡组最上方的 ac 张卡。
	Duel.ConfirmDecktop(p,ac)
	-- 获取玩家 p 卡组最上方刚翻开的 ac 张卡。
	local g=Duel.GetDecktopGroup(p,ac)
	if #g>0 then
		-- 向玩家 p 发送选择提示：请选择要加入手牌的卡。
		Duel.Hint(HINT_SELECTMSG,p,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(p,1,1,nil)
		if sg:GetFirst():IsAbleToHand() then
			-- 关闭本次操作的洗卡检查，避免刚翻开确认的卡组顶端顺序被打乱。
			Duel.DisableShuffleCheck()
			-- 将玩家 p 选中的1张卡以效果原因加入手卡。
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			-- 向对方（1-p）展示该加入手卡的卡。
			Duel.ConfirmCards(1-p,sg)
			-- 手动洗切玩家 p 的手卡以重置洗卡检测状态。
			Duel.ShuffleHand(p)
		else
			-- 关闭洗卡检查，防止后续规则送墓触发卡组洗切。
			Duel.DisableShuffleCheck()
			-- 若选中的卡不能加入手卡（如受雷王等限制），则以规则原因将其送去墓地。
			Duel.SendtoGrave(sg,REASON_RULE)
		end
		if #g>8 then
			-- 若本次1次翻开超过8张（即9张以上），给玩家 p 注册持续到本回合结束的标识效果，用于满足②效果的发动条件。
			Duel.RegisterFlagEffect(p,id,RESET_PHASE+PHASE_END,0,1)
			e:GetHandler():RegisterFlagEffect(id,RESET_PHASE+PHASE_END,0,1)
		end
	end
	-- 中断效果处理，使之后的“手卡与剩余卡回卡组底部”视为与前述“翻开加手”不同时处理。
	Duel.BreakEffect()
	-- 获取玩家 p 手卡中所有可以返回卡组的卡。
	local hg=Duel.GetMatchingGroup(Card.IsAbleToDeck,p,LOCATION_HAND,0,nil)
	if #hg>0 then
		-- 向玩家 p 发送选择提示：请选择要返回卡组的卡。
		Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=hg:Select(p,1,1,nil)
		if sg:GetFirst():GetOwner()==p then
			-- 【脚本缺陷/YGO402】若所选手卡持有者为玩家 p，先以效果原因将其置回卡组顶端（稍后与剩余翻开的卡一起排序并移至卡组底端）。但 e4:SetCategory 仅写了 CATEGORY_TOHAND+CATEGORY_SEARCH，漏写了 CATEGORY_TODECK；因返回1张手卡回卡组是①效果必然执行的处理，会导致依赖 CATEGORY_TODECK 判定“包含回卡组效果”的效果或检测漏判，应在 e4:SetCategory 中补上 CATEGORY_TODECK。
			Duel.SendtoDeck(sg,nil,SEQ_DECKTOP,REASON_EFFECT)
		else
			-- 若所选手卡持有者为对方，则直接以效果原因返回对方卡组底端（并使待排序的自己卡组顶端张数 ac 减 1；同样受 e4 漏写 CATEGORY_TODECK 的缺陷影响）。
			Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
			ac=ac-1
		end
	end
	if ac>0 then
		-- 让玩家 p 对卡组最上方剩余的 ac 张卡（刚翻开的剩余卡及放回的自己手卡）按喜欢的顺序排序。
		Duel.SortDecktop(p,p,ac)
		for i=1,ac do
			-- 每次循环取出卡组最上方的1张卡。
			local mg=Duel.GetDecktopGroup(p,1)
			-- 将该卡依次移动到卡组最底端，从而实现以喜欢的顺序回到卡组下面。
			Duel.MoveSequence(mg:GetFirst(),SEQ_DECKBOTTOM)
		end
	end
end
-- ②效果的发动条件：检查玩家 tp 和这张场地卡本身均带有本回合①效果1次翻开9张以上时注册的标识效果。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断玩家 tp 的标识效果数大于0且本卡的标识效果数大于0。
	return Duel.GetFlagEffect(tp,id)>0 and e:GetHandler():GetFlagEffect(id)>0
end
-- ②效果的目标检查函数：检查对方场上·墓地是否存在至少1张可返回卡组的卡，并登记全部符合条件的卡为回卡组操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认对方场上及墓地至少存在1张可以回到卡组的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,1,nil) end
	-- 获取对方场上·墓地所有可以返回卡组的卡。
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
	-- 设置操作信息：预计将对方场上·墓地的 g 中全部卡回到卡组（CATEGORY_TODECK）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,LOCATION_ONFIELD+LOCATION_GRAVE)
end
-- ②效果的处理函数：重新获取对方场上·墓地可回卡组的卡，进行王家长眠之谷无效检查后将其全部洗回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上·墓地当前所有可以回到卡组的卡。
	local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
	-- 检查是否受到王家长眠之谷等墓地保护效果影响；若被无效则中止处理。
	if aux.NecroValleyNegateCheck(g) then return end
	if g:GetCount()>0 then
		-- 以效果原因将 g 中的所有卡返回各自持有者卡组并洗牌。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
