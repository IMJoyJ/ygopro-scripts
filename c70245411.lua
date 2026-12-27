--トイポット
-- 效果：
-- ①：1回合1次，丢弃1张手卡才能发动。自己从卡组抽1张，给双方确认。确认的卡是「毛绒动物」怪兽的场合，可以从手卡把1只怪兽特殊召唤。不是的场合，那张抽到的卡丢弃。
-- ②：这张卡被送去墓地的场合才能发动。从卡组把1只「锋利小鬼·剪刀」或者1只「毛绒动物」怪兽加入手卡。
function c70245411.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，丢弃1张手卡才能发动。自己从卡组抽1张，给双方确认。确认的卡是「毛绒动物」怪兽的场合，可以从手卡把1只怪兽特殊召唤。不是的场合，那张抽到的卡丢弃。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(70245411,0))  --"抽1张卡"
	e2:SetCategory(CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c70245411.spcost)
	e2:SetTarget(c70245411.sptg)
	e2:SetOperation(c70245411.spop)
	c:RegisterEffect(e2)
	-- ②：这张卡被送去墓地的场合才能发动。从卡组把1只「锋利小鬼·剪刀」或者1只「毛绒动物」怪兽加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(70245411,1))  --"卡组1只怪兽加入手卡"
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetTarget(c70245411.thtg)
	e3:SetOperation(c70245411.thop)
	c:RegisterEffect(e3)
end
-- 定义①效果e2的代价函数spcost：检查并丢弃1张手卡作为发动代价。
function c70245411.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价合法性检查：确认自己手卡中至少有1张除本卡以外可丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让玩家选择1张手卡以代价形式丢弃。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 定义①效果e2的目标检查函数sptg：检查自己是否可以抽1张卡，并登记抽卡操作信息。
function c70245411.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己可以效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 设置连锁操作信息：声明本次效果将由自己抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义特殊召唤过滤函数spfilter：筛选可由本效果常规特殊召唤的怪兽。
function c70245411.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果e2的处理函数spop：抽1张并给对方确认，若是「毛绒动物」怪兽则可从手卡特殊召唤1只怪兽，否则丢弃该抽到的卡，最后洗切手卡。
function c70245411.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行效果抽1张卡，若未能成功抽卡则终止后续处理。
	if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
	-- 获取刚才抽到的那1张卡tc。
	local tc=Duel.GetOperatedGroup():GetFirst()
	-- 向对方确认抽到的卡片tc。
	Duel.ConfirmCards(1-tp,tc)
	if tc:IsSetCard(0xa9) and tc:IsType(TYPE_MONSTER) then
		-- 若抽到的是「毛绒动物」怪兽但自己怪兽区已无空位，则直接结束后续特召分支处理。
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 获取自己手卡中所有可被特殊召唤的怪兽组g。
		local g=Duel.GetMatchingGroup(c70245411.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
		-- 若手卡存在可特召怪兽，询问玩家是否从手卡特殊召唤1只怪兽。
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(70245411,2)) then  --"是否特殊召唤？"
			-- 中断效果处理，使抽卡确认与之后的特殊召唤视为非同时进行。
			Duel.BreakEffect()
			-- 向自己发送选择提示：请选择要特殊召唤的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sc=g:Select(tp,1,1,nil)
			-- 将所选怪兽sc以表侧表示特殊召唤到自己场上。
			Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
		end
	else
		-- 中断效果处理，使抽卡确认与之后的丢弃视为非同时进行。
		Duel.BreakEffect()
		-- 【真实脚本缺陷 / YGO402】若抽到的卡不是「毛绒动物」怪兽，将其以效果丢弃送去墓地。但e2的SetCategory仅写了CATEGORY_DRAW+CATEGORY_SPECIAL_SUMMON，未包含手卡丢弃对应的CATEGORY_HANDES（也未包含静态分析因SendtoGrave提示的CATEGORY_TOGRAVE），与特召分支已写入SetCategory不对称。影响：依赖分类检测的判定或AI逻辑无法识别未命中分支包含丢弃/送墓处理。正确思路：依据OCG脚本惯例在e2:SetCategory中补充CATEGORY_HANDES（若需严格满足SendtoGrave映射则评估是否一并包含CATEGORY_TOGRAVE）。
		Duel.SendtoGrave(tc,REASON_EFFECT+REASON_DISCARD)
	end
	-- 洗切自己的手卡以重置公开信息状态。
	Duel.ShuffleHand(tp)
end
-- 定义②效果e3的检索过滤函数filter：筛选卡名为「锋利小鬼·剪刀」或「毛绒动物」怪兽且可加入手卡的卡。
function c70245411.filter(c)
	return (c:IsCode(30068120) or (c:IsSetCard(0xa9) and c:IsType(TYPE_MONSTER))) and c:IsAbleToHand()
end
-- 定义②效果e3的目标检查函数thtg：确认卡组存在符合filter条件的卡，并登记从卡组加入手卡的操作信息。
function c70245411.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己卡组中至少存在1张「锋利小鬼·剪刀」或「毛绒动物」怪兽且能加入手卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c70245411.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：声明本次效果将从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义②效果e3的处理函数thop：从卡组选1张符合条件的卡加入手卡并给对方确认。
function c70245411.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组中选择1张「锋利小鬼·剪刀」或「毛绒动物」怪兽。
	local g=Duel.SelectMatchingCard(tp,c70245411.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡片组g以效果加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认所检索加入手卡的卡片组g。
		Duel.ConfirmCards(1-tp,g)
	end
end
