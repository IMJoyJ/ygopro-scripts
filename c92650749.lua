--マチュア・クロニクル
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：每次「于贝尔」怪兽或者有「于贝尔」的卡名记述的怪兽特殊召唤，给这张卡放置1个年代记指示物。
-- ②：可以把自己场上的年代记指示物的以下数量取除，那个效果发动。
-- ●1：从自己墓地把1只「于贝尔」特殊召唤。
-- ●2：自己的除外状态的1张卡加入手卡。
-- ●3：从卡组选1张卡除外。
-- ●4：场上1张卡破坏。
-- ●5：从卡组把1张「超融合」加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：启用年代记指示物（0x25），记述卡名「于贝尔」（78371393）及系列「于贝尔」（0x1a5），注册永续发动e1、放置指示物e2及5个取除指示物起动效果e3~e7（注：e7漏写CATEGORY_SEARCH）
function s.initial_effect(c)
	c:EnableCounterPermit(0x25)
	-- 注册卡名记述列表：记载了「于贝尔」（78371393）
	aux.AddCodeList(c,78371393)
	-- 注册系列怪兽列表：记载了「于贝尔」（0x1a5）系列怪兽
	aux.AddSetNameMonsterList(c,0x1a5)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：每次「于贝尔」怪兽或者有「于贝尔」的卡名记述的怪兽特殊召唤，给这张卡放置1个年代记指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetOperation(s.counter)
	c:RegisterEffect(e2)
	-- ②：可以把自己场上的年代记指示物的以下数量取除，那个效果发动。●1：从自己墓地把1只「于贝尔」特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetDescription(aux.Stringid(id,0))  --"1：从自己墓地把1只「于贝尔」特殊召唤"
	e3:SetCountLimit(1,id)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(s.cost1)
	e3:SetTarget(s.tg1)
	e3:SetOperation(s.op1)
	c:RegisterEffect(e3)
	-- ●2：自己的除外状态的1张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetDescription(aux.Stringid(id,1))  --"2：自己的除外状态的1张卡加入手卡"
	e4:SetCountLimit(1,id)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCost(s.cost2)
	e4:SetTarget(s.tg2)
	e4:SetOperation(s.op2)
	c:RegisterEffect(e4)
	-- ●3：从卡组选1张卡除外。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_REMOVE)
	e5:SetDescription(aux.Stringid(id,2))  --"3：从卡组选1张卡除外"
	e5:SetCountLimit(1,id)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCost(s.cost3)
	e5:SetTarget(s.tg3)
	e5:SetOperation(s.op3)
	c:RegisterEffect(e5)
	-- ●4：场上1张卡破坏。
	local e6=Effect.CreateEffect(c)
	e6:SetCategory(CATEGORY_DESTROY)
	e6:SetDescription(aux.Stringid(id,3))  --"4：场上1张卡破坏"
	e6:SetCountLimit(1,id)
	e6:SetType(EFFECT_TYPE_IGNITION)
	e6:SetRange(LOCATION_SZONE)
	e6:SetCost(s.cost4)
	e6:SetTarget(s.tg4)
	e6:SetOperation(s.op4)
	c:RegisterEffect(e6)
	-- ●5：从卡组把1张「超融合」加入手卡。（注：e7漏写CATEGORY_SEARCH，仅设了CATEGORY_TOHAND）
	local e7=Effect.CreateEffect(c)
	e7:SetCategory(CATEGORY_TOHAND)
	e7:SetDescription(aux.Stringid(id,4))  --"5：从卡组把1张「超融合」加入手卡"
	e7:SetCountLimit(1,id)
	e7:SetType(EFFECT_TYPE_IGNITION)
	e7:SetRange(LOCATION_SZONE)
	e7:SetCost(s.cost5)
	e7:SetTarget(s.tg5)
	e7:SetOperation(s.op5)
	c:RegisterEffect(e7)
end
s.mentioned_counter={
	[0x25]=true,
}
-- 定义e2的触发过滤器：怪兽属于「于贝尔」系列或效果文本记述了「于贝尔」（78371393）
function s.cfilter(c)
	-- 检查怪兽是否为「于贝尔」系列或记载了「于贝尔」卡名
	return c:IsSetCard(0x1a5) or aux.IsCodeListed(c,78371393)
end
-- 定义e2的不入连锁处理函数：当特召成功的怪兽组中存在符合条件的怪兽时，给这张卡放置1个年代记指示物
function s.counter(e,tp,eg,ep,ev,re,r,rp)
	if eg:IsExists(s.cfilter,1,nil) then
		e:GetHandler():AddCounter(0x25,1)
	end
end
-- 定义效果●1（e3）的代价函数：检查并从自己场上取除1个年代记指示物
function s.cost1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否能从自己场上以代价取除1个年代记指示物
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x25,1,REASON_COST) end
	-- 向对方提示玩家选择了哪个指示物效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 从自己场上以代价取除1个年代记指示物
	Duel.RemoveCounter(tp,1,0,0x25,1,REASON_COST)
end
-- 定义效果●1的过滤器：卡号为「于贝尔」（78371393）且可被特殊召唤
function s.filter1(c,e,tp)
	return c:IsCode(78371393) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义效果●1的发动目标函数：检查自己怪兽区有空位且墓地存在「于贝尔」
