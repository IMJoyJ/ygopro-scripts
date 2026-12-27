--光波鏡騎士
-- 效果：
-- 「光波镜骑士」的②的效果1回合只能使用1次。
-- ①：自己的「光波」怪兽1只被战斗破坏送去自己墓地时，把这张卡从手卡丢弃才能发动。选自己的手卡·场上1张卡送去墓地，那只破坏的怪兽特殊召唤。
-- ②：这张卡被送去墓地的回合的结束阶段才能发动。从卡组把1张「光波」卡加入手卡。
function c58383100.initial_effect(c)
	-- ①：自己的「光波」怪兽1只被战斗破坏送去自己墓地时，把这张卡从手卡丢弃才能发动。选自己的手卡·场上1张卡送去墓地，那只破坏的怪兽特殊召唤。（真实缺陷[YGO402]：e1的SetCategory只设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE，与spop中的Duel.SendtoGrave(tc,REASON_EFFECT)及sptg中的SetOperationInfo不一致）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(58383100,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c58383100.spcon)
	e1:SetCost(c58383100.spcost)
	e1:SetTarget(c58383100.sptg)
	e1:SetOperation(c58383100.spop)
	c:RegisterEffect(e1)
	-- 记录「光波镜骑士」送去墓地的永续触发辅助效果（为②效果提供当回合曾被送去墓地的标记）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetOperation(c58383100.regop)
	c:RegisterEffect(e2)
	-- 「光波镜骑士」的②的效果1回合只能使用1次。②：这张卡被送去墓地的回合的结束阶段才能发动。从卡组把1张「光波」卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(58383100,1))
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,58383100)
	e3:SetCondition(c58383100.thcon)
	e3:SetTarget(c58383100.thtg)
	e3:SetOperation(c58383100.thop)
	c:RegisterEffect(e3)
end
-- 判断卡片是否满足①效果的触发条件：控制者在自己方、位于墓地、因战斗破坏、先前由自己控制且在自己怪兽区、先前卡名属于「光波」(0xe5)、且可以被特殊召唤
function c58383100.cfilter(c,e,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_BATTLE)
		and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousSetCard(0xe5)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 检查①效果的发动条件：同一时点送去墓地的卡只有1张，且该卡满足cfilter条件
function c58383100.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:GetCount()==1 and c58383100.cfilter(eg:GetFirst(),e,tp)
end
-- ①效果的发动代价函数：检查能否丢弃自身，支付代价时把自身从手卡丢弃送去墓地
function c58383100.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 以丢弃代价的原因把这张卡从手卡送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 筛选自己手卡·场上可被送去墓地且送去后自己怪兽区有空位（用于特殊召唤破坏的怪兽）的卡
function c58383100.filter(c,tp)
	-- 检查该卡能否以效果送去墓地，且将其离场后自己怪兽区仍有至少1个可用空位
	return c:IsAbleToGrave() and Duel.GetMZoneCount(tp,c)>0
end
-- ①效果发动时的对象检测与信息设置：确认除自身外存在满足filter的卡，记录被破坏的怪兽为广义对象，并声明送墓与特殊召唤操作信息
function c58383100.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动时，除这张卡自身外，自己的手卡·场上是否存在至少1张满足送墓且能腾出怪兽区空位的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c58383100.filter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,e:GetHandler(),tp) end
	local ec=eg:GetFirst()
	-- 将因战斗破坏送去墓地的那只「光波」怪兽记录为当前连锁的对象卡（不取对象效果使用的广义对象）
	Duel.SetTargetCard(ec)
	-- 设置当前连锁将从自己手卡·场上把1张不确定的卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_ONFIELD)
	-- 设置当前连锁将把记录的那只怪兽特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,ec,1,0,0)
end
-- ①效果处理函数：选择自己手卡·场上1张满足条件的卡送去墓地，成功送入墓地后特殊召唤被战斗破坏的那只怪兽
function c58383100.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示发动玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡·场上选择1张满足filter条件的卡
	local tg=Duel.SelectMatchingCard(tp,c58383100.filter,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,nil,tp)
	local tc=tg:GetFirst()
	-- 将选中的卡以效果原因送去墓地并确认其确实进入墓地（真实缺陷[YGO402]：效果处理调用了Duel.SendtoGrave且sptg已设置CATEGORY_TOGRAVE的操作信息，但e1的SetCategory遗漏了CATEGORY_TOGRAVE，应改为CATEGORY_TOGRAVE+CATEGORY_SPECIAL_SUMMON，否则仅检查Effect.IsHasCategory(CATEGORY_TOGRAVE)的场合会漏判）
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE) then
		-- 获取发动时记录的那只被战斗破坏的「光波」怪兽
		local ec=Duel.GetFirstTarget()
		if ec:IsRelateToEffect(e) then
			-- 将该怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(ec,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- 送去墓地时给这张卡添加持续至本回合结束阶段的标记（FlagEffect），用于标识②效果可在结束阶段发动
function c58383100.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:RegisterFlagEffect(58383100,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 检查②效果的发动条件：这张卡当前带有本回合被送去墓地的标记
function c58383100.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(58383100)>0
end
-- 筛选卡组中卡名包含「光波」(0xe5)且能加入手卡的卡
function c58383100.thfilter(c)
	return c:IsSetCard(0xe5) and c:IsAbleToHand()
end
-- ②效果发动时的检测与信息设置：确认卡组存在满足条件的「光波」卡并声明加入手卡的操作信息
function c58383100.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张满足thfilter条件的卡
	if chk==0 then return Duel.IsExistingMatchingCard(c58383100.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁将从自己卡组把1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果处理函数：从自己卡组选1张「光波」卡加入手卡并给对方确认
function c58383100.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示发动玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足thfilter条件的「光波」卡
	local g=Duel.SelectMatchingCard(tp,c58383100.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选择的卡以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示确认加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
	end
end
