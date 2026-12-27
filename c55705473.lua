--バオバブーン
-- 效果：
-- ①：这张卡召唤·特殊召唤成功的场合才能发动。自己从卡组抽1张，那之后选1张手卡回到卡组最上面或者最下面。
-- ②：这张卡被战斗·效果破坏的场合才能发动。从卡组把「狒狒面包树」任意数量特殊召唤。
function c55705473.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤成功的场合才能发动。自己从卡组抽1张，那之后选1张手卡回到卡组最上面或者最下面。（注意：e1及其克隆e2的SetCategory漏写了CATEGORY_TODECK，详见第43行）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55705473,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetTarget(c55705473.drtg)
	e1:SetOperation(c55705473.drop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡被战斗·效果破坏的场合才能发动。从卡组把「狒狒面包树」任意数量特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(55705473,3))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetCondition(c55705473.spcon)
	e3:SetTarget(c55705473.sptg)
	e3:SetOperation(c55705473.spop)
	c:RegisterEffect(e3)
end
-- 效果①的目标检查函数：检查自己能否抽1张卡并设置对象玩家与抽卡数量（未登记CATEGORY_TODECK操作信息）
function c55705473.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时点检查：判断自己是否可以因效果从卡组抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将当前连锁的对象玩家设置为自己tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数（抽卡数）设置为1
	Duel.SetTargetParam(1)
	-- 登记抽卡操作信息：预计自己抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果①的处理函数：抽1张卡，若成功则再选1张手卡回到卡组最上面或最下面
function c55705473.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁获取对象玩家p与抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果抽d张卡；若未能抽到卡则终止后续处理
	if Duel.Draw(p,d,REASON_EFFECT)<1 then return end
	-- 向自己提示选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己手卡中选择1张可以返回卡组的卡
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		-- 中断当前效果，使抽卡与手卡回卡组视为不同时处理
		Duel.BreakEffect()
		-- 让玩家选择将手卡放回卡组最上面（选项0）还是最下面（选项1）
		if Duel.SelectOption(tp,aux.Stringid(55705473,1),aux.Stringid(55705473,2))==0 then  --"回到卡组最上面/回到卡组最下面"
			-- 【真缺陷 / YGO402】将所选手卡以效果放回卡组最上面；e1的SetCategory仅写了CATEGORY_DRAW，漏掉了CATEGORY_TODECK（克隆出的e2同样受影响），且drtg中也未登记CATEGORY_TODECK操作信息。应将e1的SetCategory补全为CATEGORY_DRAW+CATEGORY_TODECK
			Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT)
		else
			-- 将所选手卡以效果放回卡组最下面（同第43行，e1/e2的SetCategory漏写了CATEGORY_TODECK）
			Duel.SendtoDeck(g,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
		end
	end
end
-- 效果②的发动条件：判断这张卡是否因效果破坏或战斗破坏而触发
function c55705473.spcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_EFFECT+REASON_BATTLE)~=0
end
-- 过滤函数：判断卡片卡名是否为「狒狒面包树」（55705473）且能以效果特殊召唤
function c55705473.spfilter(c,e,tp)
	return c:IsCode(55705473) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标检查函数：检查自己怪兽区是否有空位且卡组存在满足spfilter的卡
function c55705473.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区可用格数是否大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在可特殊召唤的「狒狒面包树」
		and Duel.IsExistingMatchingCard(c55705473.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记特殊召唤操作信息：预计从自己卡组特殊召唤至少1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果②的处理函数：根据可用怪兽区数量（受青眼精灵龙限制）从卡组特殊召唤任意数量的「狒狒面包树」
function c55705473.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区的可用空位数ct
	local ct=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ct<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=1 end
	-- 向自己提示选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1至ct只满足spfilter条件的「狒狒面包树」
	local g=Duel.SelectMatchingCard(tp,c55705473.spfilter,tp,LOCATION_DECK,0,1,ct,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「狒狒面包树」以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