function s.tg1(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否有可用的空格
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在符合条件的「于贝尔」
		and Duel.IsExistingMatchingCard(s.filter1,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁包含从自己墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 定义效果●1的效果处理函数：从自己墓地选择1只「于贝尔」表侧特殊召唤（注：op1传入了ignore_summon_limit=true且nocheck=true，而filter1未忽略条件）
function s.op1(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地（受王家长眠之谷限制）选择1只「于贝尔」
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.filter1),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「于贝尔」以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,true,true,POS_FACEUP)
	end
end
-- 定义效果●2（e4）的代价函数：检查并从自己场上取除2个年代记指示物
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否能从自己场上以代价取除2个年代记指示物
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x25,2,REASON_COST) end
	-- 向对方提示玩家选择了哪个指示物效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 从自己场上以代价取除2个年代记指示物
	Duel.RemoveCounter(tp,1,0,0x25,2,REASON_COST)
end
-- 定义效果●2的过滤器：检查除外状态的卡是否可以加入手卡
function s.filter2(c,e,tp)
	return c:IsAbleToHand()
end
-- 定义效果●2的发动目标函数：检查自己除外状态是否存在可加入手卡的卡
function s.tg2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true
		-- 检查自己除外区域是否存在至少1张可加入手卡的卡
		and Duel.IsExistingMatchingCard(s.filter2,tp,LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 设置当前连锁包含从自己除外区域将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_REMOVED)
end
-- 定义效果●2的效果处理函数：从自己除外状态选择1张卡提示并将之加入手卡
function s.op2(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己除外状态选择1张可加入手卡的卡
	local g=Duel.SelectMatchingCard(tp,s.filter2,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if g:GetCount()>0 then
		-- 向双方展示被选中的除外状态卡片
		Duel.HintSelection(g)
		-- 将选中的除外状态卡片加入手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- 定义效果●3（e5）的代价函数：检查并从自己场上取除3个年代记指示物
function s.cost3(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否能从自己场上以代价取除3个年代记指示物
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x25,3,REASON_COST) end
	-- 向对方提示玩家选择了哪个指示物效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 从自己场上以代价取除3个年代记指示物
	Duel.RemoveCounter(tp,1,0,0x25,3,REASON_COST)
end
-- 定义效果●3的发动目标函数：检查自己卡组是否存在可除外的卡并设置操作信息
function s.tg3(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可被除外的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁包含从自己卡组除外1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_DECK)
end
-- 定义效果●3的效果处理函数：从自己卡组选择1张卡表侧除外
function s.op3(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己卡组选择1张可被除外的卡
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_DECK,0,1,1,nil)
	local tg=g:GetFirst()
	if tg==nil then return end
	-- 将选中的卡组卡片以表侧表示除外
	Duel.Remove(tg,POS_FACEUP,REASON_EFFECT)
end
-- 定义效果●4（e6）的代价函数：检查并从自己场上取除4个年代记指示物
function s.cost4(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否能从自己场上以代价取除4个年代记指示物
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x25,4,REASON_COST) end
	-- 向对方提示玩家选择了哪个指示物效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 从自己场上以代价取除4个年代记指示物
	Duel.RemoveCounter(tp,1,0,0x25,4,REASON_COST)
end
-- 定义效果●4的发动目标函数：检查双方场上是否存在卡并设置破坏操作信息
function s.tg4(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方场上是否存在至少1张卡
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 获取双方场上所有卡用于填充SetOperationInfo
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 设置当前连锁包含破坏场上1张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 定义效果●4的效果处理函数：选择双方场上1张卡提示并破坏
function s.op4(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场上选择1张卡
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	if #g>0 then
		-- 向双方展示被选中准备破坏的卡片
		Duel.HintSelection(g)
		-- 将选中的卡片以效果破坏
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- 定义效果●5（e7）的代价函数：检查并从自己场上取除5个年代记指示物
function s.cost5(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查是否能从自己场上以代价取除5个年代记指示物
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,0,0x25,5,REASON_COST) end
	-- 向对方提示玩家选择了哪个指示物效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 从自己场上以代价取除5个年代记指示物
	Duel.RemoveCounter(tp,1,0,0x25,5,REASON_COST)
end
-- 定义效果●5的过滤器：卡号为「超融合」（48130397）且可加入手卡
function s.filter5(c,e,tp)
	return c:IsAbleToHand() and c:IsCode(48130397)
end
-- 定义效果●5的发动目标函数：检查自己卡组是否存在「超融合」并设置检索操作信息
function s.tg5(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true
		-- 检查自己卡组是否存在至少1张可加入手卡的「超融合」
		and Duel.IsExistingMatchingCard(s.filter5,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- [缺陷 YGO316] 声明从卡组将1张卡加入手卡的操作信息（CATEGORY_TOHAND+LOCATION_DECK），但e7:SetCategory(CATEGORY_TOHAND)漏写了CATEGORY_SEARCH；依赖CATEGORY_SEARCH判定检索效果的逻辑或提示无法正确识别e7，应改为e7:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义效果●5的效果处理函数：从自己卡组选择1张「超融合」加入手卡并向对方确认
function s.op5(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张可加入手卡的「超融合」
	local g=Duel.SelectMatchingCard(tp,s.filter5,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「超融合」加入手卡
		Duel.SendtoHand(g:GetFirst(),nil,REASON_EFFECT)
		-- 向对方确认刚刚从卡组加入手卡的「超融合」
		Duel.ConfirmCards(1-tp,g)
	end
end
