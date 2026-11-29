--Half Slice of Nickeline
local s,id,o=GetID()
-- 注册这张卡的两个诱发选发效果：从卡组特殊召唤时检索4星以下岩石族怪兽，以及作为同调素材送去墓地时追加通常召唤岩石族怪兽
function s.initial_effect(c)
	-- ①：这张卡从卡组特殊召唤的场合才能发动。从卡组把这个卡名以外的1只4星以下的岩石族怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：这张卡作为同调素材送去墓地的场合才能发动（伤害步骤以外）。进行1只岩石族怪兽的召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.sumcon)
	e2:SetTarget(s.sumtg)
	e2:SetOperation(s.sumop)
	c:RegisterEffect(e2)
end
-- 效果①的发动条件检查：确认这张卡是否从卡组特殊召唤
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonLocation(LOCATION_DECK)
end
-- 过滤函数：筛选卡组中除这个卡名以外、等级4以下且能加入手卡的岩石族怪兽
function s.thfilter(c)
	return c:IsRace(RACE_ROCK) and c:IsLevelBelow(4) and c:IsAbleToHand() and not c:IsCode(id)
end
-- 效果①的目标检查：确认自己卡组存在符合条件的岩石族怪兽并声明检索加入手卡的操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1只满足条件的岩石族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 声明将从自己卡组把1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果①的处理：从自己卡组选1只满足条件的岩石族怪兽加入手卡并向对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示，让玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组中选择1只符合条件的岩石族怪兽
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 效果②的发动条件检查：确认这张卡在墓地且作为同调素材送去墓地，同时当前不在伤害步骤或伤害计算时
function s.sumcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗所处的阶段
	local ph=Duel.GetCurrentPhase()
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_SYNCHRO
		and ph~=PHASE_DAMAGE and ph~=PHASE_DAMAGE_CAL
end
-- 过滤函数：筛选忽略通常召唤次数限制后可以进行通常召唤的岩石族怪兽
function s.sumfilter(c)
	return c:IsRace(RACE_ROCK) and c:IsSummonable(true,nil)
end
-- 效果②的目标检查：确认手卡或场上存在可通常召唤的岩石族怪兽并声明召唤操作信息
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡或怪兽区是否存在可忽略次数限制进行通常召唤的岩石族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil) end
	-- 声明将进行通常召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
-- 效果②的处理：从手卡或场上选1只岩石族怪兽并忽略通常召唤次数限制进行通常召唤
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送提示，让玩家选择要召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
	-- 从自己手卡或场上选择1只符合条件的岩石族怪兽
	local tc=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil):GetFirst()
	if tc then
		-- 忽略通常召唤次数限制，对选中的岩石族怪兽执行通常召唤
		Duel.Summon(tp,tc,true,nil)
	end
end
