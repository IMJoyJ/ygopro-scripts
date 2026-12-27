--蕾禍ノ毬首
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。
-- ①：这张卡可以把手卡1只昆虫族·植物族·爬虫类族怪兽送去墓地，从手卡特殊召唤。
-- ②：这张卡召唤·特殊召唤的场合才能发动。「蕾祸之毬首」以外的自己的卡组·除外状态的最多2张「蕾祸」卡加入手卡（同名卡最多1张）。那之后，选自己1张手卡除外。这个回合，自己不是昆虫族·植物族·爬虫类族怪兽不能特殊召唤。
local s,id,o=GetID()
-- 初始化蕾祸之毬首的全部效果，注册手卡自我特殊召唤规则（e1）及召唤·特殊召唤成功时触发的检索并除外手卡效果（e2、e3）。【静态检查提示】e2的SetCategory遗漏CATEGORY_REMOVE（见id 3、id 27）。
function s.initial_effect(c)
	-- ①：这张卡可以把手卡1只昆虫族·植物族·爬虫类族怪兽送去墓地，从手卡特殊召唤。（这个卡名的①的方法的特殊召唤1回合只能有1次）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(s.spcon)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合才能发动。「蕾祸之毬首」以外的自己的卡组·除外状态的最多2张「蕾祸」卡加入手卡（同名卡最多1张）。【真实缺陷·YGO402】e2的SetCategory仅设为CATEGORY_SEARCH+CATEGORY_TOHAND，遗漏了后续必然执行的CATEGORY_REMOVE；影响依赖效果分类的判定，应改为CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_REMOVE。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"检索「蕾祸」卡"
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 过滤函数：筛选可用于支付①效果代价的昆虫族、植物族或爬虫类族且可作为代价送去墓地的手卡怪兽。
function s.filter(c)
	return c:IsRace(RACE_INSECT+RACE_PLANT+RACE_REPTILE) and c:IsAbleToGraveAsCost()
end
-- ①效果的特殊召唤条件函数：检查自己主要怪兽区是否有空位，且手卡中是否存在自身以外满足filter条件的怪兽。
function s.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己主要怪兽区是否至少有1个可用空位。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己手卡中是否存在除自身（c）以外至少1只满足s.filter条件的怪兽。
		and Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_HAND,0,1,c)
end
-- ①效果的特殊召唤操作函数：从手卡选择1只自身以外的昆虫族·植物族·爬虫类族怪兽送去墓地作为代价。
function s.spop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 向玩家提示选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己手卡中选择除自身以外的1只满足s.filter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_HAND,0,1,1,c)
	-- 将选中的怪兽以代价（REASON_COST）方式送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 过滤函数：筛选卡名不为自身、处于表侧或可确认状态、属于「蕾祸」字段且能够加入手卡的卡片。
function s.thfilter(c)
	return not c:IsCode(id) and c:IsFaceupEx() and c:IsSetCard(0x1ab) and c:IsAbleToHand()
end
-- ②效果的对象与发动条件函数：检查是否能除外手卡且卡组·除外区存在可检索的「蕾祸」卡，并登记加入手卡的操作信息。【缺陷补充】此处未登记Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND)，与e2缺少CATEGORY_REMOVE的SetCategory一致。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己卡组和除外区中所有满足s.thfilter条件的「蕾祸」卡集合。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,nil)
	-- 发动条件检查：确认自己可以执行除外操作（Duel.IsPlayerCanRemove）且可加入手卡的候选卡至少有1张。
	if chk==0 then return Duel.IsPlayerCanRemove(tp) and g:GetCount()>=1 end
	-- 登记当前连锁的加入手卡（CATEGORY_TOHAND）操作信息，来源为自己卡组与除外区。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_REMOVED)
end
-- ②效果的处理函数：从卡组·除外区选取1~2张卡名不同的「蕾祸」卡加入手卡，成功后再选自己1张手卡除外，最后施加本回合种族特召限制。【真实缺陷·YGO402】本函数调用了Duel.Remove，但e2的SetCategory未包含CATEGORY_REMOVE。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取自己卡组和除外区中当前满足s.thfilter条件的「蕾祸」卡集合。
	local g=Duel.GetMatchingGroup(s.thfilter,tp,LOCATION_DECK+LOCATION_REMOVED,0,nil)
	-- 向玩家提示选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 使用aux.dncheck约束从候选卡组中选择1~2张卡名互不相同的「蕾祸」卡。
	local tg1=g:SelectSubGroup(tp,aux.dncheck,false,1,2)
	-- 若成功选出并至少有1张卡因效果加入手卡，则继续执行后续确认、洗切与除外手卡处理。
	if tg1 and Duel.SendtoHand(tg1,nil,REASON_EFFECT)~=0 then
		-- 向对方展示加入手卡的卡片。
		Duel.ConfirmCards(1-tp,tg1)
		-- 洗切自己的手卡。
		Duel.ShuffleHand(tp)
		-- 向玩家提示选择要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让玩家从自己手卡中选择1张可除外的卡。
		local tg2=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,1,nil)
		if #tg2>0 then
			-- 中断当前效果，使之后的除外手卡处理与加入手卡视为不同时处理。
			Duel.BreakEffect()
			-- 【真实缺陷·YGO402】将选中的1张自己手卡以表侧表示按效果除外。错误原因：效果e2的SetCategory仅写了CATEGORY_SEARCH+CATEGORY_TOHAND，未包含CATEGORY_REMOVE（thtg中亦未补充CATEGORY_REMOVE的SetOperationInfo）。影响：依赖SetCategory/操作信息检测除外效果的卡片裁定、AI判断及静态分析无法识别该效果含有除外处理。正确思路：在e2:SetCategory中加入CATEGORY_REMOVE，并在thtg内补充Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND)。
			Duel.Remove(tg2,POS_FACEUP,REASON_EFFECT)
		end
	end
	-- 这个回合，自己不是昆虫族·植物族·爬虫类族怪兽不能特殊召唤。（通过Duel.RegisterEffect向自己注册持续至回合结束的EFFECT_CANNOT_SPECIAL_SUMMON誓约标志玩家效果实现）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将种族特殊召唤限制效果注册给玩家自己，持续至本回合结束阶段。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的过滤函数：禁止特殊召唤种族不包含昆虫族、植物族、爬虫类族的怪兽。
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_INSECT+RACE_PLANT+RACE_REPTILE)
end
