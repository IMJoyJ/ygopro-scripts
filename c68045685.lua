--武神籬
-- 效果：
-- ①：自己场上的兽战士族「武神」怪兽在战斗阶段以外不会被对方的效果破坏。
-- ②：1回合1次，从手卡以及自己场上的表侧表示怪兽之中把1只「武神」怪兽送去墓地，以对方场上1张表侧表示的卡为对象才能发动。那张卡的效果直到回合结束时无效。
-- ③：自己结束阶段，把魔法与陷阱区域的表侧表示的这张卡送去墓地，以自己墓地1只「武神」怪兽为对象才能发动。那只怪兽特殊召唤。
function c68045685.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己场上的兽战士族「武神」怪兽在战斗阶段以外不会被对方的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetCondition(c68045685.indcon)
	e2:SetTarget(c68045685.indtg)
	-- 设定该耐性仅对对方的卡的效果破坏有效（aux.indoval）
	e2:SetValue(aux.indoval)
	c:RegisterEffect(e2)
	-- ②：1回合1次，从手卡以及自己场上的表侧表示怪兽之中把1只「武神」怪兽送去墓地，以对方场上1张表侧表示的卡为对象才能发动。那张卡的效果直到回合结束时无效。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(68045685,0))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCost(c68045685.discost)
	e3:SetTarget(c68045685.distg)
	e3:SetOperation(c68045685.disop)
	c:RegisterEffect(e3)
	-- ③：自己结束阶段，把魔法与陷阱区域的表侧表示的这张卡送去墓地，以自己墓地1只「武神」怪兽为对象才能发动。那只怪兽特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(68045685,1))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetCondition(c68045685.spcon)
	e4:SetCost(c68045685.spcost)
	e4:SetTarget(c68045685.sptg)
	e4:SetOperation(c68045685.spop)
	c:RegisterEffect(e4)
end
-- ①效果的适用条件：获取当前阶段，确认不处于战斗阶段（PHASE_BATTLE_START至PHASE_BATTLE之外）
function c68045685.indcon(e)
	-- 获取当前决斗阶段的值ph
	local ph=Duel.GetCurrentPhase()
	return not (ph>=PHASE_BATTLE_START and ph<=PHASE_BATTLE)
end
-- ①效果的适用对象过滤函数：兽战士族且为「武神」（0x88）字段的怪兽
function c68045685.indtg(e,c)
	return c:IsRace(RACE_BEASTWARRIOR) and c:IsSetCard(0x88)
end
-- ②效果的代价过滤函数：「武神」（0x88）怪兽卡、能作为代价送去墓地，且为手卡或场上表侧表示
function c68045685.costfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x88) and c:IsAbleToGraveAsCost()
		and (c:IsFaceup() or c:IsLocation(LOCATION_HAND))
end
-- ②效果的发动代价：chk==0时检查手卡或自己怪兽区是否存在满足costfilter条件的卡，支付代价时选1只送去墓地
function c68045685.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡或自己怪兽区是否存在至少1只满足costfilter条件的「武神」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c68045685.costfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,nil) end
	-- 向控制者发送选择提示：“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者从手卡或自己怪兽区选择1只满足costfilter条件的「武神」怪兽
	local g=Duel.SelectMatchingCard(tp,c68045685.costfilter,tp,LOCATION_MZONE+LOCATION_HAND,0,1,1,nil)
	-- 将选中的怪兽作为代价（REASON_COST）送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果的目标函数：支持对象转移校验chkc，chk==0时检查对方场上是否存在可被无效的表侧表示的卡，并选1张作为对象
function c68045685.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：目标必须属于对方控制、在场上且满足aux.NegateAnyFilter
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and aux.NegateAnyFilter(chkc) end
	-- 检查对方场上是否存在至少1张满足aux.NegateAnyFilter且可作为对象的卡
	if chk==0 then return Duel.IsExistingTarget(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向控制者发送选择提示：“请选择要无效的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让控制者从对方场上选择1张满足aux.NegateAnyFilter的表侧表示的卡作为对象
	local g=Duel.SelectTarget(tp,aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 登记本次连锁的操作信息：无效所选卡片的效果
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ②效果的处理函数：若目标仍为表侧、与效果相关且可被无效，则无效其相关连锁并赋予直到回合结束时的无效化效果（含陷阱怪兽处理）
function c68045685.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsCanBeDisabledByEffect(e,false) then
		-- 无效与目标卡tc相关的连锁（在变为里侧表示时重置）
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那张卡的效果直到回合结束时无效（注册EFFECT_DISABLE，标准事件或回合结束时重置）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 那张卡的效果直到回合结束时无效（注册EFFECT_DISABLE_EFFECT，并正确设置了RESET_TURN_SET）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 若目标卡为陷阱怪兽，额外注册EFFECT_DISABLE_TRAPMONSTER（不可被无效）使其直到回合结束时无效化
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
		end
	end
end
-- ③效果的发动条件：当前回合玩家必须是自己（tp）
function c68045685.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否等于自己（tp）
	return Duel.GetTurnPlayer()==tp
end
-- ③效果的发动代价：chk==0时检查这张卡自身能否作为代价送去墓地，支付代价时将其送去墓地
function c68045685.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将魔法与陷阱区域的这张卡自身作为代价（REASON_COST）送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ③效果的苏生过滤函数：「武神」（0x88）字段且能被特殊召唤的怪兽
function c68045685.spfilter(c,e,tp)
	return c:IsSetCard(0x88) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标函数：支持对象转移校验chkc，chk==0时检查自己怪兽区是否有空位且自己墓地有满足spfilter条件的怪兽
function c68045685.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [防御性规范缺陷/YGO304] 对象转移校验if chkc缺少chkc:IsControler(tp)限定，与同函数只选自己墓地(tp,LOCATION_GRAVE,0)的Duel.IsExistingTarget不一致。当前OCG暂无非场上墓地转对象卡故实战暂不出错，但严谨起见应补上chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c68045685.spfilter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否存在可用空格（大于0）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足spfilter条件且可作为对象的怪兽
		and Duel.IsExistingTarget(c68045685.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向控制者发送选择提示：“请选择要特殊召唤的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地选择1只满足spfilter条件的「武神」怪兽作为对象
	local g=Duel.SelectTarget(tp,c68045685.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记本次连锁的操作信息：将所选怪兽特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的处理函数：取得对象怪兽，若仍与效果相关则表侧表示特殊召唤到自己场上
function c68045685.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽以表侧表示（POS_FACEUP）特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
