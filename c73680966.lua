--終わりの始まり
-- 效果：
-- ①：自己墓地有暗属性怪兽7只以上存在的场合，把那之内的5只除外才能发动。自己从卡组抽3张。
function c73680966.initial_effect(c)
	-- ①：自己墓地有暗属性怪兽7只以上存在的场合，把那之内的5只除外才能发动。自己从卡组抽3张。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c73680966.condition)
	e1:SetCost(c73680966.cost)
	e1:SetTarget(c73680966.target)
	e1:SetOperation(c73680966.activate)
	c:RegisterEffect(e1)
end
-- 定义①效果的发动条件函数：检查自己墓地是否存在 7 只以上暗属性怪兽。
function c73680966.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地暗属性怪兽数量是否至少为 7 只。
	return Duel.IsExistingMatchingCard(Card.IsAttribute,tp,LOCATION_GRAVE,0,7,nil,ATTRIBUTE_DARK)
end
-- 定义①效果的代价筛选函数：暗属性且可被除外的卡（【缺陷提醒】第 20 行误用了 IsAbleToRemove 而非 IsAbleToRemoveAsCost）。
function c73680966.cfilter(c)
	-- 【真实缺陷 / YGO352】本函数专用于 cost 中执行 REASON_COST 的 Duel.Remove，但使用了 IsAbleToRemove()（在 ocgcore libcard.cpp 中默认传入 REASON_EFFECT），未检查代价除外的合法性；应改用 c:IsAbleToRemoveAsCost() 以准确匹配 REASON_COST 判定。
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToRemove()
end
-- 定义①效果的代价函数：确认墓地有至少 5 只符合条件的暗属性怪兽，并选择 5 只表侧除外。
function c73680966.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己墓地至少存在 5 只满足 cfilter 条件的暗属性怪兽可作为除外代价。
	if chk==0 then return Duel.IsExistingMatchingCard(c73680966.cfilter,tp,LOCATION_GRAVE,0,5,nil) end
	-- 向自己玩家发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择恰好 5 只满足 cfilter 条件的暗属性怪兽。
	local g=Duel.SelectMatchingCard(tp,c73680966.cfilter,tp,LOCATION_GRAVE,0,5,5,nil)
	-- 将选中的 5 只怪兽以表侧表示、代价原因（REASON_COST）除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义①效果的目标处理函数：确认自己能抽 3 张卡，设置目标玩家与参数并登记抽卡操作信息。
function c73680966.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己当前可以效果抽 3 张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,3) end
	-- 将当前连锁的对象玩家设置为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为 3（抽卡数量）。
	Duel.SetTargetParam(3)
	-- 登记当前连锁将让玩家 tp 抽 3 张卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,3)
end
-- 定义①效果的实际处理函数：读取目标玩家与抽卡数量并执行抽卡。
function c73680966.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中读取目标玩家 p 和抽卡数量 d（3）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因让玩家 p 从卡组抽 d（3）张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
