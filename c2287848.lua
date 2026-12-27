--ヴェンデット・リバース
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：丢弃1张手卡，以自己墓地1只「复仇死者」怪兽和1张仪式魔法卡为对象才能发动。那只怪兽守备表示特殊召唤，那张仪式魔法卡加入手卡。
-- ②：把墓地的这张卡除外，以除外的5只自己的不死族怪兽为对象才能发动。那些怪兽加入卡组洗切。那之后，自己从卡组抽1张。
function c2287848.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：丢弃1张手卡，以自己墓地1只「复仇死者」怪兽和1张仪式魔法卡为对象才能发动。那只怪兽守备表示特殊召唤，那张仪式魔法卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,2287848)
	e1:SetCost(c2287848.cost)
	e1:SetTarget(c2287848.target)
	e1:SetOperation(c2287848.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以除外的5只自己的不死族怪兽为对象才能发动。那些怪兽加入卡组洗切。那之后，自己从卡组抽1张。【缺陷提示】drop 中未用 :Filter 过滤掉不再与效果关联的对象就直接对原组 tg 执行 SendtoDeck。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(1,2287849)
	-- ①/②的发动代价：把墓地的这张卡作为代价除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c2287848.drtg)
	e2:SetOperation(c2287848.drop)
	c:RegisterEffect(e2)
end
-- ①效果发动代价：丢弃1张手卡
function c2287848.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1张可丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家选择1张手卡并以代价+丢弃原因送去墓地
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ①效果的怪兽对象过滤：筛选能被自己守备表示特殊召唤的「复仇死者」怪兽
function c2287848.spfilter(c,e,tp)
	return c:IsSetCard(0x106) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的仪式魔法对象过滤：筛选纯仪式魔法卡（TYPE_SPELL+TYPE_RITUAL）且可加入手卡的卡
function c2287848.thfilter(c)
	return c:GetType()==TYPE_SPELL+TYPE_RITUAL and c:IsAbleToHand()
end
-- ①效果的对象与发动检查：确认自己怪兽区有空位，且墓地同时存在符合条件的「复仇死者」怪兽与仪式魔法卡，并分别取为对象
function c2287848.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查自己怪兽区有空位且墓地存在符合条件的「复仇死者」怪兽
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(c2287848.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 检查自己墓地存在符合条件的仪式魔法卡
		and Duel.IsExistingTarget(c2287848.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己在墓地选择1只「复仇死者」怪兽作为对象
	local g1=Duel.SelectTarget(tp,c2287848.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	e:SetLabelObject(g1:GetFirst())
	-- 向自己发送选择要加入手卡的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在墓地选择1张仪式魔法卡作为对象
	local g2=Duel.SelectTarget(tp,c2287848.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置当前连锁的操作信息：特殊召唤所选的「复仇死者」怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g1,1,0,0)
	-- 设置当前连锁的操作信息：将所选的仪式魔法卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g2,1,0,0)
end
-- ①效果处理：区分两个对象后，若怪兽仍关联则守备表示特殊召唤，成功后若仪式魔法仍关联则加入手卡
function c2287848.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁对象中获取选中的两张对象卡
	local tc1,tc2=Duel.GetFirstTarget()
	if tc1~=e:GetLabelObject() then tc1,tc2=tc2,tc1 end
	-- 若怪兽对象仍与效果关联且守备表示特殊召唤成功，并且仪式魔法对象仍与效果关联
	if tc1:IsRelateToEffect(e) and Duel.SpecialSummon(tc1,0,tp,tp,false,false,POS_FACEUP_DEFENSE)~=0 and tc2:IsRelateToEffect(e) then
		-- 将对象仪式魔法卡加入其持有者手卡
		Duel.SendtoHand(tc2,nil,REASON_EFFECT)
	end
end
-- ②效果对象过滤：筛选表侧除外、不死族且能返回卡组的怪兽
function c2287848.drfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_ZOMBIE) and c:IsAbleToDeck()
end
-- ②效果的对象与发动检查：确认自己可以抽1张卡，且除外区存在至少5只符合条件的不死族怪兽
function c2287848.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and c2287848.drfilter(chkc) end
	-- 检查自己是否能够通过效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 检查自己除外区是否存在至少5只符合条件的不死族怪兽
		and Duel.IsExistingTarget(c2287848.drfilter,tp,LOCATION_REMOVED,0,5,nil) end
	-- 向自己发送选择要返回卡组的卡的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让自己在除外区选择5只符合条件的不死族怪兽作为对象
	local g=Duel.SelectTarget(tp,c2287848.drfilter,tp,LOCATION_REMOVED,0,5,5,nil)
	-- 设置当前连锁的操作信息：将所选5只怪兽返回卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,5,0,0)
	-- 设置当前连锁的操作信息：自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果处理：获取对象卡组，洗回卡组并按需洗切卡组，若实际有卡回到卡组或额外卡组则中断效果后抽1张卡。【缺陷提示】第72行仅判 FilterCount<=0，第73行直接对未过滤的 tg 调用 SendtoDeck。
function c2287848.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的全部对象卡组
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not tg or tg:FilterCount(Card.IsRelateToEffect,nil,e)<=0 then return end
	-- 【真实脚本缺陷 / YGO351】第72行仅用 tg:FilterCount(Card.IsRelateToEffect,nil,e)<=0 判断至少有1张仍关联，未先执行 tg=tg:Filter(Card.IsRelateToEffect,nil,e)，直接对未过滤的原组 tg 执行 Duel.SendtoDeck。若5只对象中部分在连锁处理前离场/不再关联，只要仍有至少1只关联，其余已失去关联的对象也会被错误洗回卡组；应先用 :Filter 过滤再执行 SendtoDeck。
	Duel.SendtoDeck(tg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	-- 获取上一次 SendtoDeck 实际操作到的卡片组
	local g=Duel.GetOperatedGroup()
	-- 若实际返回的卡中有回到主卡组的卡，则洗切自己卡组
	if g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then Duel.ShuffleDeck(tp) end
	local ct=g:FilterCount(Card.IsLocation,nil,LOCATION_DECK+LOCATION_EXTRA)
	if ct>0 then
		-- 中断当前效果处理（使返回卡组与抽卡视为不同时处理）
		Duel.BreakEffect()
		-- 自己以效果原因抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
