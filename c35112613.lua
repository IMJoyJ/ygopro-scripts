--クリフォトン
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：把这张卡从手卡送去墓地，支付2000基本分才能发动。这个回合，自己受到的全部伤害变成0。这个效果在对方回合也能发动。
-- ②：这张卡在墓地存在的场合，从手卡把「光子栗子」以外的1只「光子」怪兽送去墓地才能发动。墓地的这张卡加入手卡。
function c35112613.initial_effect(c)
	-- ①：把这张卡从手卡送去墓地，支付2000基本分才能发动。这个回合，自己受到的全部伤害变成0。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(35112613,0))  --"伤害变成0"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCost(c35112613.cost)
	e1:SetOperation(c35112613.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，从手卡把「光子栗子」以外的1只「光子」怪兽送去墓地才能发动。墓地的这张卡加入手卡。（注意脚本缺陷[YGO402]：效果e2的Operation调用了Duel.SendtoHand且thtg设置了CATEGORY_TOHAND操作信息，但e2遗漏了e2:SetCategory(CATEGORY_TOHAND)）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(35112613,1))  --"返回手牌"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,35112613)
	e2:SetCost(c35112613.thcost)
	e2:SetTarget(c35112613.thtg)
	e2:SetOperation(c35112613.thop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价（Cost）函数。
function c35112613.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查能否发动：当前玩家能否支付2000基本分，且这张卡能否作为代价送去墓地。
	if chk==0 then return Duel.CheckLPCost(tp,2000) and e:GetHandler():IsAbleToGraveAsCost() end
	-- 作为发动代价，支付2000基本分。
	Duel.PayLPCost(tp,2000)
	-- 作为发动代价，把这张卡从手卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ①效果的处理（Operation）函数，注册两个持续到回合结束的免伤玩家效果。
function c35112613.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，自己受到的全部伤害变成0。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将“伤害数值变成0”（EFFECT_CHANGE_DAMAGE）的全局效果注册给当前玩家，持续到回合结束。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_NO_EFFECT_DAMAGE)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 将“效果伤害变成0”标记（EFFECT_NO_EFFECT_DAMAGE）的全局效果注册给当前玩家，持续到回合结束。
	Duel.RegisterEffect(e2,tp)
end
-- ②效果代价的筛选条件：手卡中除「光子栗子」以外、可作为代价送去墓地的「光子」怪兽。
function c35112613.cfilter(c)
	return c:IsSetCard(0x55) and c:IsType(TYPE_MONSTER) and not c:IsCode(35112613) and c:IsAbleToGraveAsCost()
end
-- ②效果的发动代价（Cost）函数。
function c35112613.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查能否发动：自己手卡是否存在至少1只满足条件的「光子」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c35112613.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 向自己发送提示信息：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡选择1只满足条件的「光子」怪兽。
	local g=Duel.SelectMatchingCard(tp,c35112613.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	-- 作为发动代价，将选中的「光子」怪兽从手卡送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果的发动对象/确认（Target）函数。
function c35112613.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置连锁操作信息：预期将这张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ②效果的处理（Operation）函数。
function c35112613.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 若这张卡仍与当前效果有联系，则将其从墓地加入持有者手卡。（真实缺陷[YGO402]：此处执行了Duel.SendtoHand但e2未调用SetCategory(CATEGORY_TOHAND)，导致直接检查effect->category的效果/AI无法识别该效果包含回收手卡分类，应在e2注册时补上e2:SetCategory(CATEGORY_TOHAND)）
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
