--太陽神の守護者－神・スライム
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：这张卡发动后变成持有以下效果的效果怪兽（水族·水·10星·攻/守3000）在怪兽区域守备表示特殊召唤（也当作陷阱卡使用）。
-- ●这张卡特殊召唤的场合才能发动。从卡组把1张「太阳神」卡加入手卡。对方回合用这个效果把怪兽加入手卡的场合，可以再把那只怪兽特殊召唤。
-- ●这张卡不会被效果破坏。
local s,id,o=GetID()
-- 初始化「太阳神的守护者-神·史莱姆」的效果：注册①卡的发动（特殊召唤自身为陷阱怪兽，每回合只能发动1张）、作为怪兽时的特殊召唤诱发检索/特招「太阳神」卡效果，以及不会成为效果破坏对象的永续抗性效果
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：这张卡发动后变成持有以下效果的效果怪兽（水族·水·10星·攻/守3000）在怪兽区域守备表示特殊召唤（也当作陷阱卡使用）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ●这张卡特殊召唤的场合才能发动。从卡组把1张「太阳神」卡加入手卡。对方回合用这个效果把怪兽加入手卡的场合，可以再把那只怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索效果"
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(s.condition)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ●这张卡不会被效果破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e3:SetCondition(s.condition)
	e3:SetValue(1)
	c:RegisterEffect(e3)
end
-- 卡发动时的目标设定与可发动性检查：确认费用检查通过、自己怪兽区有空位，且玩家能将自身作为10星水族·水属性·攻守3000的「太阳神」陷阱效果怪兽特殊召唤
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 检查自己主要怪兽区域是否存在至少1个可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查控制者是否能以10星·水族·水属性·攻3000/守3000·效果陷阱怪兽（属于「太阳神」字段）的面板将这张卡特殊召唤
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1ef,TYPES_EFFECT_TRAP_MONSTER,3000,3000,10,RACE_AQUA,ATTRIBUTE_WATER) end
	-- 向引擎登记卡的发动将把这张卡自身特殊召唤的预期操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 卡发动时的效果处理：确认自身仍在连锁关联且能作为陷阱效果怪兽特殊召唤后，为其赋予效果怪兽属性并以表侧守备表示特殊召唤到自己怪兽区
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() then return end
	-- 在效果处理时再次确认控制者能够将符合指定参数的陷阱效果怪兽特殊召唤到自己场上
	if not Duel.IsPlayerCanSpecialSummonMonster(tp,id,0x1ef,TYPES_EFFECT_TRAP_MONSTER,3000,3000,10,RACE_AQUA,ATTRIBUTE_WATER) then return end
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 将这张卡以自身效果的特殊召唤方式（SUMMON_VALUE_SELF）表侧守备表示特殊召唤到自己场上
	Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP_DEFENSE)
end
-- 怪兽效果的适用条件判定：确认这张卡是通过自身陷阱效果（SUMMON_VALUE_SELF）特殊召唤上场的
function s.condition(e)
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF
end
-- 过滤函数：筛选卡名含有「太阳神」且能加入手卡的卡
function s.thfilter(c)
	return c:IsSetCard(0x1ef) and c:IsAbleToHand()
end
-- 检索效果的目标设定：确认这张卡仍在怪兽区且卡组中存在至少1张可加入手卡的「太阳神」卡，并登记检索操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsLocation(LOCATION_MZONE)
		-- 检查自己卡组中是否存在至少1张能加入手卡的「太阳神」卡
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向引擎登记该效果将从自己卡组把1张卡加入手卡的预期操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 检索效果的处理函数：从卡组选1张「太阳神」卡加入手卡并向对方确认；若在对方回合把怪兽加入手卡且自身场上仍有空位能特殊召唤该怪兽，则可选择将其特殊召唤
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送「请选择要加入手牌的卡」的界面选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让控制者从自己卡组中选择1张符合条件的「太阳神」卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	local tc=g:GetFirst()
	if g:GetCount()>0 then
		-- 以效果将选中的「太阳神」卡加入控制者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家展示并确认加入手卡的「太阳神」卡
		Duel.ConfirmCards(1-tp,tc)
		-- 检查该卡是否成功进入手卡、当前是否为对方回合，以及该卡（若为怪兽）是否满足被控制者特殊召唤的条件
		if tc:IsLocation(LOCATION_HAND) and Duel.GetTurnPlayer()==1-tp and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
			-- 检查自己怪兽区是否至少有1个空位，并询问控制者是否将刚加入手卡的该怪兽特殊召唤
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否特殊召唤？"
			-- 插入处理断点，使「加入手卡」与「特殊召唤」视为不同时处理
			Duel.BreakEffect()
			-- 将刚加入手卡的该「太阳神」怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
