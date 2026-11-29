--燎炎方界神アルディティア・ヘル・ブレイズ
local s,id,o=GetID()
-- 初始化卡片效果：设置苏生限制、融合素材与接触融合手续、特殊召唤条件、墓地特定卡数量加攻以及回额外墓地苏生2只并检索的二速效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合召唤素材要求：卡号15610297的卡加上1只「方界」怪兽。
	aux.AddFusionProcCodeFun(c,15610297,s.mfilter1,1,true,true)
	-- 注册接触融合手续：将自己手卡·场上的满足条件素材卡送去墓地即可不需融合魔法从额外卡组特殊召唤。
	aux.AddContactFusionProcedure(c,s.mfilter2,LOCATION_ONFIELD+LOCATION_HAND,0,Duel.SendtoGrave,REASON_SPSUMMON)
	-- 这张卡用融合召唤以及把自己手卡·场上的上记的卡送去墓地的方法才能从额外卡组特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e0)
	-- ①：这张卡的攻击力上升自己墓地的卡号15610297的卡数量×800。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- ②：这个卡名的②的效果1回合只能使用1次。自己·对方回合才能发动。场上的这张卡回到额外卡组，从自己墓地把2只「方界」怪兽特殊召唤。那之后，从卡组把1张「方界」卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_GRAVE_SPSUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.cost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- 注册自定义操作计数器，检测玩家本回合是否从额外卡组特殊召唤过融合怪兽以外的怪兽。
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 计数器过滤函数：放行非从额外卡组召唤的怪兽或表侧表示的融合怪兽，若特殊召唤其他额外卡组怪兽则触发计数。
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_FUSION) and c:IsFaceup()
end
-- ②效果的代价函数：确认本回合未从额外卡组特召过非融合怪兽，并施加本回合只能从额外卡组特召融合怪兽的誓约限制。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己在本回合是否未从额外卡组特殊召唤过融合怪兽以外的怪兽。
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 为自己注册持续至回合结束时的额外卡组特殊召唤限制誓约效果。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制过滤函数：禁止从额外卡组特殊召唤融合怪兽以外的怪兽。
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION)
end
-- 融合素材过滤条件：判断是否为「方界」融合素材怪兽。
function s.mfilter1(c)
	return c:IsFusionSetCard(0xe3) and c:IsType(TYPE_MONSTER)
end
-- 接触融合素材过滤条件：判断是否为卡号15610297的卡或怪兽卡且可作为代价送去墓地。
function s.mfilter2(c)
	return (c:IsFusionCode(15610297) or c:IsType(TYPE_MONSTER))
		and c:IsAbleToGraveAsCost()
end
-- ①效果的攻击力增益计算函数：统计控制者墓地中卡号15610297的卡数量并乘以800。
function s.atkval(e,c)
	-- 计算自己墓地里卡号为15610297的卡的数量并乘以800作为攻击力增加值。
	return Duel.GetMatchingGroupCount(Card.IsCode,c:GetControler(),LOCATION_GRAVE,0,nil,15610297)*800
end
-- 过滤条件：判断是否为可被特殊召唤的「方界」怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 过滤条件：判断是否为可加入手卡的「方界」卡。
function s.thfilter(c)
	return c:IsSetCard(0xe3) and c:IsAbleToHand()
end
-- ②效果的目标设定函数：检查自身能否回额外、离场后怪兽区空位至少为2、未受「青眼精灵龙」限制且墓地与卡组资源足够。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToExtra()
		-- 检查若自身离开怪兽区后，自己场上可用的主要怪兽区空位是否不少于2个。
		and Duel.GetMZoneCount(tp,c)>=2
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己墓地中是否存在至少2只可特殊召唤的「方界」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,2,nil,e,tp)
		-- 检查自己卡组中是否存在至少1张可加入手卡的「方界」卡。
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向引擎登记连锁操作信息：将自身1张卡返回额外卡组。
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,c,1,0,0)
	-- 向引擎登记连锁操作信息：从自己墓地特殊召唤2只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_GRAVE)
	-- 向引擎登记连锁操作信息：从自己卡组将1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：将自身返回额外卡组后，检查空位、限制与墓地数量，从墓地特召2只「方界」怪兽并从卡组检索1张「方界」卡。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与连锁相关并将其以效果为原因返回额外卡组。
	if c:IsRelateToChain() and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
		and c:IsLocation(LOCATION_EXTRA) then
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,59822133)
			-- 检查自己墓地中不受王家长眠之谷影响的可特召「方界」怪兽是否不足2只，不足则终止处理。
			or Duel.GetMatchingGroupCount(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)<2 then return end
		-- 向自己发送提示信息，要求选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己墓地选择2只不受王家长眠之谷影响的可特召「方界」怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,2,2,nil,e,tp)
		-- 将选中的2只怪兽表侧表示特殊召唤到自己场上，并确认是否成功特召了2只。
		if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==2 then
			-- 向自己发送提示信息，要求选择要加入手卡的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			-- 让玩家从自己卡组中选择1张「方界」卡。
			local sg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
			if sg:GetCount()>0 then
				-- 以效果为原因将选中的「方界」卡加入手卡。
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
				-- 给对方玩家确认从卡组加入手卡的卡。
				Duel.ConfirmCards(1-tp,sg)
			end
		end
	end
end
