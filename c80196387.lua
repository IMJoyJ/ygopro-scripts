--天啓の薔薇の鐘
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：从卡组把1只攻击力2400以上的植物族怪兽加入手卡。
-- ②：把墓地的这张卡除外才能发动。从手卡把1只攻击力2400以上的植物族怪兽特殊召唤。
function c80196387.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：从卡组把1只攻击力2400以上的植物族怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(80196387,0))  --"卡组检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,80196387)
	e1:SetTarget(c80196387.target)
	e1:SetOperation(c80196387.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。从手卡把1只攻击力2400以上的植物族怪兽特殊召唤。（【缺陷】第17行误将e2:SetDescription写成e1:SetDescription，覆盖了①效果的描述且导致②效果无描述）
	local e2=Effect.CreateEffect(c)
	-- 【缺陷/YGO324】真实脚本缺陷：复制粘贴漏改变量名，e1已完成RegisterEffect注册后又调用了e1:SetDescription(aux.Stringid(80196387,1))，导致①效果「卡组检索」的描述被覆盖为「特殊召唤」，而正在配置的②效果e2没有设置描述文本。正确写法应改为：e2:SetDescription(aux.Stringid(80196387,1))
	e1:SetDescription(aux.Stringid(80196387,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,80196387)
	-- 设置②效果的发动代价为将墓地中的这张卡自身表侧表示除外(aux.bfgcost)
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c80196387.sptg)
	e2:SetOperation(c80196387.spop)
	c:RegisterEffect(e2)
end
-- 定义检索过滤函数filter：筛选攻击力2400以上、植物族且可加入手卡的怪兽
function c80196387.filter(c)
	return c:IsAttackAbove(2400) and c:IsRace(RACE_PLANT) and c:IsAbleToHand()
end
-- ①效果的target函数target：检查卡组是否存在满足filter条件的怪兽并登记加入手卡操作信息
function c80196387.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组中是否存在至少1只满足filter条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c80196387.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记CATEGORY_TOHAND操作信息，预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的operation函数activate：从卡组选择1只攻击力2400以上的植物族怪兽加入手卡并向对方展示
function c80196387.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送提示消息，要求选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只满足filter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c80196387.filter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		-- 将选中的怪兽g以效果加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的怪兽g
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义特召过滤函数spfilter：筛选攻击力2400以上、植物族且可被本效果特殊召唤的怪兽
function c80196387.spfilter(c,e,tp)
	return c:IsAttackAbove(2400) and c:IsRace(RACE_PLANT) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的target函数sptg：检查自己怪兽区空位及手卡是否存在满足spfilter条件的怪兽
function c80196387.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查手卡中是否存在至少1只满足spfilter条件的可特殊召唤怪兽
		and Duel.IsExistingMatchingCard(c80196387.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，预计从自己手卡特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ②效果的operation函数spop：从手卡选择1只攻击力2400以上的植物族怪兽表侧表示特殊召唤
function c80196387.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己怪兽区已无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家tp发送提示消息，要求选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只满足spfilter条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c80196387.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将选中的怪兽g以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
