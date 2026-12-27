--剛鬼ジャドウ・オーガ
-- 效果：
-- 「刚鬼」怪兽2只
-- ①：1回合1次，这张卡所连接区的怪兽的效果发动时才能发动。那个发动无效并破坏。那之后，可以从自己墓地选「刚鬼 邪道食人魔」以外的1只「刚鬼」怪兽特殊召唤。
function c10552026.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张连接怪兽注册连接召唤手续：素材为2只卡名含有「刚鬼」(0xfc)字段的怪兽
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0xfc),2,2)
	-- 「刚鬼」怪兽2只 ①：1回合1次，这张卡所连接区的怪兽的效果发动时才能发动。那个发动无效并破坏。那之后，可以从自己墓地选「刚鬼 邪道食人魔」以外的1只「刚鬼」怪兽特殊召唤。【真实脚本缺陷】e1:SetCategory仅声明CATEGORY_NEGATE+CATEGORY_DESTROY，遗漏CATEGORY_SPECIAL_SUMMON(YGO402)与CATEGORY_GRAVE_SPSUMMON(YGO265)，且negtg未标注LOCATION_GRAVE的SetOperationInfo，导致《屋敷童》《闭锁世界的冥神》等无法连锁（参见官方FAQ fid=23215）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10552026,0))
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c10552026.negcon)
	e1:SetTarget(c10552026.negtg)
	e1:SetOperation(c10552026.negop)
	c:RegisterEffect(e1)
end
-- 效果①的发动条件函数：确认自身未被战斗破坏，且触发连锁的是位于怪兽区并处于这张卡所连接区内的怪兽的效果，同时该连锁可以被无效
function c10552026.negcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	-- 获取触发连锁ev的发动位置loc、格子序号seq以及控制者p
	local loc,seq,p=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_SEQUENCE,CHAININFO_TRIGGERING_CONTROLER)
	if p==1-tp then seq=seq+16 end
	-- 判定该效果为怪兽效果、发动位置在怪兽区、所在格子位处于本卡连接区域GetLinkedZone()内，并且该连锁可以被无效
	return re:IsActiveType(TYPE_MONSTER) and bit.band(loc,LOCATION_MZONE)~=0 and bit.extract(c:GetLinkedZone(),seq)~=0 and Duel.IsChainNegatable(ev)
end
-- 效果①的发动对象与操作信息设置函数：无条件返回true并登记无效与破坏的操作信息（【缺陷】漏登记从墓地特殊召唤的SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)）
function c10552026.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的操作信息：无效连锁发动(eg中1张卡)
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若发动效果的卡可被破坏且与该效果仍有关联，则登记破坏操作信息(eg中1张卡)
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 墓地特殊召唤过滤函数：筛选卡名含有「刚鬼」(0xfc)字段、不是「刚鬼 邪道食人魔」(10552026)本身且能被特殊召唤的怪兽
function c10552026.spfilter(c,e,tp)
	return c:IsSetCard(0xfc) and not c:IsCode(10552026) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的处理函数：无效并破坏发动的怪兽效果后，若自己主要怪兽区有空位且墓地有满足条件的「刚鬼」怪兽，可选择从墓地将其1只表侧表示特殊召唤
function c10552026.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 先使该连锁发动无效，并在原发动卡与原效果仍有关联时尝试将其破坏，确认破坏成功后才继续后续处理
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) and Duel.Destroy(eg,REASON_EFFECT)>0 then
		-- 检查自己主要怪兽区是否有可用空位，没有空位则直接结束处理
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
		-- 从自己墓地获取受王家长眠之谷效果过滤后的可特殊召唤「刚鬼」怪兽卡片组
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c10552026.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
		-- 若墓地存在可特殊召唤的「刚鬼」怪兽，询问发动玩家是否要进行特殊召唤
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(10552026,1)) then  --"是否选「刚鬼」怪兽特殊召唤？"
			-- 中断当前效果处理，使后续特殊召唤视为与前面的无效并破坏不同时处理
			Duel.BreakEffect()
			-- 向玩家发送选择提示信息：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选中的「刚鬼」怪兽以表侧表示特殊召唤到自己场上。【真实脚本缺陷 YGO265/YGO402】此处包含非取对象从墓地特殊召唤怪兽的处理，但e1:SetCategory缺少CATEGORY_SPECIAL_SUMMON与CATEGORY_GRAVE_SPSUMMON，且negtg未调用SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)；这会导致《屋敷童》《闭锁世界的冥神》等无法正常连锁此效果（官方FAQ fid=23215），也会影响依赖CATEGORY_SPECIAL_SUMMON的判定。正确思路是在SetCategory中补上CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON，并在negtg中登记LOCATION_GRAVE的特殊召唤操作信息
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
