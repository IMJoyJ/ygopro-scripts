--伍世壊浄心
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有同调怪兽存在，怪兽的效果·魔法·陷阱卡发动时才能发动。那个发动无效。自己的场上或者墓地有「维萨斯-斯塔弗罗斯特」或者攻击力1500/守备力2100的怪兽存在的场合，可以再把那张无效的卡破坏。
-- ②：把墓地的这张卡除外，以自己墓地最多3只「末那愚子族」怪兽为对象才能发动。那些怪兽回到卡组。
local s,id,o=GetID()
-- 注册卡片「伍世坏净心」的初始效果：登记提及卡名 56099748（「维萨斯-斯塔弗罗斯特」），注册①反击陷阱发动效果 e1 与②墓地除外回收效果 e2。
function s.initial_effect(c)
	-- 登记卡片文本中提及了卡号 56099748（「维萨斯-斯塔弗罗斯特」）。
	aux.AddCodeList(c,56099748)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上有同调怪兽存在，怪兽的效果·魔法·陷阱卡发动时才能发动。那个发动无效。自己的场上或者墓地有「维萨斯-斯塔弗罗斯特」或者攻击力1500/守备力2100的怪兽存在的场合，可以再把那张无效的卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：把墓地的这张卡除外，以自己墓地最多3只「末那愚子族」怪兽为对象才能发动。那些怪兽回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价：将墓地的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
-- 检查①效果的发动条件：自己场上有表侧表示同调怪兽，对方/任意玩家发动怪兽效果或魔法·陷阱卡，且该连锁可被无效。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只表侧表示的同调怪兽。
	return Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsType),tp,LOCATION_MZONE,0,1,nil,TYPE_SYNCHRO)
		-- 检查触发连锁的效果是否为怪兽效果或魔法·陷阱卡的发动，且当前连锁 ev 可以被无效。
		and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE)) and Duel.IsChainNegatable(ev)
end
-- ①效果的发动检查与操作信息设置：无额外发动代价检查，并声明发动无效（CATEGORY_NEGATE）的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明当前连锁包含对连锁源 eg 的发动无效（CATEGORY_NEGATE）操作。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- 过滤器：判断卡片是否为表侧表示，且卡名为 56099748（「维萨斯-斯塔弗罗斯特」）或攻击力1500且守备力2100。
function s.filter(c)
	local b1=c:IsCode(56099748)
	local b2=c:IsAttack(1500) and c:IsDefense(2100)
	return c:IsFaceup() and (b1 or b2)
end
-- ①效果处理：先使连锁 ev 的发动无效；若成功且自己场上·墓地存在满足 filter 条件的卡且对方发动卡仍相关联，可选择是否中断处理并破坏那张卡。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁 ev 的发动无效，若未成功则直接结束处理。
	if not Duel.NegateActivation(ev) then return end
	-- 检查自己场上或墓地是否存在至少1只满足 filter 条件的表侧表示卡。
	if Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil)
		and re:GetHandler():IsRelateToEffect(re)
		-- 询问玩家是否把那张被无效的卡破坏。
		and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then  --"是否把那张无效的卡破坏？"
		-- 调用 Duel.BreakEffect()，使后续破坏处理与前面的无效视为不同时处理。
		Duel.BreakEffect()
		-- 以效果原因破坏被无效的连锁源卡 eg。（静态分析提示/YGO402：e1:SetCategory 仅设置了 CATEGORY_NEGATE 而未包含 CATEGORY_DESTROY；此处破坏属于结算时满足条件才可选的追加处理，因 target 未必能确定是否破坏，惯例上常不写 DESTROY 的 SetOperationInfo，但若需被其他卡按 CATEGORY_DESTROY 识别则应补设。）
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 过滤器：筛选卡名含「末那愚子族」（0x190）、怪兽卡且可以返回卡组的卡。
function s.tdfilter(c)
	return c:IsSetCard(0x190) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- ②效果取对象与检查：验证或选择自己墓地（排除自身）1～3只「末那愚子族」怪兽作为对象，并声明返回卡组的操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.tdfilter(chkc) end
	-- 检查自己墓地（排除自身）是否存在至少1只满足 tdfilter 条件的「末那愚子族」怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.tdfilter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向自己玩家发送选择要返回卡组的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地选择1～3只满足 tdfilter 条件的「末那愚子族」怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,s.tdfilter,tp,LOCATION_GRAVE,0,1,3,nil)
	-- 声明当前连锁包含将对象卡组 g 返回卡组（CATEGORY_TODECK）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),0,0)
end
-- ②效果处理：获取仍与本连锁相关联的对象卡组，若非空则洗切回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍与本效果相关联的所有对象卡。
	local g=Duel.GetTargetsRelateToChain()
	if g:GetCount()>0 then
		-- 以效果原因将对象卡组 g 返回卡组并洗牌（SEQ_DECKSHUFFLE）。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
