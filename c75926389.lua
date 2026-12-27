--AtoZエナジーロード
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：对方把魔法·陷阱·怪兽的效果发动时才能发动。自己抽出自己场上的8星以上而机械族·光属性的融合怪兽的数量。
-- ②：自己准备阶段，把墓地的这张卡除外才能发动。包含同盟怪兽的自己的除外状态的最多6只机械族·光属性怪兽回到卡组。
local s,id,o=GetID()
-- 注册卡片效果①（发动抽卡）和效果②（墓地除外将除外区光属性·机械族怪兽返回卡组，注意此处e2漏写了SetCategory(CATEGORY_TODECK)）。
function s.initial_effect(c)
	-- ①：对方把魔法·陷阱·怪兽的效果发动时才能发动。自己抽出自己场上的8星以上而机械族·光属性的融合怪兽的数量。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.drcon)
	e1:SetTarget(s.drtg)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)
	-- ②：自己准备阶段，把墓地的这张卡除外才能发动。包含同盟怪兽的自己的除外状态的最多6只机械族·光属性怪兽回到卡组。[脚本缺陷/YGO402] e2未调用SetCategory(CATEGORY_TODECK)，虽然tdtg设置了OperationInfo，但效果本体分类缺失CATEGORY_TODECK，应补充e2:SetCategory(CATEGORY_TODECK)。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.tdcon)
	-- 设置代价：将墓地的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
s.has_text_type=TYPE_UNION
-- 检查发动条件：发动效果的玩家是对方（rp==1-tp）。
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- 过滤条件：表侧表示、等级8以上、光属性·机械族的融合怪兽。
function s.filter(c)
	return c:IsFaceup() and c:IsLevelAbove(8) and c:IsType(TYPE_FUSION) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_MACHINE)
end
-- ①效果的发动检查与信息设置：计算自己场上满足条件的融合怪兽数量，检查能否抽该数量的卡，并设置抽卡玩家、数量及操作信息。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 统计自己怪兽区满足filter条件的怪兽数量。
	local ct=Duel.GetMatchingGroupCount(s.filter,tp,LOCATION_MZONE,0,nil)
	-- 发动前检查：满足条件的怪兽至少1只且自己可以抽相应数量的卡。
	if chk==0 then return ct>0 and Duel.IsPlayerCanDraw(tp,ct) end
	-- 设置当前连锁的对象玩家为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 设置当前连锁的对象参数为预计抽卡数量（ct）。
	Duel.SetTargetParam(ct)
	-- 设置操作信息：预计由玩家tp抽ct张卡（CATEGORY_DRAW）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
end
-- ①效果的处理：获取对象玩家，重新统计场上满足条件的融合怪兽数量并执行抽卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁设置的对象玩家（CHAININFO_TARGET_PLAYER）。
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 效果处理时重新统计自己怪兽区满足filter条件的怪兽数量。
	local ct=Duel.GetMatchingGroupCount(s.filter,tp,LOCATION_MZONE,0,nil)
	-- 让对象玩家p因效果抽ct张卡。
	Duel.Draw(p,ct,REASON_EFFECT)
end
-- ②效果的发动条件：当前是自己的回合（用于自己准备阶段触发）。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为自己（tp）。
	return Duel.GetTurnPlayer()==tp
end
-- 过滤条件：表侧表示（IsFaceupEx兼容除外区等）的光属性·机械族且能返回卡组的怪兽。
function s.tdfilter(c)
	return c:IsFaceupEx() and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_MACHINE) and c:IsAbleToDeck()
end
-- ②效果的发动检查与信息设置：检查自己除外区是否存在至少1只包含同盟怪兽条件的光属性·机械族可回卡组怪兽，并设置回卡组操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：自己除外区至少存在1张满足cfilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 设置操作信息：预计从自己除外区将至少1张卡返回卡组（CATEGORY_TODECK）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED)
end
-- 过滤条件：表侧表示（IsFaceupEx）、光属性·机械族的同盟怪兽且可以返回卡组。
function s.cfilter(c)
	return c:IsType(TYPE_UNION) and c:IsFaceupEx() and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsRace(RACE_MACHINE) and c:IsAbleToDeck()
end
-- 子组校验函数：所选卡片组g中必须至少包含1张满足cfilter条件的卡（即包含同盟怪兽）。
function s.gcheck(g,tp)
	return g:IsExists(s.cfilter,1,nil)
end
-- ②效果的处理：获取自己除外区符合tdfilter的卡组，选择1到6张（至少含1只同盟怪兽）公开提示后洗回卡组。[脚本缺陷/YGO402] 本效果调用Duel.SendtoDeck但e2未设置SetCategory(CATEGORY_TODECK)，可能导致依赖IsHasCategory(CATEGORY_TODECK)的判定遗漏该效果。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己除外区所有满足tdfilter条件的卡片组。
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_REMOVED,0,nil)
	-- 向玩家tp发送选择提示：请选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local sg=g:SelectSubGroup(tp,s.gcheck,true,1,6,tp)
	if sg then
		-- 公开展示所选要返回卡组的卡片组sg（给予对方确认的动画提示）。
		Duel.HintSelection(sg)
		-- 将所选卡片组sg以效果原因洗回原持有者卡组。[真实脚本缺陷/YGO402] e2在initial_effect中漏写了SetCategory(CATEGORY_TODECK)，虽然tdtg写了SetOperationInfo，但效果自身缺少CATEGORY_TODECK分类，会影响依赖效果分类的判定，应为e2补充e2:SetCategory(CATEGORY_TODECK)。
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
