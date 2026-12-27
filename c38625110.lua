--夙めてはしろ 二人ではしろ
-- 效果：
-- ①：自己的场上（表侧表示）·墓地·除外状态的其中每种都没有「清晨一片雪白色 两人一同雪中行」存在的场合，从自己卡组上面把7张卡里侧除外才能发动。对方必须从自身的卡组上面·额外卡组把合计7张卡里侧除外。
local s,id,o=GetID()
-- 注册卡片的唯一发动效果 e1（通常/速攻/陷阱卡发动处理，绑定条件、代价、目标与结算函数）
function s.initial_effect(c)
	-- ①：自己的场上（表侧表示）·墓地·除外状态的其中每种都没有「清晨一片雪白色 两人一同雪中行」存在的场合，从自己卡组上面把7张卡里侧除外才能发动。对方必须从自身的卡组上面·额外卡组把合计7张卡里侧除外。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(s.condition)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查自己表侧表示场上、墓地与表侧除外区是否都不存在同名卡（符合官方 FAQ：不计里侧除外）
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 取反检查自己场上（表侧表示）、墓地及表侧除外区是否存在卡名等于本卡 id 的卡
	return not Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceupEx,Card.IsCode),tp,LOCATION_ONFIELD+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,id)
end
-- 代价函数：检查自己卡组上方 7 张卡均可作为代价里侧除外，并在支付时关闭洗切检测后将其里侧除外
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组最上方的 7 张卡
	local g=Duel.GetDecktopGroup(tp,7)
	if chk==0 then return g:FilterCount(Card.IsAbleToRemoveAsCost,nil,POS_FACEDOWN)==7 end
	-- 关闭下一次操作的自动洗卡检测，保证按卡组顶端顺序里侧除外
	Duel.DisableShuffleCheck()
	-- 将自己卡组最上方的 7 张卡以里侧表示作为代价除外
	Duel.Remove(g,POS_FACEDOWN,REASON_COST)
end
-- 辅助函数：逐张探测对方卡组上方最多 7 张连续可被玩家 1-tp 以规则里侧除外的卡组卡片组
function s.getrmdg(tp)
	local cg=Group.CreateGroup()
	for ct=1,7 do
		-- 获取对方 1-tp 卡组最上方的 ct 张卡用于可除外性校验
		local g=Duel.GetDecktopGroup(1-tp,ct)
		if g:FilterCount(Card.IsAbleToRemove,nil,1-tp,POS_FACEDOWN,REASON_RULE)~=ct then break end
		cg=g
	end
	return cg
end
-- 目标检查函数：校验对方可从卡组上方与额外卡组合计里侧除外的卡不少于 7 张，并登记除外操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local rg=s.getrmdg(tp)
	-- 统计对方额外卡组中可被对方以规则里侧除外的卡片数量
	local ct1=Duel.GetMatchingGroupCount(Card.IsAbleToRemove,tp,0,LOCATION_EXTRA,nil,1-tp,POS_FACEDOWN,REASON_RULE)
	local ct2=rg:GetCount()
	if chk==0 then return ct1+ct2>=7 end
	-- 登记操作信息：预计从对方卡组及额外卡组除外合计 7 张卡
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,7,0,LOCATION_EXTRA+LOCATION_DECK)
end
-- 结算函数：让对方从额外卡组与卡组上方合计里侧除外 7 张卡（注：第 49 行提示发错玩家，存在 YGO126 缺陷；且当 ct1<7 时取消 CancelableSelect 后直接取卡组上方 7 张会不足量）
function s.activate(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 若对方玩家 1-tp 当前受到不能除外卡片的效果影响则终止结算
	if not Duel.IsPlayerCanRemove(1-tp) then return end
	local dg=s.getrmdg(tp)
	-- 获取对方额外卡组中可被对方以规则里侧除外的卡片组 edg
	local edg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_EXTRA,nil,1-tp,POS_FACEDOWN,REASON_RULE)
	local ct1=dg:GetCount()
	local ct2=edg:GetCount()
	if ct1+ct2<7 then return end
	-- [缺陷/YGO126] 选择提示发给了错误玩家：libduel.cpp:3763-3779 中 Duel.Hint(HINT_SELECTMSG, playerid, ...) 仅写入该玩家的 last_select_hint 并发送 MSG_HINT；此处传了 tp，但第 50 行 edg:CancelableSelect(1-tp,...) 由对方 1-tp 操作，导致提示发给了发动方 tp 而非操作方 1-tp，应改为 1-tp
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(id,1))  --"选择除外的额外卡组的卡（取消的场合除外7张卡组的卡）"
	local sg=edg:CancelableSelect(1-tp,7-ct1,7,nil)
	-- 默认预取对方卡组最上方 7 张卡作为待除外卡组（若对方在额外卡组选卡取消则以此为准；注：若 ct1<7 时取消会无法足额除外 7 张）
	local rsg=Duel.GetDecktopGroup(1-tp,7)
	if sg then
		-- 将对方所选的额外卡组卡片组 sg 以里侧表示按规则（REASON_RULE）由对方除外
		Duel.Remove(sg,POS_FACEDOWN,REASON_RULE,1-tp)
		-- 重新获取对方卡组最上方剩余待除外的 7-sg:GetCount() 张卡
		rsg=Duel.GetDecktopGroup(1-tp,7-sg:GetCount())
	end
	if rsg:GetCount()>0 then
		-- 关闭下一次操作的自动洗卡检测，保证按卡组顶端顺序里侧除外
		Duel.DisableShuffleCheck()
		-- 将剩余待除外的卡组顶端卡片组 rsg 以里侧表示按规则（REASON_RULE）由对方除外
		Duel.Remove(rsg,POS_FACEDOWN,REASON_RULE,1-tp)
	end
end
