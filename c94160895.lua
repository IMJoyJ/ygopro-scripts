--真竜凰マリアムネ
-- 效果：
-- 「真龙凰 玛丽亚姆内」的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。从这张卡以外的手卡以及自己场上的表侧表示怪兽之中把包含风属性怪兽的2只怪兽破坏，这张卡从手卡特殊召唤，把2只风属性怪兽破坏的场合，可以从对方卡组上面把4张卡除外。
-- ②：这张卡被效果破坏的场合才能发动。从卡组把1只风属性以外的幻龙族怪兽加入手卡。
function c94160895.initial_effect(c)
	-- 「真龙凰 玛丽亚姆内」的①②的效果1回合各能使用1次。①：自己主要阶段才能发动。从这张卡以外的手卡以及自己场上的表侧表示怪兽之中把包含风属性怪兽的2只怪兽破坏，这张卡从手卡特殊召唤，把2只风属性怪兽破坏的场合，可以从对方卡组上面把4张卡除外。（注：e1 的 SetCategory 漏写 CATEGORY_REMOVE，详见第91行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(94160895,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,94160895)
	e1:SetTarget(c94160895.sptg)
	e1:SetOperation(c94160895.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡被效果破坏的场合才能发动。从卡组把1只风属性以外的幻龙族怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(94160895,1))  --"加入手卡"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,94160896)
	e2:SetCondition(c94160895.thcon)
	e2:SetTarget(c94160895.thtg)
	e2:SetOperation(c94160895.thop)
	c:RegisterEffect(e2)
end
-- 定义破坏候补过滤函数：必须是怪兽卡，且在手卡或为场上表侧表示。
function c94160895.desfilter(c)
	return c:IsType(TYPE_MONSTER) and (c:IsLocation(LOCATION_HAND) or c:IsFaceup())
end
-- 定义怪兽区满格时的破坏候补过滤函数：必须是主要怪兽区（序号<5）的表侧表示怪兽，以确保破坏后腾出可用格子。
function c94160895.desfilter2(c)
	return c:IsFaceup() and c:GetSequence()<5
end
-- 定义主要怪兽区怪兽过滤函数：必须是自己控制、位于主要怪兽区（序号<5）的怪兽。
function c94160895.mzfilter(c,tp)
	return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:GetSequence()<5
end
-- ①效果的目标处理函数：根据当前主要怪兽区空位数收集可破坏怪兽集合（受「真龙皇 法·王·兽」88581108 影响时可额外选取对方场上怪兽），并校验发动条件。
function c94160895.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 获取自己主要怪兽区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local g=nil
	if ft>-1 then
		local loc=0
		-- 检查自己是否受「真龙皇 法·王·兽」（88581108）效果影响，若是则允许把对方怪兽区表侧怪兽也纳入破坏候补。
		if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc=LOCATION_MZONE end
		-- 当自己主要怪兽区格子足够（ft>-1）时，从手卡与怪兽区（受法王兽影响时含对方怪兽区）获取满足条件的破坏候补怪兽。
		g=Duel.GetMatchingGroup(c94160895.desfilter,tp,LOCATION_MZONE+LOCATION_HAND,loc,c)
	else
		-- 当自己主要怪兽区已满且格子不足（ft<=-1）时，仅从自己主要怪兽区获取表侧表示怪兽作为破坏候补（以便腾出空格）。
		g=Duel.GetMatchingGroup(c94160895.desfilter2,tp,LOCATION_MZONE,0,c)
	end
	if chk==0 then return ft>-2 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		and g:GetCount()>=2 and g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WIND)
		and (ft~=0 or g:IsExists(c94160895.mzfilter,1,nil,tp)) end
	-- 设置连锁操作信息：登记预计从自己怪兽区（实际也可含手卡）破坏2张卡的处理（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,nil,2,tp,LOCATION_MZONE)
	-- 设置连锁操作信息：登记将本卡特殊召唤的处理（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ①效果的处理函数：选包含至少1只风属性怪兽的2只怪兽破坏，成功破坏2只后特殊召唤本卡；若破坏了2只风属性怪兽，则可选将对方卡组顶4张卡除外。
