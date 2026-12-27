--鉄獣戦線 塊撃のベアブルム
-- 效果：
-- 「铁兽」怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：丢弃2张手卡，以自己的除外状态的1只4星以下的兽族·兽战士族·鸟兽族怪兽为对象才能发动。那只怪兽特殊召唤。
-- ②：这张卡被送去墓地的场合才能发动。从卡组把1张「铁兽」魔法·陷阱卡加入手卡。那之后，选1张自己的手卡回到卡组最下面。这个效果的发动后，直到回合结束时自己不是「铁兽」怪兽不能特殊召唤。
function c47163170.initial_effect(c)
	c:EnableReviveLimit()
	-- 连接召唤手续：使用恰好2只「铁兽」怪兽（0x14d）作为连接素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0x14d),2,2)
	-- 这个卡名的①的效果1回合1次。①：丢弃2张手卡，以自己的除外状态的1只4星以下的兽族·兽战士族·鸟兽族怪兽为对象才能发动。那只怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47163170,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,47163170)
	e1:SetCost(c47163170.spcost)
	e1:SetTarget(c47163170.sptg)
	e1:SetOperation(c47163170.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合1次。②：这张卡被送去墓地的场合才能发动。从卡组把1张「铁兽」魔法·陷阱卡加入手卡。那之后，选1张自己的手卡回到卡组最下面。（【真缺陷/YGO402】e2的SetCategory缺少CATEGORY_TODECK，见id=33说明）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47163170,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,47163171)
	e2:SetTarget(c47163170.thtg)
	e2:SetOperation(c47163170.thop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价：空选时检查手卡是否有至少2张可丢弃的卡，支付时丢弃2张手卡
function c47163170.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少2张可以丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,2,nil) end
	-- 作为发动代价，选择并丢弃自己2张手卡
	Duel.DiscardHand(tp,Card.IsDiscardable,2,2,REASON_COST+REASON_DISCARD)
end
-- ①效果的特殊召唤目标过滤函数：判定卡片是否为表侧表示、4星以下、兽族·兽战士族·鸟兽族且可以被自己特殊召唤
function c47163170.spfilter(c,e,tp)
	return c:IsFaceup() and c:IsLevelBelow(4) and c:IsRace(RACE_BEAST+RACE_BEASTWARRIOR+RACE_WINDBEAST)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标选择与判定函数：校验自己怪兽区空位及除外区存在符合spfilter的对象怪兽（【轻微缺陷/YGO304】chkc分支缺少控制者限定，见id=9说明）
function c47163170.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【轻微缺陷/YGO304】对象转移校验if chkc then缺少chkc:IsControler(tp)，与下方单侧Duel.IsExistingTarget(tp,LOCATION_REMOVED,0,...)不一致；虽然当前OCG暂无能转移除外区对象的卡，但防御性写法应补全chkc:IsControler(tp)以严格匹配卡文「自己的除外状态」。
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and c47163170.spfilter(chkc,e,tp) end
	-- 空选时检查自己主要怪兽区是否存在可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并检查自己除外区是否存在至少1只满足spfilter条件的对象怪兽
		and Duel.IsExistingTarget(c47163170.spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向玩家发送选择提示，提示选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己除外区选择1只满足spfilter条件的怪兽作为特殊召唤对象
	local g=Duel.SelectTarget(tp,c47163170.spfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 登记连锁操作信息：预计特殊召唤所选的1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：若对象怪兽仍与效果保持联系，则将其表侧表示特殊召唤到自己场上
function c47163170.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的检索过滤函数：判定卡片是否为「铁兽」字段（0x14d）的魔法·陷阱卡且能够加入手卡
function c47163170.thfilter(c)
	return c:IsSetCard(0x14d) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果的目标判定函数：检查卡组是否存在可检索的「铁兽」魔陷卡，并分别登记加入手卡与返回卡组的操作信息
function c47163170.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 空选时检查自己卡组是否存在至少1张满足thfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c47163170.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记连锁操作信息：预计从卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 登记连锁操作信息：预计从手卡将1张卡返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
end
-- ②效果的处理函数：从卡组将1张「铁兽」魔陷卡加入手卡并展示洗切；若加入成功则再选1张手卡在BreakEffect后回到卡组最下面；无论是否成功检索，均注册回合结束前只能特殊召唤「铁兽」怪兽的自肃（【真缺陷/YGO402】e2的SetCategory未包含CATEGORY_TODECK，见id=33说明）
function c47163170.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向玩家发送选择提示，提示选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张满足thfilter条件的「铁兽」魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,c47163170.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 若成功选到卡且成功将其加入手卡，则继续执行后续展示与回卡组处理
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		-- 将加入手卡的「铁兽」魔法·陷阱卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
		-- 洗切玩家tp的卡组
		Duel.ShuffleDeck(tp)
		-- 洗切玩家tp的手卡（防止对方追踪刚加入的卡）
		Duel.ShuffleHand(tp)
		-- 向玩家发送选择提示，提示选择要返回卡组的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让玩家从自己手卡中选择1张可返回卡组的卡
		local sg=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
		if sg:GetCount()>0 then
			-- 插入效果中断（对应卡文「那之后」），使检索与回卡组视为不同时处理
			Duel.BreakEffect()
			-- 将所选手卡以效果原因返回持有者卡组最下面（【真缺陷/YGO402】e2的SetCategory仅写了CATEGORY_TOHAND+CATEGORY_SEARCH，漏掉了CATEGORY_TODECK，而thtg中已调用SetOperationInfo登记CATEGORY_TODECK；应将e2的SetCategory补全为CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TODECK，否则依赖Category检测回卡组效果的卡可能漏判。）
			Duel.SendtoDeck(sg,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是「铁兽」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c47163170.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为玩家tp注册场地永续限制效果e1，直到回合结束时禁止特殊召唤非「铁兽」怪兽
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制函数splimit：禁止特殊召唤不属于「铁兽」字段（0x14d）的怪兽
function c47163170.splimit(e,c)
	return not c:IsSetCard(0x14d)
end
