--セレマテック・クラティス
-- 效果：
-- 8星怪兽×2
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：每次对方把魔法卡以外的卡的效果发动，给这张卡放置1个魔力指示物（最多9个）。
-- ②：把这张卡3个魔力指示物取除才能发动。从以下效果让1个适用。
-- ●从卡组把1张魔法卡或1只魔法师族效果怪兽加入手卡。
-- ●从手卡·卡组把1只魔法师族怪兽特殊召唤。
-- ③：这张卡被破坏的场合，可以作为代替把这张卡1个超量素材取除。
local s,id,o=GetID()
-- 注册苏生限制、超量召唤手续、魔力指示物上限（9个）以及放置指示物、代替破坏与起动检索/特招等全部效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 8星怪兽×2。
	aux.AddXyzProcedure(c,nil,8,2)
	c:EnableCounterPermit(0x1)
	c:SetCounterLimit(0x1,9)
	-- ①：每次对方把魔法卡以外的卡的效果发动，给这张卡放置1个魔力指示物（最多9个）——此处在连锁发动时登记标记。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	-- 使用通用函数记录连锁发动时这张卡已在场上表侧存在（配合连锁结束时放置指示物）。
	e1:SetOperation(aux.chainreg)
	c:RegisterEffect(e1)
	-- ①：每次对方把魔法卡以外的卡的效果发动，给这张卡放置1个魔力指示物（最多9个）——此处在连锁处理结束时实际放置指示物。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.ctcon)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)
	-- ③：这张卡被破坏的场合，可以作为代替把这张卡1个超量素材取除。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetTarget(s.dreptg)
	e3:SetOperation(s.drepop)
	c:RegisterEffect(e3)
	-- 这个卡名的②的效果1回合只能使用1次。②：把这张卡3个魔力指示物取除才能发动。从以下效果让1个适用。●从卡组把1张魔法卡或1只魔法师族效果怪兽加入手卡。●从手卡·卡组把1只魔法师族怪兽特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))
	e4:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,id)
	e4:SetCost(s.cost)
	e4:SetTarget(s.stg)
	e4:SetOperation(s.sop)
	c:RegisterEffect(e4)
end
s.mentioned_counter={
	[0x1]=true,
}
-- ①效果放置条件：连锁的效果属于陷阱或怪兽、发动玩家为对方，且发动时这张卡已在场上登记了连锁标记。
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:IsActiveType(TYPE_TRAP+TYPE_MONSTER) and rp==1-tp and e:GetHandler():GetFlagEffect(FLAG_ID_CHAINING)>0
end
-- ①效果放置操作：给这张卡放置1个魔力指示物（0x1，受上限9限制）。
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():AddCounter(0x1,1)
end
-- ③效果代破检查：确认这张卡将被战斗或效果破坏、尚未被其他代破替换，且自身存在可取除的超量素材。
function s.dreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReason(REASON_EFFECT+REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
		and c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) end
	-- 询问玩家是否发动这张卡的代替破坏效果（96为默认代破提示文字）。
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- ③效果代破操作：以效果理由取除这张卡的1个超量素材，以代替破坏。
function s.drepop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_EFFECT)
end
-- ②效果的发动代价：从这张卡取除3个魔力指示物。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanRemoveCounter(tp,0x1,3,REASON_COST) end
	c:RemoveCounter(tp,0x1,3,REASON_COST)
end
-- 检索过滤条件：可加入手卡的魔法卡，或魔法师族的效果怪兽。
function s.thfilter(c)
	return (c:IsType(TYPE_SPELL) or c:IsType(TYPE_EFFECT) and c:IsRace(RACE_SPELLCASTER)) and c:IsAbleToHand()
end
-- 特招过滤条件：可被特殊召唤的魔法师族怪兽。
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_SPELLCASTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的发动合法性检查：确认检索分支或特招分支至少有一个可以适用。
function s.stg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 判定检索分支是否成立：卡组存在可加入手卡的魔法卡或魔法师族效果怪兽。
		local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		-- 判定特招分支的空位条件：自己怪兽区域有空位。
		local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 继续判定特招分支：卡组或手卡存在可被特殊召唤的魔法师族怪兽。
			and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp)
		return b1 or b2
	end
end
-- ②效果处理函数：重新判定可用分支后让玩家选1项适用——从卡组检索1张魔法卡或魔法师族效果怪兽并展示，或从手卡·卡组特殊召唤1只魔法师族怪兽。
function s.sop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新判定处理时检索分支是否仍然成立。
	local b1=Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
	-- 重新判定处理时特招分支的怪兽区空位条件是否成立。
	local b2=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 重新判定处理时卡组或手卡是否仍有可特殊召唤的魔法师族怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,e,tp)
	if not (b1 or b2) then return end
	local op=aux.SelectFromOptions(tp,{b1,aux.Stringid(id,1)},{b2,aux.Stringid(id,2)})  --"从卡组加入手卡/从手卡·卡组特殊召唤"
	if op==1 then
		-- 检索分支：提示玩家选择要加入手卡的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 检索分支：从卡组选择1张符合条件的魔法卡或魔法师族效果怪兽。
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		-- 检索分支：将选中的卡因效果加入自己手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 检索分支：将加入手卡的卡给对方确认。
		Duel.ConfirmCards(1-tp,g)
	else if op==2 then
		-- 特招分支：提示玩家选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 特招分支：从卡组或手卡选择1只符合条件的魔法师族怪兽。
		local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
		-- 特招分支：将选中的魔法师族怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP) end
	end
end