function c94160895.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 重新获取自己主要怪兽区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local g=nil
	if ft>-1 then
		local loc=0
		-- 检查自己是否受「真龙皇 法·王·兽」（88581108）效果影响，若是则将对方怪兽区纳入可选范围。
		if Duel.IsPlayerAffectedByEffect(tp,88581108) then loc=LOCATION_MZONE end
		-- 当空格数 ft>-1 时，收集手卡与场上表侧怪兽（受法王兽影响时含对方场上）作为破坏候补。
		g=Duel.GetMatchingGroup(c94160895.desfilter,tp,LOCATION_MZONE+LOCATION_HAND,loc,c)
	else
		-- 当空格数 ft<=-1 时，仅收集自己主要怪兽区的表侧怪兽作为破坏候补。
		g=Duel.GetMatchingGroup(c94160895.desfilter2,tp,LOCATION_MZONE,0,c)
	end
	if g:GetCount()<2 or not g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_WIND) then return end
	local g1=nil
	-- 提示玩家选择第1只要破坏的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if ft==0 then
		g1=g:FilterSelect(tp,c94160895.mzfilter,1,1,nil,tp)
	else
		g1=g:Select(tp,1,1,nil)
	end
	-- 提示玩家选择第2只要破坏的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	if g1:GetFirst():IsAttribute(ATTRIBUTE_WIND) then
		local g2=g:Select(tp,1,1,g1:GetFirst())
		g1:Merge(g2)
	else
		local g2=g:FilterSelect(tp,Card.IsAttribute,1,1,g1:GetFirst(),ATTRIBUTE_WIND)
		g1:Merge(g2)
	end
	local rm=g1:IsExists(Card.IsAttribute,2,nil,ATTRIBUTE_WIND)
	-- 以效果原因同时破坏选中的2只怪兽，并判断是否成功破坏了2只。
	if Duel.Destroy(g1,REASON_EFFECT)==2 then
		if not c:IsRelateToEffect(e) then return end
		-- 将本卡从手卡以表侧表示特殊召唤到自己场上，若召唤失败则直接结束处理。
		if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)==0 then
			return
		end
		-- 获取对方卡组最上方的4张卡。
		local rg=Duel.GetDecktopGroup(1-tp,4)
		if rm and rg:GetCount()>0 and rg:FilterCount(Card.IsAbleToRemove,nil)==4
			-- 若此前破坏了2只风属性怪兽且对方卡组顶4张均可除外，则询问玩家是否将其除外。
			and Duel.SelectYesNo(tp,aux.Stringid(94160895,2)) then  --"是否把对方卡组的卡除外？"
			-- 禁用紧接着一次操作的洗卡检测，确保从卡组顶端除外后不会错误洗切对方卡组。
			Duel.DisableShuffleCheck()
			-- 【脚本缺陷 / YGO402】真实缺陷：本行调用 Duel.Remove 将对方卡组顶4张卡表侧除外，但 e1 第9行 SetCategory 仅写了 CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE。经核查官方 FAQ（cid=12940），该除外虽为破坏2只风属性怪兽时可选的追加处理，但与破坏、特召处于同一效果处理中且视为同时处理（并非延迟子效果）。影响：依赖 e:IsHasCategory(CATEGORY_REMOVE) 判定的效果无法识别本效果包含除外处理。正确写法应为 e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)。
			Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
-- ②效果的发动条件：确认本卡是由于卡片效果（REASON_EFFECT）被破坏。
function c94160895.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsReason(REASON_EFFECT)
end
-- 定义检索过滤函数：必须是风属性以外的幻龙族怪兽且能够加入手卡。
function c94160895.thfilter(c)
	return c:IsNonAttribute(ATTRIBUTE_WIND) and c:IsRace(RACE_WYRM) and c:IsAbleToHand()
end
-- ②效果的目标处理函数：检查卡组是否存在可检索怪兽并登记检索操作信息。
function c94160895.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：确认自己卡组存在至少1只符合条件的非风属性幻龙族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c94160895.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：登记从自己卡组将1张卡加入手卡的处理。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从自己卡组选1只风属性以外的幻龙族怪兽加入手卡并向对方展示。
function c94160895.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只非风属性幻龙族怪兽。
	local g=Duel.SelectMatchingCard(tp,c94160895.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因加入原本持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开确认刚刚加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
