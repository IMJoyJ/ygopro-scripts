--デュアル・アセンブルム
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡在手卡·墓地存在的场合，从手卡以及自己场上的表侧表示怪兽之中把2只电子界族怪兽除外才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡的攻击力变成一半。
-- ②：1回合1次，把1张手卡除外才能发动。选持有这张卡的攻击力以下的攻击力的场上1只怪兽除外。
function c7445307.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡在手卡·墓地存在的场合，从手卡以及自己场上的表侧表示怪兽之中把2只电子界族怪兽除外才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡的攻击力变成一半。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(7445307,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_GRAVE+LOCATION_HAND)
	e1:SetCountLimit(1,7445307)
	e1:SetCost(c7445307.spcost)
	e1:SetTarget(c7445307.sptg)
	e1:SetOperation(c7445307.spop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，把1张手卡除外才能发动。选持有这张卡的攻击力以下的攻击力的场上1只怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(7445307,1))
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c7445307.rmcost)
	e2:SetTarget(c7445307.rmtg)
	e2:SetOperation(c7445307.rmop)
	c:RegisterEffect(e2)
end
-- 定义①效果代价筛选函数：判断卡片是否位于手卡或为场上表侧表示，且为电子界族并可作为代价除外。
function c7445307.cfilter(c)
	return (c:IsLocation(LOCATION_HAND) or c:IsFaceup()) and c:IsRace(RACE_CYBERSE) and c:IsAbleToRemoveAsCost()
end
-- 定义主怪兽区判定函数：判断卡片是否在主要怪兽区（格子序号小于5，即排除额外怪兽区）。
function c7445307.mzfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5
end
-- ①效果发动代价函数：统计除自身外手卡及场上表侧电子界族怪兽，并结合己方主怪兽区空位决定必须从主怪兽区除外几只以腾出特召位置，最后表侧除外2只。
function c7445307.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 从己方手卡和怪兽区获取满足①效果代价条件且不包含这张卡自身的可除外电子界族怪兽组。
	local rg=Duel.GetMatchingGroup(c7445307.cfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,c)
	-- 获取己方主要怪兽区当前可用的空格数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local ct=-ft+1
	if chk==0 then return ft>-2 and rg:GetCount()>1 and (ft>0 or rg:IsExists(c7445307.mzfilter,ct,nil,tp)) end
	local g=nil
	if ft>0 then
		-- 主怪兽区有空位时，向己方发送选择提示：请选择要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		g=rg:Select(tp,2,2,nil)
	elseif ft==0 then
		-- 主怪兽区刚好满员时，向己方发送选择提示：先从主要怪兽区选择1张要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		g=rg:FilterSelect(tp,c7445307.mzfilter,1,1,nil,tp)
		-- 主怪兽区满员且已选出1张场上怪兽后，向己方发送选择提示：再从剩余候选中选择1张要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local g2=rg:Select(tp,1,1,g:GetFirst())
		g:Merge(g2)
	else
		-- 主怪兽区空位为负（受格子封锁等影响）时，向己方发送选择提示：须从主要怪兽区选择2张要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		g=rg:FilterSelect(tp,c7445307.mzfilter,2,2,nil,tp)
	end
	-- 将选中的2只电子界族怪兽作为发动代价表侧除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ①效果发动合法性检查函数：确认自身可被特殊召唤，并登记特殊召唤操作信息。
function c7445307.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁将要把这张卡自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：若自身仍与效果保持联系，则分步表侧特殊召唤自身，并为其附加攻击力减半的单卡效果；注意第70行缺失 RESET_DISABLE（真实缺陷，详见第18条）。
function c7445307.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 以分步方式将自身表侧特殊召唤到己方怪兽区（此时处于 STATUS_SPSUMMON_STEP，紧随其后的 GetAttack 会返回原本攻击力2800）。
	if Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		local atk=c:GetAttack()
		-- 这个效果特殊召唤的这张卡的攻击力变成一半。（脚本缺陷提醒：第70行漏写 RESET_DISABLE；且下文 rmop 未按官方 FAQ 检查自身仍在场上表侧表示）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(math.ceil(atk/2))
		-- [真实缺陷/YGO401] 第70行 e1:SetReset(RESET_EVENT+RESETS_STANDARD) 缺少 +RESET_DISABLE。官方 OCG FAQ 18191 直接点名「デュアル・アセンブルム」：此仅作用于自身的攻击力减半效果在受到无限泡影/效果遮蒙者等临时无效时应失效并恢复原攻，且无效结束后不再回弹回一半；缺少 RESET_DISABLE 会导致临时无效结束后攻击力错误回弹。此外第67行设置了 EFFECT_FLAG_IGNORE_IMMUNE 需注意其与 FAQ 18191 的配合，正确做法应补充 +RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1,true)
	end
	-- 结束分步特殊召唤流程，完成本次特殊召唤。
	Duel.SpecialSummonComplete()
end
-- 定义②效果除外对象筛选函数：判断卡片是否为场上表侧表示、当前攻击力不高于传入值（自身攻击力）且可被除外。
function c7445307.rmfilter(c,atk)
	return c:IsFaceup() and c:IsAttackBelow(atk) and c:IsAbleToRemove()
end
-- ②效果发动代价函数：检查并将己方1张手卡作为代价表侧除外。
function c7445307.rmcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方手卡中是否至少存在1张可作为代价除外的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToRemoveAsCost,tp,LOCATION_HAND,0,1,nil) end
	-- 向己方发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从手卡中选择1张可作为代价除外的卡。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemoveAsCost,tp,LOCATION_HAND,0,1,1,nil)
	-- 将选中的1张手卡作为发动代价表侧除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果发动检查函数：确认双方场上存在表侧表示且攻击力在自身攻击力以下的可除外怪兽，并登记除外操作信息。
function c7445307.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查双方怪兽区是否存在至少1只攻击力在自身当前攻击力以下、表侧表示且可被除外的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c7445307.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,e:GetHandler():GetAttack()) end
	-- 获取双方怪兽区当前所有满足②效果除外条件的怪兽组，用于登记操作信息。
	local g=Duel.GetMatchingGroup(c7445307.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,e:GetHandler():GetAttack())
	-- 登记当前连锁预计除外上述候选怪兽组中1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
-- ②效果处理函数：不取对象地从双方怪兽区选1只攻击力在自身攻击力以下的表侧怪兽表侧除外。[附带真实缺陷] 未检查自身在效果处理时是否仍与效果保持联系且处于怪兽区表侧表示；官方 FAQ 明确规定此时若自身不在怪兽区表侧表示则不执行处理，而现脚本在自身离场或被盖覆时仍会调用 GetAttack（ocgcore/card.cpp:744 在非 MZONE 时返回原本攻击力）并继续除外怪兽。
function c7445307.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从双方怪兽区不取对象地选择1只表侧表示、攻击力在自身当前攻击力以下且可被除外的怪兽。
	local g=Duel.SelectMatchingCard(tp,c7445307.rmfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,e:GetHandler():GetAttack())
	if g:GetCount()>0 then
		-- 向双方显示所选定要除外的怪兽提示动画。
		Duel.HintSelection(g)
		-- 将选中的1只怪兽以效果原因表侧除外。
		Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
	end
end
