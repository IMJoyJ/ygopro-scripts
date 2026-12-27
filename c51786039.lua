--星雲龍ネビュラ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把手卡的这张卡和手卡1只龙族·8星怪兽给对方观看才能发动。那2只守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。这个效果的发动后，直到回合结束时自己不是光·暗属性的龙族怪兽不能召唤·特殊召唤。
-- ②：把墓地的这张卡除外，以自己墓地1只光·暗属性的龙族·4星怪兽为对象才能发动。那只怪兽加入手卡。
function c51786039.initial_effect(c)
	-- ①：把手卡的这张卡和手卡1只龙族·8星怪兽给对方观看才能发动。那2只守备表示特殊召唤。这个效果特殊召唤的怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(51786039,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,51786039)
	e1:SetTarget(c51786039.sptg)
	e1:SetOperation(c51786039.spop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己墓地1只光·暗属性的龙族·4星怪兽为对象才能发动。那只怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(51786039,1))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,51786040)
	-- 设置②效果的发动代价为将墓地的这张卡除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c51786039.thtg)
	e2:SetOperation(c51786039.thop)
	c:RegisterEffect(e2)
end
-- 过滤①效果需展示并一起特殊召唤的手卡怪兽：须为龙族、8星、未处于公开状态，且能以表侧守备表示被本效果特殊召唤
function c51786039.spfilter(c,e,tp)
	return c:IsRace(RACE_DRAGON) and c:IsLevel(8) and not c:IsPublic() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的发动检查（chk==0）：确认未受青眼精灵龙限制、自己怪兽区至少有2个空格、自身未公开且能以表侧守备表示特召，且手卡另有符合条件的龙族·8星怪兽
function c51786039.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己场上可用的主要怪兽区空位是否大于1（至少2个空格）
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		and not c:IsPublic()
		-- 检查手卡中除自身外是否存在至少1只满足 spfilter 条件的龙族·8星怪兽
		and Duel.IsExistingMatchingCard(c51786039.spfilter,tp,LOCATION_HAND,0,1,c,e,tp) end
	-- 向发动玩家发送提示信息“请选择给对方确认的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让发动玩家从手卡中选择除自身外的1只龙族·8星怪兽作为展示并特召的对象
	local g=Duel.SelectMatchingCard(tp,c51786039.spfilter,tp,LOCATION_HAND,0,1,1,c,e,tp)
	local tc=g:GetFirst()
	-- 向对方玩家公开展示所选的龙族·8星怪兽 g
	Duel.ConfirmCards(1-tp,g)
	-- 把手卡的这张卡暂时设为公开状态（EFFECT_PUBLIC），持续至离场或当前连锁结束
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_PUBLIC)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 创建在当前连锁处理结束（EVENT_CHAIN_SOLVED）时触发的连续效果，用于提前解除公开状态 EFFECT_PUBLIC 并重置自身
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_HAND)
	e2:SetOperation(c51786039.clearop)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_CHAIN)
	-- 将当前连锁序号记录到 e2 的 label 中，供 clearop 判定是否为本次连锁处理完毕
	e2:SetLabel(Duel.GetCurrentChain())
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	local e3=e1:Clone()
	tc:RegisterEffect(e3)
	local e4=e2:Clone()
	e4:SetLabelObject(e3)
	tc:RegisterEffect(e4)
	-- 将所选的手卡龙族·8星怪兽 g 记录为本效果的目标（广义对象）
	Duel.SetTargetCard(g)
	-- 设置操作信息：声明本效果预计从自己手卡特殊召唤2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND)
end
-- 公开状态清理回调：当已处理完毕的连锁序号等于记录的连锁序号时，重置对应的 EFFECT_PUBLIC 效果与自身
function c51786039.clearop(e,tp,eg,ep,ev,re,r,rp)
	if ev~=e:GetLabel() then return end
	e:GetLabelObject():Reset()
	e:Reset()
end
-- ①效果的处理函数：若未受青眼精灵龙限制、怪兽区空位大于1且两只怪兽仍与效果有联系并可特殊召唤，则同时以表侧守备表示特召并无效其效果；无论特召是否执行，均附加本回合自肃
function c51786039.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选定的手卡龙族·8星怪兽 tc
	local tc=Duel.GetFirstTarget()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if not Duel.IsPlayerAffectedByEffect(tp,59822133) and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		and c:IsRelateToEffect(e) and tc:IsRelateToEffect(e)
		-- 【真实缺陷/YGO311】此处校验 c 和 tc 是否可特殊召唤时省略了第6参数 sumpos（默认 POS_FACEUP，包含攻击表示），但下方第77-78行实际仅以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤。在存在仅允许攻击表示或禁止守备表示特殊召唤的封锁效果时，可能导致误判为可特召而进入后续分支执行失败。正确写法应补齐第6参数 POS_FACEUP_DEFENSE：c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		-- 以分步特殊召唤方式将自身以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		-- 以分步特殊召唤方式将所选的龙族·8星怪兽 tc 以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		-- 这个效果特殊召唤的怪兽的效果无效化。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1,true)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		c:RegisterEffect(e2,true)
		local e3=e1:Clone()
		tc:RegisterEffect(e3,true)
		local e4=e2:Clone()
		tc:RegisterEffect(e4,true)
		-- 完成分步特殊召唤，使两只怪兽视为同时特殊召唤上场
		Duel.SpecialSummonComplete()
	end
	-- 这个效果的发动后，直到回合结束时自己不是光·暗属性的龙族怪兽不能召唤·特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_FIELD)
	e5:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e5:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e5:SetTargetRange(1,0)
	e5:SetTarget(c51786039.splimit)
	e5:SetReset(RESET_PHASE+PHASE_END)
	-- 为发动玩家注册本回合生效的特殊召唤限制效果 e5（EFFECT_CANNOT_SPECIAL_SUMMON）
	Duel.RegisterEffect(e5,tp)
	local e6=e5:Clone()
	e6:SetCode(EFFECT_CANNOT_SUMMON)
	-- 为发动玩家注册本回合生效的通常召唤限制效果 e6（EFFECT_CANNOT_SUMMON）
	Duel.RegisterEffect(e6,tp)
end
-- 召唤·特殊召唤限制的过滤函数：若怪兽不是龙族或不是光·暗属性，则返回 true（禁止召唤·特召）
function c51786039.splimit(e,c)
	return not c:IsRace(RACE_DRAGON) or not c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK)
end
-- 过滤②效果可回收的怪兽：须为龙族、4星、光或暗属性，且可以加入手卡
function c51786039.thfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsLevel(4) and c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsAbleToHand()
end
-- ②效果的发动检查与目标选择函数：确认自己墓地存在符合条件的怪兽，让玩家选择1只作为对象并声明回收操作信息
function c51786039.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c51786039.thfilter(chkc) end
	-- 发动合法性检查（chk==0）：确认自己墓地存在至少1只可成为对象的光·暗属性龙族·4星怪兽
	if chk==0 then return Duel.IsExistingTarget(c51786039.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向发动玩家发送提示信息“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从自己墓地选择1只符合 thfilter 条件的怪兽作为本效果对象
	local g=Duel.SelectTarget(tp,c51786039.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：声明本效果将使所选对象怪兽加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果的处理函数：若目标怪兽仍与本效果有联系，则将其加入手卡
function c51786039.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果指定的墓地怪兽对象 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将仍与本效果有联系的目标怪兽 tc 加入持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
