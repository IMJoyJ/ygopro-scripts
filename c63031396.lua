--サイバネティック・ホライゾン
-- 效果：
-- 这个卡名在规则上也当作「电子暗黑」卡使用。这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是机械族怪兽不能从额外卡组特殊召唤。
-- ①：从手卡以及卡组各把1只龙族·机械族的「电子」怪兽送去墓地才能发动（相同属性最多1只）。从卡组把1只龙族·机械族的「电子」怪兽加入手卡，从额外卡组把1只机械族「电子」融合怪兽送去墓地。
function c63031396.initial_effect(c)
	-- 这个卡名在规则上也当作「电子暗黑」卡使用（由卡片数据库字段实现）。这个卡名的卡在1回合只能发动1张，①：从手卡以及卡组各把1只龙族·机械族的「电子」怪兽送去墓地才能发动（相同属性最多1只）。从卡组把1只龙族·机械族的「电子」怪兽加入手卡，从额外卡组把1只机械族「电子」融合怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,63031396+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c63031396.cost)
	e1:SetTarget(c63031396.target)
	e1:SetOperation(c63031396.activate)
	c:RegisterEffect(e1)
	-- 注册自定义特殊召唤活动计数器（代号63031396），用counterfilter过滤本回合从额外卡组特召的非机械族怪兽；【提示/YGO346】counterfilter未对c:IsRace(RACE_MACHINE)补充c:IsFaceup()校验，若存在从额外卡组里侧特召的情况可能按里侧卡原种族误判，建议改为return not c:IsSummonLocation(LOCATION_EXTRA) or (c:IsFaceup() and c:IsRace(RACE_MACHINE))
	Duel.AddCustomActivityCounter(63031396,ACTIVITY_SPSUMMON,c63031396.counterfilter)
end
-- 自定义活动计数器过滤函数：非从额外卡组特召的怪兽，或从额外卡组特召的机械族怪兽返回true；【提示/YGO346】未校验c:IsFaceup()，若从额外卡组里侧特召则按OCG裁定不具备公开种族，建议在c:IsRace(RACE_MACHINE)前补充c:IsFaceup()
function c63031396.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsRace(RACE_MACHINE)
end
-- 发动代价过滤函数：判定是否为可作为代价送去墓地的龙族或机械族「电子」（0x93）怪兽
function c63031396.costfilter(c)
	return c:IsRace(RACE_DRAGON+RACE_MACHINE) and c:IsSetCard(0x93) and c:IsAbleToGraveAsCost()
end
-- 检索过滤函数：判定是否为可加入手卡的龙族或机械族「电子」（0x93）怪兽
function c63031396.thfilter(c)
	return c:IsRace(RACE_DRAGON+RACE_MACHINE) and c:IsSetCard(0x93) and c:IsAbleToHand()
end
-- 代价子集校验函数：要求选出的2只怪兽分别来自手卡与卡组（位置各异）、属性不同，且排除这2只后卡组仍存在可检索的龙族或机械族「电子」怪兽
function c63031396.fselect(g,tp)
	local sg=g:Clone()
	local res=true
	-- 遍历当前候选代价卡组中的每一张卡，检查其与组内其他卡属性是否不同
	for c in aux.Next(sg) do
		res=res and not sg:IsExists(Card.IsAttribute,1,c,c:GetAttribute())
	end
	-- 校验2张代价卡所在位置不同（手卡与卡组各1张）、属性互不相同，且送墓后卡组仍存在可检索目标
	return g:GetClassCount(Card.GetLocation)==g:GetCount() and res and Duel.IsExistingMatchingCard(c63031396.thfilter,tp,LOCATION_DECK,0,1,g)
end
-- 发动代价函数：检查本回合未从额外卡组特召过非机械族怪兽，且手卡与卡组存在合法的2只代价怪兽组合
function c63031396.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己手卡和卡组中全部满足代价过滤条件的怪兽
	local g=Duel.GetMatchingGroup(c63031396.costfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
	-- 检查本回合自己是否未从额外卡组特殊召唤过机械族以外的怪兽（计数器为0）
	if chk==0 then return Duel.GetCustomActivityCount(63031396,tp,ACTIVITY_SPSUMMON)==0
		and g:CheckSubGroup(c63031396.fselect,2,2,tp) end
	-- 这张卡发动的回合，自己不是机械族怪兽不能从额外卡组特殊召唤。从手卡以及卡组各把1只龙族·机械族的「电子」怪兽送去墓地才能发动（相同属性最多1只）。从卡组把1只龙族·机械族的「电子」怪兽加入手卡，从额外卡组把1只机械族「电子」融合怪兽送去墓地。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c63031396.splimit)
	-- 向自己注册本回合不能从额外卡组特殊召唤机械族以外怪兽的誓约限制效果
	Duel.RegisterEffect(e1,tp)
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:SelectSubGroup(tp,c63031396.fselect,false,2,2,tp)
	-- 将选中的2只代价怪兽（手卡与卡组各1只）以支付代价的原因送去墓地
	Duel.SendtoGrave(sg,REASON_COST)
end
-- 特召限制过滤函数：禁止从额外卡组特殊召唤机械族以外的怪兽
function c63031396.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_MACHINE)
end
-- 额外卡组堆墓过滤函数：判定是否为可送去墓地的机械族「电子」（0x93）融合怪兽
function c63031396.tgfilter(c)
	return c:IsRace(RACE_MACHINE) and c:IsSetCard(0x93) and c:IsType(TYPE_FUSION) and c:IsAbleToGrave()
end
-- 目标检查函数：确认卡组存在可检索的目标且额外卡组存在可送墓的机械族「电子」融合怪兽
function c63031396.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可加入手卡的龙族或机械族「电子」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c63031396.thfilter,tp,LOCATION_DECK,0,1,nil)
		-- 检查自己额外卡组是否存在至少1只可送去墓地的机械族「电子」融合怪兽
		and Duel.IsExistingMatchingCard(c63031396.tgfilter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置操作信息：预计从自己卡组把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	-- 设置操作信息：预计从自己额外卡组把1张卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_EXTRA)
end
-- 效果处理函数：从卡组将1只龙族·机械族「电子」怪兽加入手卡并展示给对方，之后从额外卡组将1只机械族「电子」融合怪兽送去墓地
function c63031396.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1只龙族或机械族「电子」怪兽
	local tc=Duel.SelectMatchingCard(tp,c63031396.thfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	-- 将选中的怪兽因效果加入自己手卡并确认成功
	if tc and Duel.SendtoHand(tc,nil,REASON_EFFECT)~=0 then
		-- 将加入手卡的怪兽展示给对方确认
		Duel.ConfirmCards(1-tp,tc)
		-- 提示玩家选择要送去墓地的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 让玩家从自己额外卡组选择1只机械族「电子」融合怪兽
		local g=Duel.SelectMatchingCard(tp,c63031396.tgfilter,tp,LOCATION_EXTRA,0,1,1,nil)
		if g:GetCount()>0 then
			-- 将选中的机械族「电子」融合怪兽因效果送去墓地
			Duel.SendtoGrave(g,REASON_EFFECT)
		end
	end
end
