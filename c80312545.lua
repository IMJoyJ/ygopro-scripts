--七精の解門
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：作为这张卡的发动时的效果处理，把「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中1只或者有那其中任意种的卡名记述的1只怪兽从卡组加入手卡。
-- ②：1回合1次，丢弃1张手卡才能发动。从自己墓地把1只攻击力和守备力是0的恶魔族怪兽特殊召唤。
-- ③：1回合1次，自己场上有10星怪兽存在的场合才能发动。从自己墓地把1张永续魔法卡加入手卡。
function c80312545.initial_effect(c)
	-- 登记卡片文本中记载了「神炎皇 乌利亚」(6007213)、「降雷皇 哈蒙」(32491822)、「幻魔皇 拉比艾尔」(69890967)的卡名
	aux.AddCodeList(c,6007213,32491822,69890967)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡的发动时的效果处理，把「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」的其中1只或者有那其中任意种的卡名记述的1只怪兽从卡组加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,80312545+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c80312545.target)
	e1:SetOperation(c80312545.activate)
	c:RegisterEffect(e1)
	-- ②：1回合1次，丢弃1张手卡才能发动。从自己墓地把1只攻击力和守备力是0的恶魔族怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(80312545,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c80312545.spcost)
	e2:SetTarget(c80312545.sptg)
	e2:SetOperation(c80312545.spop)
	c:RegisterEffect(e2)
	-- ③：1回合1次，自己场上有10星怪兽存在的场合才能发动。从自己墓地把1张永续魔法卡加入手卡。（【缺陷】第33行误将e3:SetCondition(c80312545.thcon)写成了e3:SetCost(c80312545.thcon)）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(80312545,1))  --"墓地回收"
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	-- 【缺陷/YGO366】真实脚本缺陷：误将SetCondition写成SetCost，把无chk形参(<9参)且无任何代价支付动作的纯条件函数c80312545.thcon注册为了e3的cost。这导致发动阶段thcon会被当作cost反复调用（忽略chk参数且返回布尔值），并绕过了引擎对Condition的正常语义与校验流程。正确写法应改为：e3:SetCondition(c80312545.thcon)
	e3:SetCost(c80312545.thcon)
	e3:SetTarget(c80312545.thtg)
	e3:SetOperation(c80312545.thop)
	c:RegisterEffect(e3)
end
-- 定义检索过滤函数filter：筛选三幻魔本体或文本记载了任意一种三幻魔卡名的怪兽且可加入手卡
function c80312545.filter(c)
	return (c:IsCode(6007213,32491822,69890967)
		-- 检查卡片是否记载了「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」中任意一种的卡名、属于怪兽卡且可加入手卡
		or ((aux.IsCodeListed(c,6007213) or aux.IsCodeListed(c,32491822) or aux.IsCodeListed(c,69890967)) and c:IsType(TYPE_MONSTER))) and c:IsAbleToHand()
end
-- ①效果的target函数target：检查卡组是否存在满足filter条件的卡并登记加入手卡操作信息
function c80312545.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1张满足filter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c80312545.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记CATEGORY_TOHAND操作信息，预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的operation函数activate：从卡组选择1张满足filter条件的卡加入手卡并向对方展示
function c80312545.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送提示消息，要求选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足filter条件的卡
	local g=Duel.SelectMatchingCard(tp,c80312545.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡g以效果加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的卡g
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果的cost函数spcost：检查手卡是否存在可丢弃的卡并在发动时丢弃1张手卡作为代价
function c80312545.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1张可被丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家tp选择1张手卡以代价丢弃(REASON_COST+REASON_DISCARD)
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ②效果的spfilter：筛选攻击力0、守备力0、恶魔族且可被本效果特殊召唤的怪兽
function c80312545.spfilter(c,e,tp)
	return c:IsAttack(0) and c:IsDefense(0) and c:IsRace(RACE_FIEND) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的target函数sptg：检查自己怪兽区空位及墓地是否存在满足spfilter条件的怪兽并登记操作信息
function c80312545.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区有空位且墓地中存在至少1只满足spfilter条件的可特召怪兽
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(c80312545.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，预计从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果的operation函数spop：从自己墓地选择1只攻守皆0的恶魔族怪兽（经过王家长眠之谷过滤）特殊召唤
function c80312545.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家tp发送提示消息，要求选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只满足spfilter且受王家长眠之谷过滤后的怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c80312545.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽g以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义条件过滤函数ffilter：筛选表侧表示且等级为10的怪兽
function c80312545.ffilter(c)
	return c:IsFaceup() and c:IsLevel(10)
end
-- ③效果的条件函数thcon：检查自己怪兽区是否存在表侧表示的10星怪兽（注意：被e3误注册为SetCost，应改为SetCondition）
function c80312545.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只满足ffilter条件的10星怪兽
	return Duel.IsExistingMatchingCard(c80312545.ffilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义回收过滤函数thfilter：筛选墓地中可加入手卡的永续魔法卡
function c80312545.thfilter(c)
	return c:IsType(TYPE_CONTINUOUS) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- ③效果的target函数thtg：检查墓地是否存在可回收的永续魔法卡并登记加入手卡操作信息
function c80312545.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地中是否存在至少1张满足thfilter条件的永续魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c80312545.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 登记CATEGORY_TOHAND操作信息，预计从自己墓地将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- ③效果的operation函数thop：从自己墓地选择1张永续魔法卡（经过王家长眠之谷过滤）加入手卡并向对方展示
function c80312545.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送提示消息，要求选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张满足thfilter且受王家长眠之谷过滤后的永续魔法卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c80312545.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的永续魔法卡g以效果加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的永续魔法卡g
		Duel.ConfirmCards(1-tp,g)
	end
end
