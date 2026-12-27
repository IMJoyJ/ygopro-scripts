--EN－エンゲージ・ネオスペース
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
-- ①：把1只「新空间侠」怪兽和1只「元素英雄」怪兽从手卡以及卡组各1只送去墓地才能发动。从卡组把1只「新空间侠」怪兽或者5星以上的「元素英雄」怪兽特殊召唤，从自己的卡组·墓地选1张「融合」加入手卡。这个效果特殊召唤的怪兽是「元素英雄 新宇侠」的场合，那个攻击力上升1000。
local s,id,o=GetID()
-- 初始化卡片效果：登记卡名记述与字段关联，注册①发动效果，并添加额外卡组特殊召唤自定义活动计数器
function s.initial_effect(c)
	-- 登记卡片文本中记载了「元素英雄 新宇侠」(89943723)的卡名
	aux.AddCodeList(c,89943723)
	-- 登记卡片文本中记载了「元素英雄」(0x3008)系列怪兽
	aux.AddSetNameMonsterList(c,0x3008)
	-- 这个卡名的卡在1回合只能发动1张，①：把1只「新空间侠」怪兽和1只「元素英雄」怪兽从手卡以及卡组各1只送去墓地才能发动。从卡组把1只「新空间侠」怪兽或者5星以上的「元素英雄」怪兽特殊召唤，从自己的卡组·墓地选1张「融合」加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器，监听玩家本回合是否从额外卡组特殊召唤过非融合怪兽（注/Info-YGO346：s.counterfilter中c:IsType(TYPE_FUSION)未校验c:IsFaceup()；按OCG规则里侧特召的怪兽不具备公开类型信息，但从额外卡组特召的融合怪兽通常均为表侧表示，省略IsFaceup()属常规写法，严格来说可补充c:IsFaceup()以防极端里侧特召情形）
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 定义计数器过滤函数counterfilter：非额外卡组特召或属于融合怪兽时返回true（不计入限制），否则计数+1（注：若需严防极端额外卡组里侧特召，可将c:IsType(TYPE_FUSION)补为c:IsFaceup() and c:IsType(TYPE_FUSION)）
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_FUSION)
end
-- 定义代价过滤函数costfilter：筛选「新空间侠」或「元素英雄」怪兽且能作为代价送去墓地的卡
function s.costfilter(c)
	return c:IsSetCard(0x1f,0x3008) and c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
end
-- 定义组合校验函数fselect：检查2张卡分别来自手卡与卡组、包含「新空间侠」与「元素英雄」各1只，且送墓后卡组仍存在可特召对象
function s.fselect(g,e,tp)
	-- 检查所选2张卡位置各不相同（手卡与卡组各1只），且一张属「新空间侠」另一张属「元素英雄」
	return g:GetClassCount(Card.GetLocation)==g:GetCount() and aux.gfcheck(g,Card.IsSetCard,0x1f,0x3008)
		-- 检查排除所选2张代价卡g后，卡组中是否仍存在满足spfilter条件的可特殊召唤怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,g,e,tp)
end
-- 定义特召过滤函数spfilter：筛选「新空间侠」怪兽或5星以上的「元素英雄」怪兽且可被本效果特殊召唤的卡
function s.spfilter(c,e,tp)
	return (c:IsSetCard(0x1f) or (c:IsLevelAbove(5) and c:IsSetCard(0x3008))) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的cost函数spcost：获取手卡·卡组候选代价卡，检查时确认本回合未违背额外卡组融合限制且存在合法2卡组合
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己手卡与卡组中满足costfilter条件的全部怪兽作为候选组g
	local g=Duel.GetMatchingGroup(s.costfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
	-- 检查本回合自己是否未从额外卡组特殊召唤过融合怪兽以外的怪兽
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0
		and g:CheckSubGroup(s.fselect,2,2,e,tp) end
	-- 这张卡发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 向玩家tp注册持续到回合结束时的誓约自肃效果，限制不能从额外卡组特殊召唤融合以外的怪兽
	Duel.RegisterEffect(e1,tp)
	-- 向玩家tp发送提示消息，要求选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local sg=g:SelectSubGroup(tp,s.fselect,false,2,2,e,tp)
	-- 将选出的2张怪兽sg作为发动代价(REASON_COST)送去墓地
	Duel.SendtoGrave(sg,REASON_COST)
end
-- 定义特召限制过滤函数splimit：拦截来自额外卡组且不是融合怪兽的特殊召唤
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION)
end
-- 定义检索过滤函数thfilter：筛选卡号为「融合」(24094653)且可加入手卡的卡
function s.thfilter(c)
	return c:IsCode(24094653) and c:IsAbleToHand()
end
-- ①效果的target函数sptg：检查自己怪兽区空位、卡组可特召怪兽及卡组·墓地可检索「融合」是否存在并登记操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在至少1个可用于特殊召唤的空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查卡组中是否存在至少1只满足spfilter条件的可特殊召唤怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
		-- 检查卡组或墓地中是否存在至少1张可加入手卡的「融合」
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，预计从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	-- 登记CATEGORY_TOHAND操作信息，预计从自己卡组或墓地将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ①效果的operation函数spop：从卡组特召目标怪兽，若为「元素英雄 新宇侠」则攻击力上升1000，再从卡组·墓地选1张「融合」加入手卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时若自己怪兽区已无空位则中止后续处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向玩家tp发送提示消息，要求选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组选择1只满足spfilter条件的怪兽准备特殊召唤
	local sc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp):GetFirst()
	-- 将选中的怪兽sc以表侧表示特殊召唤到自己场上，并确认特召成功
	if sc and Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)>0 then
		if sc:IsCode(89943723) then
			-- 这个效果特殊召唤的怪兽是「元素英雄 新宇侠」的场合，那个攻击力上升1000。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(1000)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e1)
		end
		-- 向玩家tp发送提示消息，要求选择要加入手卡的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从自己卡组或墓地选择1张满足thfilter并受王家长眠之谷过滤后的「融合」
		local hg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
		local tc=hg:GetFirst()
		if tc then
			-- 将选中的「融合」tc以效果加入自己手卡
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方展示加入手卡的「融合」tc
			Duel.ConfirmCards(1-tp,tc)
		end
	end
end
