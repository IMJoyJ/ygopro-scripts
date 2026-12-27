--SRデュプリゲート
-- 效果：
-- 这个卡名的②的效果在决斗中只能使用1次。
-- ①：从自己墓地把1只风属性怪兽除外，以对方场上1张卡为对象才能发动。那张卡回到持有者手卡。
-- ②：这张卡在墓地存在的场合，自己主要阶段以自己场上1只「疾行机人」怪兽为对象才能发动。那只怪兽的等级下降1星，这张卡变成通常怪兽（机械族·调整·风·1星·攻/守0）在怪兽区域特殊召唤（不当作陷阱卡使用）。
function c58543073.initial_effect(c)
	-- ①：从自己墓地把1只风属性怪兽除外，以对方场上1张卡为对象才能发动。那张卡回到持有者手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(58543073,0))
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c58543073.cost)
	e1:SetTarget(c58543073.target)
	e1:SetOperation(c58543073.activate)
	c:RegisterEffect(e1)
	-- ②：这个卡名的②的效果在决斗中只能使用1次。这张卡在墓地存在的场合，自己主要阶段以自己场上1只「疾行机人」怪兽为对象才能发动。那只怪兽的等级下降1星，这张卡变成通常怪兽（机械族·调整·风·1星·攻/守0）在怪兽区域特殊召唤（不当作陷阱卡使用）。【脚本缺陷】sptg的if chkc分支缺少chkc:IsControler(tp)单侧控制者限定，可能被转对象效果指向对方怪兽
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(58543073,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,58543073+EFFECT_COUNT_CODE_DUEL)
	e2:SetCondition(c58543073.spcon)
	e2:SetTarget(c58543073.sptg)
	e2:SetOperation(c58543073.spop)
	c:RegisterEffect(e2)
end
-- 定义cost过滤条件：风属性怪兽且可以作为代价除外
function c58543073.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_WIND) and c:IsAbleToRemoveAsCost()
end
-- ①效果的发动代价函数：检查并从自己墓地除外1只风属性怪兽
function c58543073.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：自己墓地是否存在至少1只满足条件的风属性怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c58543073.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示自己选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只风属性怪兽
	local g=Duel.SelectMatchingCard(tp,c58543073.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的怪兽以表侧表示除外作为发动代价
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ①效果的对象选择与操作信息设置函数
function c58543073.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and chkc:IsAbleToHand() end
	-- 发动前检查：对方场上是否存在至少1张可以返回手卡的对象卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 提示自己选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 选择对方场上1张可以返回手卡的卡作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToHand,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：将选中的1张对象卡返回手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ①效果的处理函数：若对象卡仍与效果有联系则使其回到持有者手卡
function c58543073.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果原因将对象卡返回持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
-- ②效果的发动条件函数：限制为自己主要阶段1或主要阶段2
function c58543073.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗阶段
	local ph=Duel.GetCurrentPhase()
	-- 判断当前是否处于自己回合的主要阶段1或主要阶段2
	return (ph==PHASE_MAIN1 or ph==PHASE_MAIN2) and Duel.GetTurnPlayer()==tp
end
-- 定义②效果的对象过滤条件：表侧表示、等级大于1的「疾行机人」怪兽
function c58543073.lvfilter(c)
	return c:IsSetCard(0x2016) and c:GetLevel()>1 and c:IsFaceup()
end
-- ②效果的对象选择与操作信息设置函数【脚本缺陷】if chkc分支缺少chkc:IsControler(tp)，与下方单侧IsExistingTarget/SelectTarget不一致
function c58543073.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验缺少单侧控制者限定chkc:IsControler(tp)；卡文②仅能以自己场上1只「疾行机人」怪兽为对象，与同函数Duel.IsExistingTarget/SelectTarget限定自己场矛盾，若被暗迁士等转移对象效果影响且对方场上有2星以上表侧「疾行机人」怪兽时，对象可被非法转移至对方怪兽；应补上and chkc:IsControler(tp)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c58543073.lvfilter(chkc) end
	-- 发动前检查：自己怪兽区域是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己能否将这张卡作为通常怪兽·调整（机械族·风·1星·攻0/守0·「疾行机人」字段）特殊召唤
		and Duel.IsPlayerCanSpecialSummonMonster(tp,58543073,0x2016,TYPES_NORMAL_TRAP_MONSTER+TYPE_TUNER,0,0,1,RACE_MACHINE,ATTRIBUTE_WIND)
		-- 检查自己场上是否存在满足lvfilter条件的「疾行机人」怪兽可供取对象
		and Duel.IsExistingTarget(c58543073.lvfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示自己选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择自己场上1只满足lvfilter条件的「疾行机人」怪兽作为对象
	Duel.SelectTarget(tp,c58543073.lvfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置当前连锁的操作信息：将自身从墓地特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果的处理函数：降低对象怪兽1星等级，并将自身作为通常怪兽·调整特殊召唤到自己怪兽区域
function c58543073.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and not tc:IsImmuneToEffect(e) then
		-- 那只怪兽的等级下降1星
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(-1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 检查自身是否仍与效果有联系且自己怪兽区域仍有空位
		if c:IsRelateToEffect(e) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 再次检查自己能否将这张卡作为通常怪兽·调整（机械族·风·1星·攻/守0）特殊召唤
			and Duel.IsPlayerCanSpecialSummonMonster(tp,58543073,0x2016,TYPES_NORMAL_TRAP_MONSTER+TYPE_TUNER,0,0,1,RACE_MACHINE,ATTRIBUTE_WIND) then
			c:AddMonsterAttribute(TYPE_NORMAL+TYPE_TUNER)
			-- 将自身以表侧表示特殊召唤到自己怪兽区域（无视召唤条件，不当作陷阱卡使用）
			Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP)
		end
	end
end
