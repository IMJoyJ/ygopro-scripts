--魔妖変生
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是「魔妖」怪兽不能从额外卡组特殊召唤。
-- ①：丢弃1张手卡，从自己墓地的怪兽以及除外的自己怪兽之中以1只「魔妖」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽在这个回合不会成为对方的效果的对象。
function c39753577.initial_effect(c)
	-- 「这个卡名的卡在1回合只能发动1张……①：丢弃1张手卡，从自己墓地的怪兽以及除外的自己怪兽之中以1只「魔妖」怪兽为对象才能发动。那只怪兽特殊召唤。」（另注：第7行 `SetCategory` 多写了无意义的 `CATEGORY_TOHAND`，本卡并无回收手卡效果。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,39753577+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c39753577.cost)
	e1:SetTarget(c39753577.target)
	e1:SetOperation(c39753577.activate)
	c:RegisterEffect(e1)
	-- 注册特殊召唤活动计数器以限制发动回合前是否已从额外卡组特召过非「魔妖」怪兽；【诊断核实 / YGO346（Info）】`counterfilter` 对 `c:IsSetCard(0x121)` 的正向特征过滤未校验 `c:IsFaceup()`，按OCG裁定里侧特召的怪兽不具备公开字段，建议补充 `c:IsFaceup()` 判定。
	Duel.AddCustomActivityCounter(39753577,ACTIVITY_SPSUMMON,c39753577.counterfilter)
end
-- 定义计数器过滤函数：允许非额外卡组特召的怪兽以及「魔妖」怪兽，其他从额外卡组特召的怪兽会触发计数（未校验 `c:IsFaceup()`，见id=2）。
function c39753577.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsSetCard(0x121)
end
-- 定义发动代价函数：检查本回合尚未从额外卡组特召过非「魔妖」怪兽且手卡有可丢弃的卡，丢弃1张手卡后注册本回合不能从额外卡组特召非「魔妖」怪兽的誓约限制。
function c39753577.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：确认自定义特殊召唤计数器为0（满足誓约前提）且自己手卡存在至少1张可丢弃的卡。
	if chk==0 then return Duel.GetCustomActivityCount(39753577,tp,ACTIVITY_SPSUMMON)==0 and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 作为发动代价让玩家选择并丢弃1张手卡。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
	-- 「这张卡发动的回合，自己不是「魔妖」怪兽不能从额外卡组特殊召唤。」（第30行 `e1:SetLabelObject(e)` 在 `splimit` 中未使用，属无害冗余。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabelObject(e)
	e1:SetTarget(c39753577.splimit)
	-- 将限制额外卡组特殊召唤的誓约场地效果 `e1` 注册到游戏环境中。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制函数：禁止从额外卡组特殊召唤不是「魔妖」的怪兽。
function c39753577.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsSetCard(0x121)
end
-- 定义特殊召唤对象过滤函数：筛选「魔妖」怪兽，若在除外区则必须为表侧表示，且能够被当前效果以表侧表示特殊召唤。
function c39753577.spfilter(c,e,tp)
	return c:IsSetCard(0x121) and (c:IsFaceup() or not c:IsLocation(LOCATION_REMOVED)) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- 定义取对象与操作信息处理函数：检查自己怪兽区有空位，从自己墓地及表侧除外区选择1只「魔妖」怪兽作为对象并登记特殊召唤操作信息。
function c39753577.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and c39753577.spfilter(chkc,e,tp) end
	-- 发动条件检查：确认自己怪兽区域至少有1个空位，且自己墓地或除外区存在至少1只符合 `s.spfilter` 条件的取对象怪兽。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(c39753577.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向自己玩家发送选择要特殊召唤的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地或除外区选择1只满足条件的「魔妖」怪兽并设为连锁对象。
	local g1=Duel.SelectTarget(tp,c39753577.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置操作信息：登记本次连锁将特殊召唤所选的对象怪兽 `g1`。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g1,1,0,0)
end
-- 定义效果处理函数：若对象仍与效果有联系则特殊召唤该怪兽，成功后再赋予其本回合不会成为对方效果对象的单卡永续效果。
function c39753577.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与效果有联系并尝试将其以表侧表示特殊召唤到自己场上，判断是否特召成功。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 「这个效果特殊召唤的怪兽在这个回合不会成为对方的效果的对象。」
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		-- 使用 `aux.tgoval` 设定该怪兽只能成为自己玩家的效果对象（即不会成为对方效果的对象）。
		e2:SetValue(aux.tgoval)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
