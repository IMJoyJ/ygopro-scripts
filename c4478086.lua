--クロック・スパルトイ
-- 效果：
-- 电子界族怪兽2只
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡连接召唤成功的场合才能发动。从卡组把1张「电脑网融合」加入手卡。
-- ②：这张卡所连接区有怪兽特殊召唤的场合，以自己墓地1只4星以下的电子界族怪兽为对象才能发动。那只怪兽效果无效特殊召唤。这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。
function c4478086.initial_effect(c)
	-- 电子界族怪兽2只（连接召唤手续：仅可使用2只电子界族怪兽作为连接素材）。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_CYBERSE),2,2)
	c:EnableReviveLimit()
	-- ①：这张卡连接召唤成功的场合才能发动。从卡组把1张「电脑网融合」加入手卡。（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(4478086,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,4478086)
	e1:SetCondition(c4478086.thcon)
	e1:SetTarget(c4478086.thtg)
	e1:SetOperation(c4478086.thop)
	c:RegisterEffect(e1)
	-- ②：这张卡所连接区有怪兽特殊召唤的场合，以自己墓地1只4星以下的电子界族怪兽为对象才能发动。那只怪兽效果无效特殊召唤。这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(4478086,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,4478087)
	e2:SetCondition(c4478086.spcon)
	e2:SetTarget(c4478086.sptg)
	e2:SetOperation(c4478086.spop)
	c:RegisterEffect(e2)
end
-- 定义①效果的发动条件函数：检查此卡是否以连接召唤的方式特殊召唤成功。
function c4478086.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 定义①效果的检索过滤函数：检查卡片卡号是否为「电脑网融合」(65801012)且可以加入手卡。
function c4478086.thfilter(c)
	return c:IsCode(65801012) and c:IsAbleToHand()
end
-- 定义①效果的对象/发动检查函数：检查卡组是否存在满足条件的卡并设置检索加入手卡的操作信息。
function c4478086.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己卡组中是否存在至少1张满足 thfilter 条件的「电脑网融合」。
	if chk==0 then return Duel.IsExistingMatchingCard(c4478086.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：分类为加入手卡，数量1张，来源为自己卡组。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果的处理函数：从卡组选择1张「电脑网融合」加入手卡并向对方展示确认。
function c4478086.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发出提示信息：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组中选择1张满足 thfilter 条件的「电脑网融合」。
	local g=Duel.SelectMatchingCard(tp,c4478086.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的「电脑网融合」加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的「电脑网融合」进行确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 定义②效果的条件辅助过滤函数：检查刚特殊召唤的怪兽是否在当前连接组 lg 中。
function c4478086.cfilter(c,lg)
	return lg:IsContains(c)
end
-- 定义②效果的发动条件函数：检查 eg 中是否有怪兽被特殊召唤到这张卡的连接区。
function c4478086.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- [真实缺陷-YGO396] 仅通过 GetLinkedGroup() 检查 eg 是否在连接区，未处理特殊召唤后立刻离场（如在连接区特召「彼岸」怪兽自爆或被其他效果立刻送墓）的情况。此时怪兽已不在场上，GetLinkedGroup() 不会包含该怪兽，会导致本应满足「这张卡所连接区有怪兽特殊召唤的场合」的②效果漏发。正确思路是结合 GetLinkedZone 与离场前的位置信息（GetPreviousControler/GetPreviousLocation/GetPreviousSequence）判定。
	local lg=e:GetHandler():GetLinkedGroup()
	return eg:IsExists(c4478086.cfilter,1,nil,lg)
end
-- 定义②效果的苏生过滤函数：检查卡片是否为等级4以下、电子界族，且能以表侧表示按此效果特殊召唤到自己场上。
function c4478086.filter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsRace(RACE_CYBERSE) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- 定义②效果的对象选择与合法性检查函数：校验转移对象，检查墓地是否有符合条件的怪兽且自己怪兽区有空位。
function c4478086.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c4478086.filter(chkc,e,tp) end
	-- 检查自己墓地是否存在至少1只满足条件的4星以下电子界族怪兽作为对象。
	if chk==0 then return Duel.IsExistingTarget(c4478086.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp)
		-- 检查自己怪兽区域至少有1个可用空位。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 向玩家发出提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只满足条件的怪兽并设为当前连锁的效果对象。
	local g=Duel.SelectTarget(tp,c4478086.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：分类为特殊召唤，目标为所选的1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 定义②效果的处理函数：将对象怪兽以效果无效状态表侧表示特殊召唤，并施加直到回合结束时只能从额外卡组特殊召唤融合怪兽的限制。
function c4478086.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的第一个效果对象卡片。
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽仍与效果关联，则先执行分步特殊召唤将其以表侧表示特殊召唤到自己场上。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
		-- 那只怪兽效果无效特殊召唤。（施加 EFFECT_DISABLE，在怪兽离场等标准重置条件时解除）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽效果无效特殊召唤。（施加 EFFECT_DISABLE_EFFECT 并配合 RESET_TURN_SET，覆盖该卡发动后的效果处理无效化）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 完成分步特殊召唤流程并统一触发相关召唤时点事件。
	Duel.SpecialSummonComplete()
	-- 这个效果的发动后，直到回合结束时自己不是融合怪兽不能从额外卡组特殊召唤。（注册全局玩家限制效果至回合结束阶段）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c4478086.splimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 将额外的融合召唤限制效果注册到当前决斗中，作用于玩家 tp。
	Duel.RegisterEffect(e2,tp)
end
-- 定义特召限制的 Target 回调：禁止玩家从额外卡组特殊召唤非融合怪兽的卡片。
function c4478086.splimit(e,c)
	return not c:IsType(TYPE_FUSION) and c:IsLocation(LOCATION_EXTRA)
end
