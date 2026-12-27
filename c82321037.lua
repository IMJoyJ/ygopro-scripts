--真竜皇バハルストスF
-- 效果：
-- 「真龙皇 巴哈斯督·统领」的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。从这张卡以外的手卡以及自己场上的表侧表示怪兽之中把包含水属性怪兽的2只怪兽破坏，这张卡从手卡特殊召唤，把2只水属性怪兽破坏的场合，可以从对方的场上·墓地选最多2张魔法·陷阱卡除外。
-- ②：这张卡被效果破坏的场合才能发动。从卡组把1只水属性以外的幻龙族怪兽守备表示特殊召唤。
function c82321037.initial_effect(c)
	-- ①：自己主要阶段才能发动。从这张卡以外的手卡以及自己场上的表侧表示怪兽之中把包含水属性怪兽的2只怪兽破坏，这张卡从手卡特殊召唤，把2只水属性怪兽破坏的场合，可以从对方的场上·墓地选最多2张魔法·陷阱卡除外。（这个卡名的①的效果1回合只能使用1次）【缺陷 YGO402】e1:SetCategory 仅写了 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE，导致检测除外分类的效果可能漏判；正确写法应为 e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,82321037)
	e1:SetTarget(c82321037.sptg)
	e1:SetOperation(c82321037.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被效果破坏的场合才能发动。从卡组把1只水属性以外的幻龙族怪兽守备表示特殊召唤。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,82321038)
	e2:SetCondition(c82321037.spcon2)
	e2:SetTarget(c82321037.sptg2)
	e2:SetOperation(c82321037.spop2)
	c:RegisterEffect(e2)
end
-- 筛选可被破坏的怪兽：手卡中的怪兽，或怪兽区域表侧表示的怪兽
function c82321037.desfilter(c)
	return c:IsType(TYPE_MONSTER) and ((c:IsLocation(LOCATION_MZONE) and c:IsFaceup()) or c:IsLocation(LOCATION_HAND))
end
-- 判断卡片是否位于自己怪兽区域（用于怪兽区满时确保腾出格子）
function c82321037.locfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
end
-- ①效果发动条件与操作信息：检查自身能否特召、可选破坏怪兽是否足够且包含水属性，并保证腾出足够怪兽区空位
function c82321037.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己怪兽区当前可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local loc=LOCATION_MZONE+LOCATION_HAND
	if ft<0 then loc=LOCATION_MZONE end
	local loc2=0
	-- 若自己受到「真龙皇 法·王·兽」(88581108)效果影响，可将对方怪兽区域的表侧怪兽也纳入破坏候选范围
	if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc2=LOCATION_MZONE end
	-- 从符合条件的手卡及怪兽区中收集候选破坏怪兽（排除自身）
	local g=Duel.GetMatchingGroup(c82321037.desfilter,tp,loc,loc2,c)
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and g:GetCount()>=2 and g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WATER)
		and (ft>0 or g:IsExists(c82321037.locfilter,-ft+1,nil,tp)) end
	-- 设置破坏操作信息，预计破坏2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,tp,loc)
	-- 设置特殊召唤操作信息，预计特殊召唤自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 筛选可被除外的魔法·陷阱卡
function c82321037.rmfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToRemove()
end
-- ①效果处理：按空位与至少含1只水属性的要求选2只怪兽破坏，成功则特召自身；若2只均为水属性，可再从对方场上·墓地选最多2张魔陷除外
function c82321037.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 重新获取处理时自己怪兽区当前可用空位数
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local loc=LOCATION_MZONE+LOCATION_HAND
	if ft<0 then loc=LOCATION_MZONE end
	local loc2=0
	-- 若「真龙皇 法·王·兽」(88581108)效果生效中，将对方怪兽区域也纳入候选范围
	if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc2=LOCATION_MZONE end
	-- 重新收集符合条件的候选破坏怪兽（排除自身）
	local g=Duel.GetMatchingGroup(c82321037.desfilter,tp,loc,loc2,c)
	if g:GetCount()<2 or not g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WATER) then return end
	local g1=nil local g2=nil
	-- 向自己发送选择提示：请选择要破坏的第一只卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if ft<1 then
		g1=g:FilterSelect(tp,c82321037.locfilter,1,1,nil,tp)
	else
		g1=g:Select(tp,1,1,nil)
	end
	g:RemoveCard(g1:GetFirst())
	-- 向自己发送选择提示：请选择要破坏的第二只卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if g1:GetFirst():IsAttribute(ATTRIBUTE_WATER) then
		g2=g:Select(tp,1,1,nil)
	else
		g2=g:FilterSelect(tp,Card.IsAttribute,1,1,nil,ATTRIBUTE_WATER)
	end
	g1:Merge(g2)
	local rm=g1:IsExists(Card.IsAttribute,2,nil,ATTRIBUTE_WATER)
	-- 将选中的2只怪兽以效果破坏，并判断实际破坏数量是否恰好为2
	if Duel.Destroy(g1,REASON_EFFECT)==2 then
		if not c:IsRelateToEffect(e) then return end
		-- 将自身从手卡以表侧表示特殊召唤到自己场上，若失败则终止后续处理
		if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then
			return
		end
		-- 收集对方场上及墓地中可被除外的魔法·陷阱卡
		local rg=Duel.GetMatchingGroup(c82321037.rmfilter,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil)
		-- 若先前选定的2只破坏怪兽均为水属性且存在可除外魔陷，询问是否除外
		if rm and rg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(82321037,0)) then  --"是否选魔法·陷阱卡除外？"
			-- 向自己发送选择提示：请选择要除外的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			local tg=rg:Select(tp,1,2,nil)
			-- 显示选中卡片的对象提示动画（不取对象效果的视觉提示）
			Duel.HintSelection(tg)
			-- 将选中的最多2张魔法·陷阱卡表侧除外；【真实缺陷 YGO402】本发动型效果的 Operation 调用了 Duel.Remove，但 e1:SetCategory 未包含 CATEGORY_REMOVE（虽为条件可选分支，按规范仍应在 e1 声明 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE，以免依赖分类检测的效果漏判）
			Duel.Remove(tg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
-- ②效果发动条件：这张卡因效果被破坏
function c82321037.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 筛选卡组中水属性以外且可以表侧守备表示特殊召唤的幻龙族怪兽
function c82321037.thfilter(c,e,tp)
	return c:IsNonAttribute(ATTRIBUTE_WATER) and c:IsRace(RACE_WYRM) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果检查与信息设置：确认自己怪兽区有空位且卡组存在满足条件的怪兽，登记特殊召唤操作信息
function c82321037.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己卡组是否存在至少1只水属性以外的幻龙族可特召怪兽
		and Duel.IsExistingMatchingCard(c82321037.thfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置特殊召唤操作信息，预计从卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_DECK)
end
-- ②效果处理：从自己卡组选择1只水属性以外的幻龙族怪兽守备表示特殊召唤
function c82321037.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否仍有空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只符合条件的水属性以外幻龙族怪兽
	local g=Duel.SelectMatchingCard(tp,c82321037.thfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
