--リンク・ディサイプル
-- 效果：
-- 4星以下的电子界族怪兽1只
-- 这个卡名的效果1回合只能使用1次。
-- ①：把这张卡所连接区1只怪兽解放才能发动。自己从卡组抽1张，那之后选1张手卡回到卡组最下面。
function c32995276.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加连接召唤手续：使用1只4星以下的电子界族怪兽作为连接素材
	aux.AddLinkProcedure(c,c32995276.matfilter,1,1)
	-- 这个卡名的效果1回合只能使用1次。①：把这张卡所连接区1只怪兽解放才能发动。自己从卡组抽1张，那之后选1张手卡回到卡组最下面。【脚本缺陷：e1:SetCategory(CATEGORY_DRAW) 遗漏了 CATEGORY_TODECK；operation 中在抽卡后调用了 Duel.SendtoDeck，依赖 IsHasCategory(CATEGORY_TODECK) 的判定会漏判该效果含回卡组分类，应改为 CATEGORY_DRAW+CATEGORY_TODECK】
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(32995276,0))
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,32995276)
	e1:SetCost(c32995276.cost)
	e1:SetTarget(c32995276.target)
	e1:SetOperation(c32995276.operation)
	c:RegisterEffect(e1)
end
-- 连接素材过滤函数：筛选4星以下且用作连接素材时为电子界族的怪兽
function c32995276.matfilter(c)
	return c:IsLevelBelow(4) and c:IsLinkRace(RACE_CYBERSE)
end
-- 解放代价过滤函数：判断卡片是否位于这张卡所连接区的卡片组 lg 中
function c32995276.cfilter(c,g)
	return g:IsContains(c)
end
-- ①效果的代价函数：获取这张卡所连接区的卡片组，检查并选择其中自己可解放的1只怪兽以代价方式解放
function c32995276.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local lg=e:GetHandler():GetLinkedGroup()
	-- 检查自己场上是否存在至少1只位于这张卡所连接区且可解放的怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,c32995276.cfilter,1,nil,lg) end
	-- 从自己场上选择1只位于这张卡所连接区且可解放的怪兽
	local g=Duel.SelectReleaseGroup(tp,c32995276.cfilter,1,1,nil,lg)
	-- 将选中的怪兽以代价原因解放
	Duel.Release(g,REASON_COST)
end
-- ①效果的发动检测与对象设置函数：检查自己能否抽1张卡，设置对象玩家和抽卡数量参数
function c32995276.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以通过效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为抽卡数 1
	Duel.SetTargetParam(1)
	-- 设置操作信息：预定由自己从卡组抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的处理函数：自己抽1张卡，成功抽卡后选1张手卡中断效果处理并返回卡组最下面
function c32995276.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象玩家 p 和抽卡数量 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果抽 d 张卡；若实际抽卡数为 0 则终止后续处理
	if Duel.Draw(p,d,REASON_EFFECT)==0 then return end
	-- 向控制者提示“请选择要返回卡组的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己手卡中选择1张可以返回卡组的卡
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 中断当前效果处理，使“抽卡”与“回到卡组最下面”视为不同时处理（会因此错过时点）
		Duel.BreakEffect()
		-- 将选中的手卡返回持有者卡组最下面。【脚本缺陷 / YGO402：此处调用了 Duel.SendtoDeck，但 e1:SetCategory 仅写了 CATEGORY_DRAW、遗漏了 CATEGORY_TODECK；依赖 IsHasCategory(CATEGORY_TODECK) 的效果判定会漏判，应改为 e1:SetCategory(CATEGORY_DRAW+CATEGORY_TODECK)（必要时也可在 target 中视规则考量是否补充相关 OperationInfo）】
		Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
	end
end
