--トリックスター・マンジュシカ
-- 效果：
-- ①：自己·对方回合，把手卡的这张卡给对方观看，以「淘气仙星·曼珠诗华」以外的自己场上1只「淘气仙星」怪兽为对象才能发动。这张卡特殊召唤，作为对象的怪兽回到手卡。
-- ②：只要这张卡在怪兽区域存在，每次对方手卡有卡加入，给与对方加入的卡数量×200伤害。
function c35199656.initial_effect(c)
	-- ①：自己·对方回合，把手卡的这张卡给对方观看，以「淘气仙星·曼珠诗华」以外的自己场上1只「淘气仙星」怪兽为对象才能发动。这张卡特殊召唤，作为对象的怪兽回到手卡。（注意脚本缺陷[YGO402]：e1仅设置了SetCategory(CATEGORY_SPECIAL_SUMMON)，遗漏了CATEGORY_TOHAND）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(35199656,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetRange(LOCATION_HAND)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetCost(c35199656.cost)
	e1:SetTarget(c35199656.target)
	e1:SetOperation(c35199656.operation)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，每次对方手卡有卡加入，给与对方加入的卡数量×200伤害。（非连锁处理分支：不在连锁处理中时直接给予伤害）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_TO_HAND)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c35199656.damcon1)
	e2:SetOperation(c35199656.damop1)
	c:RegisterEffect(e2)
	-- ②：只要这张卡在怪兽区域存在，每次对方手卡有卡加入，给与对方加入的卡数量×200伤害。（连锁处理中分支：先登记Flag记录加入手卡的数量）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetCode(EVENT_TO_HAND)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c35199656.regcon)
	e3:SetOperation(c35199656.regop)
	c:RegisterEffect(e3)
	-- ②：只要这张卡在怪兽区域存在，每次对方手卡有卡加入，给与对方加入的卡数量×200伤害。（连锁结算完成分支：读取Flag累计数量并统一给予伤害）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e4:SetCode(EVENT_CHAIN_SOLVED)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c35199656.damcon2)
	e4:SetOperation(c35199656.damop2)
	c:RegisterEffect(e4)
end
-- ①效果的发动代价（Cost）函数：检查发动时手卡的这张卡是否尚未公开（用于体现给对方观看）。
function c35199656.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:IsPublic() end
end
-- ①效果的目标筛选条件：自己场上除「淘气仙星·曼珠诗华」以外、表侧表示且可回到手卡的「淘气仙星」怪兽。
function c35199656.filter(c)
	return c:IsSetCard(0xfb) and c:IsFaceup() and c:IsAbleToHand() and not c:IsCode(35199656)
end
-- ①效果的发动确认与取对象（Target）函数。
function c35199656.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c35199656.filter(chkc) end
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己怪兽区是否至少有1个空位用于特殊召唤这张卡。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己怪兽区是否存在可作为对象的「淘气仙星」怪兽。
		and Duel.IsExistingTarget(c35199656.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己发送提示信息：“请选择要返回手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从自己怪兽区选择1只满足条件的「淘气仙星」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c35199656.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置连锁操作信息：预期将对象怪兽返回手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
	-- 设置连锁操作信息：预期将手卡的这张卡特殊召唤（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理（Operation）函数。
function c35199656.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 先将手卡的这张卡表侧表示特殊召唤到自己场上，并确认特殊召唤成功。
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取发动时指定的对象怪兽。
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 若对象怪兽仍与当前效果有联系，则将其返回持有者手卡。（真实缺陷[YGO402]：e1的SetCategory仅包含CATEGORY_SPECIAL_SUMMON而缺少CATEGORY_TOHAND，虽target里设置了OperationInfo，但直接读取effect->category的判定/AI会漏认回手分类，应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND）
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
		end
	end
end
-- ②效果非连锁分支的触发条件函数。
function c35199656.damcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 判定加入手卡的卡组中是否存在对方的卡，且当前不处于连锁处理过程中。
	return eg:IsExists(Card.IsControler,1,nil,1-tp) and not Duel.IsChainSolving()
end
-- ②效果非连锁分支的处理函数。
function c35199656.damop1(e,tp,eg,ep,ev,re,r,rp)
	-- 提示对方这张卡的不入连锁效果适用（播放动画）。
	Duel.Hint(HINT_CARD,0,35199656)
	local ct=eg:FilterCount(Card.IsControler,nil,1-tp)
	-- 计算对方加入手卡的数量并给与对方对应数量×200的效果伤害。
	Duel.Damage(1-tp,ct*200,REASON_EFFECT)
end
-- ②效果连锁中登记分支的触发条件函数。
function c35199656.regcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定加入手卡的卡组中是否存在对方的卡，且当前正处于连锁处理过程中。
	return eg:IsExists(Card.IsControler,1,nil,1-tp) and Duel.IsChainSolving()
end
-- ②效果连锁中登记分支的处理函数：统计对方本次加入手卡的数量并用FlagEffect暂存，待连锁结束时统一结算。
function c35199656.regop(e,tp,eg,ep,ev,re,r,rp)
	local ct=eg:FilterCount(Card.IsControler,nil,1-tp)
	e:GetHandler():RegisterFlagEffect(35199657,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1,ct)
end
-- ②效果连锁结算分支的触发条件函数：检查这张卡上是否记录了待结算的对方加手数量Flag。
function c35199656.damcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(35199657)>0
end
-- ②效果连锁结算分支的处理函数：累加所有暂存Flag的Label值得到总加手数量。
function c35199656.damop2(e,tp,eg,ep,ev,re,r,rp)
	-- 提示对方这张卡的不入连锁效果适用（播放动画）。
	Duel.Hint(HINT_CARD,0,35199656)
	local labels={e:GetHandler():GetFlagEffectLabel(35199657)}
	local ct=0
	for i=1,#labels do ct=ct+labels[i] end
	e:GetHandler():ResetFlagEffect(35199657)
	-- 清空Flag后，给与对方累计加入手卡数量×200的效果伤害。
	Duel.Damage(1-tp,ct*200,REASON_EFFECT)
end
