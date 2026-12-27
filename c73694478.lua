--転生の超戦士
-- 效果：
-- 「转生的超战士」在1回合只能发动1张。
-- ①：以自己场上1只「混沌战士」怪兽为对象才能发动。那只怪兽送去墓地，和那只怪兽卡名不同的1只「混沌战士」怪兽无视召唤条件从手卡特殊召唤。
-- ②：自己主要阶段把墓地的这张卡除外，以自己墓地1只「混沌战士」怪兽为对象才能发动。那张卡加入手卡。这个效果在这张卡送去墓地的回合不能发动。
function c73694478.initial_effect(c)
	-- 「转生的超战士」在1回合只能发动1张。①：以自己场上1只「混沌战士」怪兽为对象才能发动。那只怪兽送去墓地，和那只怪兽卡名不同的1只「混沌战士」怪兽无视召唤条件从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,73694478+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c73694478.target)
	e1:SetOperation(c73694478.activate)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段把墓地的这张卡除外，以自己墓地1只「混沌战士」怪兽为对象才能发动。那张卡加入手卡。这个效果在这张卡送去墓地的回合不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCondition(c73694478.thcon)
	-- 设置②效果的发动代价为将墓地的本卡自身除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c73694478.thtg)
	e2:SetOperation(c73694478.thop)
	c:RegisterEffect(e2)
end
-- 定义①效果的对象筛选函数：表侧表示的「混沌战士」怪兽，满足怪兽区格子条件，且手卡存在与其卡名不同的可特殊召唤「混沌战士」怪兽。
function c73694478.filter(c,e,tp,ft)
	return c:IsFaceup() and c:IsSetCard(0x10cf) and (ft>0 or c:GetSequence()<5)
		-- 检查自己手卡中是否存在至少 1 只卡名不同于 c 且可无视召唤条件特召的「混沌战士」怪兽。
		and Duel.IsExistingMatchingCard(c73694478.spfilter,tp,LOCATION_HAND,0,1,nil,c:GetCode(),e,tp)
end
-- 定义①效果的手卡特殊召唤筛选函数：「混沌战士」怪兽、卡名与对象怪兽不同（not c:IsCode(code)）且可无视召唤条件特殊召唤。
function c73694478.spfilter(c,code,e,tp)
	return c:IsSetCard(0x10cf) and not c:IsCode(code) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- 定义①效果的目标处理函数：获取可用怪兽区格子数 ft，校验/选择 1 只自己场上的「混沌战士」怪兽并登记送墓与特殊召唤操作信息。
function c73694478.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 获取自己当前可用的主要怪兽区域空位数 ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c73694478.filter(chkc,e,tp,ft) end
	-- 发动前检查：由于对象怪兽送墓可能腾出主要怪兽区格子，要求 ft>-1 且自己场上存在满足 filter 条件的「混沌战士」怪兽。
	if chk==0 then return ft>-1 and Duel.IsExistingTarget(c73694478.filter,tp,LOCATION_MZONE,0,1,nil,e,tp,ft) end
	-- 向自己玩家发送选择提示：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让自己在自己怪兽区选择 1 只满足 filter 条件的「混沌战士」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c73694478.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp,ft)
	-- 登记当前连锁将把对象怪兽 g 送去墓地（CATEGORY_TOGRAVE，数量 1）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
	-- 登记当前连锁将从自己手卡特殊召唤 1 只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 定义①效果的实际处理函数：将对象怪兽送去墓地，成功后从手卡无视召唤条件特召卡名不同的「混沌战士」怪兽。
function c73694478.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local code=tc:GetCode()
	-- 【真实缺陷 / YGO402】效果 e1 的实际处理明确执行 Duel.SendtoGrave(tc,REASON_EFFECT) 且 target 中也登记了 CATEGORY_TOGRAVE 操作信息，但 e1:SetCategory(CATEGORY_SPECIAL_SUMMON) 漏写了 CATEGORY_TOGRAVE（应为 CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON），可能导致检测效果分类的卡片或系统漏判本卡包含送墓效果。
	if Duel.SendtoGrave(tc,REASON_EFFECT)==0 or not tc:IsLocation(LOCATION_GRAVE) then return end
	-- 向自己玩家发送选择提示：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择 1 只与对象卡名 code 不同且可特召的「混沌战士」怪兽。
	local g=Duel.SelectMatchingCard(tp,c73694478.spfilter,tp,LOCATION_HAND,0,1,1,nil,code,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽无视召唤条件以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)
	end
end
-- 定义②效果的发动条件函数：非送去墓地的回合（aux.exccon）、自己回合且处于主要阶段 1 或主要阶段 2。
function c73694478.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查本卡非本回合送去墓地、当前为自己回合且处于主要阶段 1 或主要阶段 2。
	return aux.exccon(e) and Duel.GetTurnPlayer()==tp and (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
end
-- 定义②效果的对象筛选函数：自己墓地中的「混沌战士」怪兽且可加入手卡。
function c73694478.thfilter(c)
	return c:IsSetCard(0x10cf) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 定义②效果的目标处理函数：校验/选择自己墓地 1 只「混沌战士」怪兽并登记回收至手卡的操作信息。
function c73694478.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c73694478.thfilter(chkc) end
	-- 发动前检查：确认自己墓地存在至少 1 只满足 thfilter 条件的「混沌战士」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c73694478.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送选择提示：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在自己墓地选择 1 只满足 thfilter 条件的「混沌战士」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c73694478.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记当前连锁将把对象怪兽 g 加入手卡（CATEGORY_TOHAND，数量 1）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- 定义②效果的实际处理函数：若对象怪兽仍与本效果相关，则将其加入手卡。
function c73694478.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象怪兽 tc 加入其持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
