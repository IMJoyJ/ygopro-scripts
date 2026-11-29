--転生炎獣マーコール
local s,id,o=GetID()
-- 初始化卡片效果：注册召唤·特殊召唤成功时检索「转生炎兽」魔陷的效果（e1/e2）、作为炎属性高连接值连接素材送墓时从卡组特召怪兽的效果（e3），以及炎属性以外特召限制的自定义活动计数器。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次，发动这些效果的回合，自己不是炎属性怪兽不能特殊召唤。①：这张卡召唤·特殊召唤成功的场合才能发动。从自己的卡组·墓地把1张「转生炎兽」魔法·陷阱卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡作为炎属性·连接3以上的连接怪兽的连接素材送去墓地的场合才能发动。从卡组把1只电子界族·炎属性怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BE_MATERIAL)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.spcon)
	e3:SetCost(s.cost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- 注册ID为id的自定义特殊召唤活动计数器，用于记录本回合是否曾特殊召唤过非表侧表示炎属性怪兽。
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 自定义计数器过滤函数：仅表侧表示且为炎属性的怪兽返回true（不计数），其余情况返回false以触发特召限制计数。
function s.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsFaceup()
end
-- 效果①②共用的发动代价函数：检查本回合未曾特殊召唤过炎属性以外的怪兽，并施加直到回合结束的炎属性特召限制誓约。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 费用检查：确认本回合玩家tp的自定义特召活动计数为0（未曾特殊召唤过非表侧表示炎属性怪兽）。
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 发动这些效果的回合，自己不是炎属性怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向决斗引擎注册该回合结束前生效的字段级誓约效果，禁止玩家tp特殊召唤炎属性以外的怪兽。
	Duel.RegisterEffect(e1,tp)
end
-- 誓约效果的特殊召唤限制目标函数：对非炎属性怪兽返回true（禁止特殊召唤）。
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsAttribute(ATTRIBUTE_FIRE)
end
-- 检索过滤函数：筛选属于「转生炎兽」字段、为魔法或陷阱卡且可以加入手卡的卡片。
function s.thfilter(c)
	return c:IsSetCard(0x119) and c:IsType(TYPE_SPELL+TYPE_TRAP)
		and c:IsAbleToHand()
end
-- 效果①的目标函数：检查卡组或墓地是否存在可检索的「转生炎兽」魔法·陷阱卡，并登记加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 目标检查：确认玩家tp的卡组或墓地中至少存在1张满足s.thfilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	-- 向引擎声明本次连锁将从tp的卡组或墓地把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- 效果①的处理函数：让玩家从卡组·墓地选择1张不受「王家长眠之谷」影响的「转生炎兽」魔法·陷阱卡加入手卡并给对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 发送选择提示消息，提示玩家tp选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从卡组和墓地中选出1张满足s.thfilter且不受王家长眠之谷效果影响的卡。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		-- 将选中的卡以效果原因加入玩家手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开展示刚加入手卡的卡片。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 效果②的发动条件函数：判断此卡是否在墓地、因作为连接素材离场，且连接召唤的怪兽为炎属性、连接数3以上。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local rc=c:GetReasonCard()
	return c:IsLocation(LOCATION_GRAVE) and r==REASON_LINK
		and rc:IsAttribute(ATTRIBUTE_FIRE) and rc:GetLink()>=3
end
-- 特召过滤函数：筛选卡组中电子界族、炎属性且可被正常特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_CYBERSE) and c:IsAttribute(ATTRIBUTE_FIRE)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标函数前半部分：检查己方怪兽区是否有空位且卡组存在满足特召条件的怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 目标检查：确认玩家tp的主要怪兽区至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 目标检查：确认玩家tp的卡组中存在至少1只符合s.spfilter的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 向引擎声明本次连锁将从tp的卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果②的处理函数：确认怪兽区空位后，从卡组选择1只炎属性·电子界族怪兽以表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理阶段再次确认玩家tp的怪兽区是否有可用空位，无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 发送选择提示消息，提示玩家tp选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从卡组中选择1只满足s.spfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤到玩家tp的场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
