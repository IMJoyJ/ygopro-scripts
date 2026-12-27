--バスター・テレポート
-- 效果：
-- 从自己手卡让1只名字带有「/爆裂体」的怪兽回到卡组发动。从自己卡组抽2张卡。
function c29863101.initial_effect(c)
	-- 从自己手卡让1只名字带有「/爆裂体」的怪兽回到卡组发动。从自己卡组抽2张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c29863101.cost)
	e1:SetTarget(c29863101.target)
	e1:SetOperation(c29863101.activate)
	c:RegisterEffect(e1)
end
-- 定义发动代价的筛选函数：筛选手卡中卡名带有「/爆裂体」且能返回卡组的怪兽（存在Cost谓词缺陷，见id=3）。
function c29863101.filter(c)
	-- [确认真缺陷 / YGO352] 本函数专用于 cost（配合 REASON_COST 的 Duel.SendtoDeck），却使用了非代价谓词 IsAbleToDeck()。据 ocgcore card.cpp:3908，is_capable_cost_to_deck 还会额外检查 EFFECT_CANNOT_USE_AS_COST 以及 REASON_COST 下的去向重定向，存在相关封锁或重定向时会误判能否支付代价。应改用 c:IsAbleToDeckAsCost()。
	return c:IsSetCard(0x104f) and c:IsAbleToDeck()
end
-- 定义发动代价函数：检查并让手卡1只「/爆裂体」怪兽展示后返回卡组并洗牌。
function c29863101.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己手卡是否存在至少1只满足filter条件的「/爆裂体」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c29863101.filter,tp,LOCATION_HAND,0,1,nil) end
	-- 向发动方提示“请选择要返回卡组的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动方从自己手卡选择1张满足filter条件的「/爆裂体」卡。
	local g=Duel.SelectMatchingCard(tp,c29863101.filter,tp,LOCATION_HAND,0,1,1,nil)
	-- 向对方展示所选的手卡。
	Duel.ConfirmCards(1-tp,g)
	-- 以代价原因（REASON_COST）将所选的卡返回持有者卡组并标记洗牌。
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
-- 定义发动目标函数：检查自己能否抽2张卡，并设置对象玩家与抽卡数量参数。
function c29863101.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己是否可以因效果抽2张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将当前连锁的对象玩家设置为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为2（抽卡数量）。
	Duel.SetTargetParam(2)
	-- 设置抽卡（CATEGORY_DRAW）的操作信息：对象玩家tp，预计抽2张。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 定义效果处理函数：读取对象玩家与抽卡参数并执行抽卡。
function c29863101.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家p与对象参数d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因（REASON_EFFECT）抽d张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
