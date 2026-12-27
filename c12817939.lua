--漆黒の魔王 LV6
-- 效果：
-- 用「漆黑之魔王 LV4」的效果特殊召唤的场合，这张卡战斗破坏的对方怪兽的效果无效化。这个效果把对方怪兽的效果无效化的下次的自己回合的准备阶段时，可以把这张卡送去墓地从手卡·卡组特殊召唤1只「漆黑之魔王 LV8」。
function c12817939.initial_effect(c)
	-- 用「漆黑之魔王 LV4」的效果特殊召唤的场合，这张卡战斗破坏的对方怪兽的效果无效化。注册单卡连续事件效果 e1，在 EVENT_BATTLED 时执行 disop。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_BATTLED)
	-- 【YGO332·冗余无效设置】单卡连续事件效果 e1 未设置 EFFECT_FLAG_SINGLE_RANGE，ocgcore 引擎（effect.cpp:344-345）不会检查此处的 SetRange(LOCATION_MZONE)。由于 EVENT_BATTLED 本身只会在场上怪兽战斗时触发，此处实战无功能故障，但属于无效冗余代码，建议删除。
	e1:SetRange(LOCATION_MZONE)
	e1:SetOperation(c12817939.disop)
	c:RegisterEffect(e1)
	-- 这个效果把对方怪兽的效果无效化的下次的自己回合的准备阶段时，可以把这张卡送去墓地从手卡·卡组特殊召唤1只「漆黑之魔王 LV8」。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(12817939,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCondition(c12817939.spcon)
	e2:SetCost(c12817939.spcost)
	e2:SetTarget(c12817939.sptg)
	e2:SetOperation(c12817939.spop)
	c:RegisterEffect(e2)
end
c12817939.lvup={85313220,58206034}
c12817939.lvdn={85313220}
-- e1 连续效果操作函数：找出战斗对象 d，若其被战斗破坏、为效果怪兽、本卡自身未被战破且是由 LV4 效果（SUMMON_VALUE_LV）特殊召唤的，则无效 d 的效果并给本卡打上标记等待下回合准备阶段。
function c12817939.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次战斗的被攻击对象 d。
	local d=Duel.GetAttackTarget()
	-- 若被攻击对象 d 就是本卡自己，则改为取攻击怪兽作为战斗对象 d。
	if d==c then d=Duel.GetAttacker() end
	if d and d:IsStatus(STATUS_BATTLE_DESTROYED) and d:IsType(TYPE_EFFECT)
		and c:GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_LV and not c:IsStatus(STATUS_BATTLE_DESTROYED) then
		-- 对战斗破坏的对方效果怪兽 d 注册单卡 EFFECT_DISABLE 效果使其效果无效化，在离场/变成里侧等事件（RESET_EVENT+0x17a0000）时重置。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		d:RegisterEffect(e1)
		c:RegisterFlagEffect(12817939,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_SELF_TURN,0,2)
	end
end
-- ②效果发动条件函数：当前为自己回合（tp==Duel.GetTurnPlayer()）且本卡带有标记（FlagEffect 12817939）。
function c12817939.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定是否为控制者回合且本卡曾通过①效果无效过对方怪兽效果。
	return tp==Duel.GetTurnPlayer() and e:GetHandler():GetFlagEffect(12817939)~=0
end
-- ②效果发动代价函数：检查并把本卡自身送去墓地（REASON_COST）。
function c12817939.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将本卡自身作为代价送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ②效果过滤函数：筛选卡号为 58206034（「漆黑之魔王 LV8」）且可无视召唤条件与苏生限制特殊召唤的怪兽。
function c12817939.spfilter(c,e,tp)
	return c:IsCode(58206034) and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
-- ②效果目标检查函数：检查送墓后场上是否有怪兽空位（>-1），且手卡·卡组存在「漆黑之魔王 LV8」。
function c12817939.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区可用格数是否 >-1（考虑本卡作为代价送墓后会腾出1格）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1
		-- 检查自己手卡·卡组是否存在可特殊召唤的「漆黑之魔王 LV8」。
		and Duel.IsExistingMatchingCard(c12817939.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置本次连锁的操作信息：CATEGORY_SPECIAL_SUMMON，预计从手卡·卡组特召1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ②效果结算函数：确认有可用怪兽格后，让玩家从手卡·卡组选择1只「漆黑之魔王 LV8」以 SUMMON_VALUE_LV 无视召唤条件特殊召唤并完成召唤程序。
function c12817939.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若结算时自己怪兽区没有可用空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向操作玩家 tp 发送选择特殊召唤怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家 tp 从手卡·卡组选择1只满足 c12817939.spfilter 的怪兽。
	local g=Duel.SelectMatchingCard(tp,c12817939.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 以 SUMMON_VALUE_LV 方式无视召唤条件和苏生限制将「漆黑之魔王 LV8」表侧特殊召唤到自己场上。
		Duel.SpecialSummon(tc,SUMMON_VALUE_LV,tp,tp,true,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
