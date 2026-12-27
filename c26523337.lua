--ゴーティスの月夜サイクス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。从卡组把「魊影的月夜 赛克斯」以外的1只鱼族怪兽加入手卡。那之后，自己的手卡·场上（表侧表示）1只鱼族怪兽除外。
-- ②：这张卡被除外的场合，从自己的手卡·场上（表侧表示）·墓地把「魊影的月夜 赛克斯」以外的1只鱼族怪兽除外才能发动。这张卡特殊召唤。
local s,id,o=GetID()
-- 注册卡片的三个效果：e1(召唤成功检索并除外)、e2(克隆自e1，特殊召唤成功触发)和e3(自身被除外时除外其他鱼族怪兽以特殊召唤自身)。
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合才能发动。从卡组把「魊影的月夜 赛克斯」以外的1只鱼族怪兽加入手卡。那之后，自己的手卡·场上（表侧表示）1只鱼族怪兽除外。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"卡组检索"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡被除外的场合，从自己的手卡·场上（表侧表示）·墓地把「魊影的月夜 赛克斯」以外的1只鱼族怪兽除外才能发动。这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"这张卡特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_REMOVE)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCost(s.spcost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
end
-- 检索筛选函数：筛选除自身卡名外的鱼族且可加入手卡的怪兽。
function s.filter(c)
	return c:IsRace(RACE_FISH) and c:IsAbleToHand() and not c:IsCode(id)
end
-- 除外筛选函数：筛选手卡或表侧表示场上的鱼族且可除外的怪兽。
function s.rgfilter(c,e,tp)
	return c:IsRace(RACE_FISH) and c:IsAbleToRemove() and c:IsFaceupEx()
end
-- ①效果的发动检查与操作信息设置：确认自己能够除外卡片且卡组存在可检索的目标怪兽，并设置手卡加入的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否能够除外卡片，以及卡组中是否存在满足检索条件(filter)的鱼族怪兽。
	if chk==0 then return Duel.IsPlayerCanRemove(tp) and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组将1张卡加入手卡(CATEGORY_TOHAND)。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组检索1只同名以外的鱼族怪兽加入手卡并给对方确认，那之后从自己手卡·表侧怪兽区选择1只鱼族怪兽除外。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送提示信息，要求选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己从卡组选择1只满足检索条件的鱼族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_DECK,0,1,1,nil)
	-- 若成功选中卡片且将其以效果原因加入手卡成功，则继续后续处理。
	if #g>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)~=0 then
		-- 向对方展示确认刚才从卡组加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
		-- 向自己发送提示信息，要求选择要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让自己从手卡和怪兽区选择1只满足除外条件的鱼族怪兽。
		local rg=Duel.SelectMatchingCard(tp,s.rgfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil)
		if rg:GetCount()>0 then
			-- 中断当前效果，使之后的除外处理与前面的检索加入手卡视为不同时处理。
			Duel.BreakEffect()
			-- 将选中的鱼族怪兽以表侧表示效果除外。[真实缺陷/YGO402] e1 的 SetCategory 仅设置为 CATEGORY_SEARCH+CATEGORY_TOHAND，未包含 CATEGORY_REMOVE，导致依赖 CATEGORY_REMOVE 判定连锁/响应的效果（如 re:IsHasCategory(CATEGORY_REMOVE) 检测）或 AI 提示会漏判；正确写法应在 e1:SetCategory 中补上 CATEGORY_REMOVE。
			Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
		end
	end
end
-- ②效果的代价筛选函数：筛选同名以外、可作为代价除外的手卡·表侧场上·墓地的鱼族怪兽。
function s.costfilter(c)
	return c:IsRace(RACE_FISH) and c:IsAbleToRemoveAsCost() and c:IsFaceupEx() and not c:IsCode(id)
end
-- ②效果的代价检查与支付函数：确认并从自己手卡·怪兽区·墓地将1只其他鱼族怪兽以表侧表示作为代价除外。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡、怪兽区或墓地中是否存在至少1只满足代价条件的鱼族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,nil) end
	-- 向自己发送提示信息，要求选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己从手卡、怪兽区或墓地选择1只满足代价条件的鱼族怪兽。
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的鱼族怪兽以表侧表示作为发动代价(REASON_COST)除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- ②效果的发动检查与操作信息设置：确认这张卡可以被特殊召唤，并登记特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将这张卡特殊召唤(CATEGORY_SPECIAL_SUMMON)。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ②效果的处理函数：若这张卡仍与效果有关联，则将其表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
