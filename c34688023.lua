--エッジインプ・ソウ
-- 效果：
-- 「锋利小鬼·锯子」的效果1回合只能使用1次。
-- ①：这张卡召唤成功时，把手卡1只「毛绒动物」怪兽送去墓地才能发动。自己从卡组抽2张，那之后，选1张手卡回到卡组最上面或者最下面。
function c34688023.initial_effect(c)
	-- 对应效果原文：「「锋利小鬼·锯子」的效果1回合只能使用1次。①：这张卡召唤成功时，把手卡1只「毛绒动物」怪兽送去墓地才能发动。自己从卡组抽2张，那之后，选1张手卡回到卡组最上面或者最下面。」（注：e1的SetCategory漏写了CATEGORY_TODECK，见第38行诊断说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(34688023,0))  --"抽2张卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,34688023)
	e1:SetCost(c34688023.cost)
	e1:SetTarget(c34688023.target)
	e1:SetOperation(c34688023.operation)
	c:RegisterEffect(e1)
end
-- 代价筛选函数：「毛绒动物」（0xa9）怪兽且可作为代价送去墓地
function c34688023.cfilter(c)
	return c:IsSetCard(0xa9) and c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
end
-- 发动代价函数：确认手卡存在符合cfilter的怪兽，并丢弃1只作为代价送墓
function c34688023.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1只满足cfilter的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c34688023.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家从手卡选1只满足cfilter的「毛绒动物」怪兽以代价原因（REASON_COST）丢弃送去墓地
	Duel.DiscardHand(tp,c34688023.cfilter,1,1,REASON_COST)
end
-- 目标函数：确认自己能抽2张卡，设置对象玩家与抽卡数量并登记抽卡操作信息
function c34688023.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以通过效果抽2张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将连锁的对象玩家设置为tp
	Duel.SetTargetPlayer(tp)
	-- 将连锁的对象参数（抽卡数量）设置为2
	Duel.SetTargetParam(2)
	-- 设置连锁操作信息：自己抽2张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 效果处理函数：按对象信息抽2张卡，若成功抽满2张则从手卡选1张可回卡组的卡，中断效果后让玩家选择放回卡组最上面或最下面
function c34688023.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从连锁信息中获取对象玩家p和抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡，若实际抽卡数不足2张则不执行后续回卡组处理
	if Duel.Draw(p,d,REASON_EFFECT)<2 then return end
	-- 发送选卡提示：「请选择要返回卡组的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己手卡选择1张可返回卡组的卡
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 中断当前效果处理，使抽卡与回卡组视为不同时处理（符合「那之后」的OCG文本时序，可能造成错时点）
		Duel.BreakEffect()
		-- 让玩家选择将手卡放回卡组最上面（选项0）或最下面（选项1）
		if Duel.SelectOption(tp,aux.Stringid(34688023,1),aux.Stringid(34688023,2))==0 then  --"回卡组最上面/回卡组最下面"
			-- 【真缺陷/YGO402】本行在效果处理中调用了 `Duel.SendtoDeck` 将手卡放回卡组最上面（及第40行放回最下面），但 `e1:SetCategory` 仅设置了 `CATEGORY_DRAW`，遗漏了 `CATEGORY_TODECK`；这会导致依赖分类检测的卡片或AI无法识别本效果包含回卡组处理，应改为 `e1:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)`。
			Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT)
		else
			-- 将所选手卡g以效果原因放回持有者卡组最下面（SEQ_DECKBOTTOM）
			Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
		end
	end
end
