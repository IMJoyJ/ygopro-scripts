--真竜皇リトスアジムD
-- 效果：
-- 「真龙皇 利托斯阿齐姆·灾祸」的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。从这张卡以外的手卡以及自己场上的表侧表示怪兽之中把包含地属性怪兽的2只怪兽破坏，这张卡从手卡特殊召唤，把2只地属性怪兽破坏的场合，可以把对方的额外卡组确认并从那之中选怪兽最多3种类除外。
-- ②：这张卡被效果破坏的场合才能发动。从自己墓地选1只地属性以外的幻龙族怪兽特殊召唤。
function c30539496.initial_effect(c)
	-- ①：自己主要阶段才能发动。从这张卡以外的手卡以及自己场上的表侧表示怪兽之中把包含地属性怪兽的2只怪兽破坏，这张卡从手卡特殊召唤，把2只地属性怪兽破坏的场合，可以把对方的额外卡组确认并从那之中选怪兽最多3种类除外。（【脚本缺陷/YGO402】e1 的 SetCategory 仅包含 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE；尽管额外卡组除外是破坏2只地属性怪兽时的选发追加处理，但仍属卡文明确包含的效果处理，漏设会导致检查 CATEGORY_REMOVE 的效果无法识别 e1，建议补上 CATEGORY_REMOVE）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(30539496,0))  --"地属性怪兽破坏，这张卡特殊召唤"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,30539496)
	e1:SetTarget(c30539496.sptg)
	e1:SetOperation(c30539496.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被效果破坏的场合才能发动。从自己墓地选1只地属性以外的幻龙族怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(30539496,1))  --"幻龙族怪兽特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,30539497)
	e2:SetCondition(c30539496.spcon2)
	e2:SetTarget(c30539496.sptg2)
	e2:SetOperation(c30539496.spop2)
	c:RegisterEffect(e2)
end
-- 筛选可破坏怪兽：怪兽卡，且在场上表侧表示或位于手卡
function c30539496.desfilter(c)
	return c:IsType(TYPE_MONSTER) and ((c:IsLocation(LOCATION_MZONE) and c:IsFaceup()) or c:IsLocation(LOCATION_HAND))
end
-- 检查卡片是否为自己场上怪兽区域的怪兽（用于腾出特召空位判定）
function c30539496.locfilter(c,tp)
	return c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
end
-- ①效果发动检查：根据可用怪兽区空位和是否受真龙皇法·王·兽影响确定可选范围，确认手卡自身可特召且存在至少2只含地属性的可破坏怪兽及足够的腾格怪兽
function c30539496.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己主要怪兽区当前可用的空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local loc=LOCATION_MZONE+LOCATION_HAND
	if ft<0 then loc=LOCATION_MZONE end
	local loc2=0
	-- 若受「真龙皇 法·王·兽」(88581108)效果影响，则对方场上的表侧表示怪兽也纳入可破坏范围
	if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc2=LOCATION_MZONE end
	-- 从指定范围内获取除这张卡自身外的所有可破坏怪兽
	local g=Duel.GetMatchingGroup(c30539496.desfilter,tp,loc,loc2,c)
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and g:GetCount()>=2 and g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_EARTH)
		and (ft>0 or g:IsExists(c30539496.locfilter,-ft+1,nil,tp)) end
	-- 设置破坏操作信息：预计破坏2只来自可选范围的怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,tp,loc)
	-- 设置特殊召唤操作信息：预计特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果处理：按空位及至少含1只地属性的条件选2只怪兽并破坏，成功破坏2只则特召自身；若2只均为地属性则可确认对方额外卡组并选最多3种不同卡名怪兽除外
function c30539496.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己主要怪兽区当前可用的空位数量
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local loc=LOCATION_MZONE+LOCATION_HAND
	if ft<0 then loc=LOCATION_MZONE end
	local loc2=0
	-- 若受「真龙皇 法·王·兽」(88581108)效果影响，则对方场上的表侧表示怪兽也纳入可破坏范围
	if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc2=LOCATION_MZONE end
	-- 从指定范围内获取除这张卡自身外的所有可破坏怪兽
	local g=Duel.GetMatchingGroup(c30539496.desfilter,tp,loc,loc2,c)
	if g:GetCount()<2 or not g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_EARTH) then return end
	local g1=nil local g2=nil
	-- 提示自己选择第1只要破坏的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if ft<1 then
		g1=g:FilterSelect(tp,c30539496.locfilter,1,1,nil,tp)
	else
		g1=g:Select(tp,1,1,nil)
	end
	g:RemoveCard(g1:GetFirst())
	-- 提示自己选择第2只要破坏的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if g1:GetFirst():IsAttribute(ATTRIBUTE_EARTH) then
		g2=g:Select(tp,1,1,nil)
	else
		g2=g:FilterSelect(tp,Card.IsAttribute,1,1,nil,ATTRIBUTE_EARTH)
	end
	g1:Merge(g2)
	local rm=g1:IsExists(Card.IsAttribute,2,nil,ATTRIBUTE_EARTH)
	-- 执行效果破坏并判断是否成功破坏了2只怪兽
	if Duel.Destroy(g1,REASON_EFFECT)==2 then
		if not c:IsRelateToEffect(e) then return end
		-- 将自身以表侧表示特殊召唤到自己场上，若未能成功特召则直接结束处理
		if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then
			return
		end
		-- 获取对方额外卡组中所有可以被除外的卡片组
		local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_EXTRA,nil)
		-- 判断是否破坏了2只地属性怪兽、对方额外有可除外卡，并询问是否发动除外处理
		if rm and rg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(30539496,2)) then  --"是否把对方的额外卡组的怪兽除外？"
			-- 将对方额外卡组的卡片组展示给自己确认
			Duel.ConfirmCards(tp,rg)
			-- 提示自己选择要从对方额外卡组除外的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			-- 从对方额外卡组中选择1至3张卡名互不相同的卡片
			local tg=rg:SelectSubGroup(tp,aux.dncheck,false,1,3)
			-- 将选中的对方额外卡组怪兽以表侧表示效果除外（【脚本缺陷/YGO402】所属效果 e1 的 SetCategory 漏含 CATEGORY_REMOVE，仅设了 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON；由于卡文①明确包含确认并除外对方额外卡组怪兽的追加处理，依赖 CATEGORY_REMOVE 分类判定的效果可能漏检 e1，应在 e1:SetCategory 中补充 CATEGORY_REMOVE）
			Duel.Remove(tg,POS_FACEUP,REASON_EFFECT)
			-- 手动洗切对方的额外卡组
			Duel.ShuffleExtra(1-tp)
		end
	end
end
-- ②效果发动条件：这张卡是由于效果原因被破坏
function c30539496.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 筛选墓地中地属性以外、种族为幻龙族且可被特殊召唤的怪兽
function c30539496.thfilter(c,e,tp)
	return c:IsNonAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_WYRM) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果发动检查：自己怪兽区有空位且墓地存在满足条件的非地属性幻龙族怪兽
function c30539496.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只地属性以外的可特召幻龙族怪兽
		and Duel.IsExistingMatchingCard(c30539496.thfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置特殊召唤操作信息：预计从自己墓地特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果处理：若怪兽区有空位则从墓地选1只地属性以外的幻龙族怪兽表侧表示特殊召唤
function c30539496.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 若自己主要怪兽区没有可用空位则终止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 提示自己选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地中选1只地属性以外的幻龙族怪兽
	local g=Duel.SelectMatchingCard(tp,c30539496.thfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的怪兽以表侧表示特殊召唤至自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
