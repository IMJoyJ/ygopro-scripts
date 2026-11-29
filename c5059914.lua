--アマゾネス救出劇
local s,id,o=GetID()
-- 注册记述卡名「鹰身女郎」以及这张卡的①特殊召唤并弹回怪兽、②墓地除外回收怪兽、③满足条件时盖放回合可发动的效果
function s.initial_effect(c)
	-- 在卡片信息中记录记述卡名「鹰身女郎」(76812113)
	aux.AddCodeList(c,76812113)
	-- 这个卡名的①②的效果1回合各能使用1次。①：以场上1只怪兽为对象才能发动。从手卡·卡组把1只「亚马逊」怪兽或「鹰身」怪兽特殊召唤，那之后作为对象的怪兽回到手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。从自己的墓地·除外状态的怪兽之中选1只「亚马逊」怪兽或「鹰身」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	-- 设置发动代价为将墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- 只要自己场上有「鹰身女郎」或「亚马逊」怪兽存在，这张卡在盖放的回合也能发动。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
	e3:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e3:SetCondition(s.actcon)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选可特殊召唤的「亚马逊」(0x4)或「鹰身」(0x64)怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x4,0x64) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标检查与取对象函数：确认场上有可回手卡的怪兽且自己手卡·卡组有可特殊召唤怪兽，选取场上1只怪兽为对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsAbleToHand() end
	-- 检查双方怪兽区是否存在至少1只可返回手卡的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 检查自己怪兽区是否有至少1个可用空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡·卡组是否存在至少1只可特殊召唤的「亚马逊」或「鹰身」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 向玩家tp发送选择要返回手卡怪兽的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家tp从双方怪兽区选择1只可返回手卡的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置本次效果操作信息为使对象怪兽回到手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 设置本次效果操作信息为从自己手卡·卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ①效果的处理函数：从手卡·卡组特殊召唤1只「亚马逊」或「鹰身」怪兽，成功后使对象怪兽回到手卡
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果选取的对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若自己怪兽区没有可用空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家tp发送选择要特殊召唤怪兽的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从自己手卡·卡组选择1只「亚马逊」或「鹰身」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	-- 若成功选择并表侧表示特殊召唤该怪兽
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0
		and tc and tc:IsRelateToChain() then
		-- 将对象怪兽以效果返回其持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- 过滤函数：筛选表侧表示（含墓地与表侧除外）且可加入手卡的「亚马逊」或「鹰身」怪兽
function s.thfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x4,0x64) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ②效果的目标检查：确认自己墓地或除外状态存在目标怪兽并设置加入手卡操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地或除外区是否存在至少1只可加入手卡的「亚马逊」或「鹰身」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 设置本次效果操作信息为从自己墓地·除外状态把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- ②效果的处理函数：从自己墓地·除外状态选1只「亚马逊」或「鹰身」怪兽加入手卡并向对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送选择要加入手卡卡片的提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 受王家长眠之谷限制过滤，让玩家tp从自己墓地·除外区选择1只目标怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil)
	if g:GetCount()>0 then
		-- 为所选卡片显示提示选择动画
		Duel.HintSelection(g)
		-- 将所选怪兽以效果加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家确认加入手卡的怪兽
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 过滤函数：检查卡片是否为表侧表示的「鹰身女郎」(76812113)或「亚马逊」(0x4)怪兽
function s.acfilter(c)
	return c:IsFaceup() and (c:IsCode(76812113) or c:IsSetCard(0x4) and c:IsType(TYPE_MONSTER))
end
-- ③效果的适用条件检查：自己场上是否存在表侧表示的「鹰身女郎」或「亚马逊」怪兽
function s.actcon(e)
	-- 检查自己场上是否存在至少1张符合条件的「鹰身女郎」或「亚马逊」怪兽
	return Duel.IsExistingMatchingCard(s.acfilter,e:GetHandlerPlayer(),LOCATION_ONFIELD,0,1,nil)
end
