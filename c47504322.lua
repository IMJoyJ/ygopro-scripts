--ウォークライ・ウェント
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己的战士族·地属性怪兽和对方怪兽进行战斗的伤害计算时，支付800基本分才能发动。那只进行战斗的自己怪兽的攻击力直到回合结束时上升800。
-- ②：这张卡被对方的效果从怪兽区域送去墓地的场合才能发动。从手卡·卡组把1只5星以上的「战吼」怪兽特殊召唤。
function c47504322.initial_effect(c)
	-- ①：自己的战士族·地属性怪兽和对方怪兽进行战斗的伤害计算时，支付800基本分才能发动。那只进行战斗的自己怪兽的攻击力直到回合结束时上升800（注意atkop中tc未判空，见id 11）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47504322,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,47504322)
	e1:SetCondition(c47504322.atkcon)
	e1:SetCost(c47504322.atkcost)
	e1:SetOperation(c47504322.atkop)
	c:RegisterEffect(e1)
	-- ②：这张卡被对方的效果从怪兽区域送去墓地的场合才能发动。从手卡·卡组把1只5星以上的「战吼」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47504322,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,47504323)
	e2:SetCondition(c47504322.spcon)
	e2:SetTarget(c47504322.sptg)
	e2:SetOperation(c47504322.spop)
	c:RegisterEffect(e2)
end
-- ①效果的condition函数：获取己方与对方正在战斗的怪兽a、d，确认双方均存在且己方怪兽a为地属性·战士族。
function c47504322.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取由玩家tp控制的正在战斗的怪兽a以及与之战斗的对方怪兽d。
	local a,d=Duel.GetBattleMonster(tp)
	return a and d and a:IsAttribute(ATTRIBUTE_EARTH) and a:IsRace(RACE_WARRIOR)
end
-- ①效果的cost函数：检查并支付800点基本分作为发动代价。
function c47504322.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp当前是否能够支付800点基本分。
	if chk==0 then return Duel.CheckLPCost(tp,800) end
	-- 让玩家tp支付800点基本分。
	Duel.PayLPCost(tp,800)
end
-- ①效果的operation函数：再次获取tp正在战斗的怪兽tc，为其注册攻击力上升800的临时效果直至回合结束（缺陷：未对tc做nil判空，连锁中战斗怪兽离场或易主会直接报错崩溃）。
function c47504322.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 在效果处理时重新获取玩家tp当前正在战斗的怪兽tc（若在连锁中离场或控制权变更则返回nil）。
	local tc=Duel.GetBattleMonster(tp)
	-- 创建一个使tc攻击力上升800、不会被无效且持续至回合结束的单体效果e1并注册给tc（缺陷：未判空tc）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetValue(800)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	-- 【真实缺陷/YGO330】Duel.GetBattleMonster(tp)返回的tc未做判空校验即调用tc:RegisterEffect(e1)；若己方战斗怪兽在伤害计算时的连锁中被破坏、除外、回手或易主，tc将为nil并直接触发Lua运行时崩溃（Attempt to index a nil value）。正确做法是在注册效果前先判断if not tc or tc:IsFacedown() then return end（或结合tc:IsRelateToBattle()）。
	tc:RegisterEffect(e1)
end
-- ②效果的condition函数：确认本卡是被对方的效果（rp==1-tp且REASON_EFFECT）从自己控制（IsPreviousControler(tp)）的怪兽区域送去墓地。
function c47504322.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsReason(REASON_EFFECT)
end
-- 特殊召唤目标过滤函数：要求卡片等级5星以上、「战吼」字段（0x15f）且可被本效果正常特殊召唤。
function c47504322.spfilter(c,e,tp)
	return c:IsLevelAbove(5) and c:IsSetCard(0x15f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的target函数：检查己方怪兽区有空位且手卡或卡组中存在满足spfilter条件的怪兽，并登记特殊召唤操作信息。
function c47504322.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方手卡或卡组中是否存在至少1只满足spfilter条件的5星以上「战吼」怪兽。
		and Duel.IsExistingMatchingCard(c47504322.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记本次连锁的操作信息：特殊召唤分类，不确定具体卡（nil），预计从tp手卡或卡组特殊召唤1只。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_HAND)
end
-- ②效果的operation函数：再次确认怪兽区有空位后，从手卡·卡组选择1只满足spfilter条件的怪兽以表侧表示特殊召唤。
function c47504322.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若己方怪兽区已无空位（<=0）则直接终止不进行特殊召唤。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家tp发送选择提示消息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从己方手卡·卡组选择1只满足spfilter条件的「战吼」怪兽。
	local g=Duel.SelectMatchingCard(tp,c47504322.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将选中的怪兽g以表侧表示特殊召唤到玩家tp场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
