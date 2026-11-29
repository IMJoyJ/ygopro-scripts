--溟淵方界神アビス・ヴァグラーダ
local s,id,o=GetID()
-- 卡片初始化函数，记述关联卡名、注册「方界」怪兽×3融合召唤手续、①加攻效果、②怪兽效果免疫、③回额外并墓地特召及检索效果，并添加额外卡组特召活动计数器
function s.initial_effect(c)
	-- 在卡片上记录关联卡「方界胤 维贾姆」（15610297）的卡名记述信息
	aux.AddCodeList(c,15610297)
	-- 注册融合召唤手续：3只「方界」怪兽，并允许相应融合替代检查
	aux.AddFusionProcFunRep(c,s.ffilter,3,true)
	c:EnableReviveLimit()
	-- ①：这张卡的攻击力上升自己墓地的「方界胤 维贾姆」数量×1000。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- ②：这张卡不受攻击力比这张卡低的怪兽发动的效果影响。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.immval)
	c:RegisterEffect(e2)
	-- 这个卡名的③的效果1回合只能使用1次，发动的回合自己不是融合怪兽不能从额外卡组特殊召唤。③：自己·对方回合才能发动。场上的这张卡回到额外卡组。那之后，从自己墓地把3只「方界」怪兽特殊召唤，那之后从卡组把1张「方界」卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON+CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_GRAVE_SPSUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1,id)
	e3:SetCost(s.cost)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- 添加自定义特殊召唤活动计数器，用于判定本回合发动玩家是否曾从额外卡组特殊召唤非融合怪兽
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 活动计数器过滤函数：非额外卡组特殊召唤或从额外卡组表侧特殊召唤的融合怪兽均视为合法
function s.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_FUSION) and c:IsFaceup()
end
-- ③效果的代价函数：检查本回合未从额外卡组特殊召唤融合怪兽以外的怪兽，并施加本回合仅能从额外卡组特殊召唤融合怪兽的誓约限制
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认本回合玩家tp的违规额外卡组特殊召唤活动计数为0
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 发动这个效果的回合，自己不是融合怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	-- 为发动玩家注册直到回合结束时有效的额外卡组融合怪兽特殊召唤限定誓约效果
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制过滤函数：禁止从额外卡组特殊召唤非融合怪兽
function s.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_FUSION)
end
-- 融合素材过滤函数：属于「方界」字段的怪兽
function s.ffilter(c)
	return c:IsFusionSetCard(0xe3)
end
-- ①效果的攻击力增益计算函数
function s.atkval(e,c)
	-- 计算自己墓地中「方界胤 维贾姆」（15610297）的数量并乘以1000作为攻击力上升数值
	return Duel.GetMatchingGroupCount(Card.IsCode,c:GetControler(),LOCATION_GRAVE,0,nil,15610297)*1000
end
-- ②效果的免疫判定函数：仅对攻击力低于自身的怪兽发动的效果免疫
function s.immval(e,te)
	if not te:IsActiveType(TYPE_MONSTER) or not te:IsActivated() then return false end
	local catk=e:GetHandler():GetAttack()
	local tc=te:GetHandler()
	local atk=tc:GetTextAttack()
	-- 获取当前正在处理的连锁总层数
	local ct=Duel.GetCurrentChain()
	for ev=1,ct do
		-- 遍历连锁并获取第ev连锁触发的效果对象
		local ce=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_EFFECT)
		if ce==te then
			if tc:IsRelateToChain(ev) and not tc:IsFacedown() then
				atk=tc:GetAttack()
			end
		end
	end
	return atk>=0 and atk<catk
end
-- 过滤③效果要特殊召唤的卡：自己墓地中可特殊召唤的「方界」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xe3) and c:IsType(TYPE_MONSTER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 过滤③效果要检索的卡：卡组中可加入手卡的「方界」卡
function s.thfilter(c)
	return c:IsSetCard(0xe3) and c:IsAbleToHand()
end
-- ③效果的目标函数：检查自身回额外、空出3个怪兽区空位、无青眼精灵龙限制、墓地3只「方界」怪兽及卡组1张「方界」卡
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToExtra()
		-- 发动检查：确认自身离开怪兽区后，自己怪兽区至少有3个可用空位
		and Duel.GetMZoneCount(tp,c)>=3
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 发动检查：确认自己墓地存在至少3只可特殊召唤的「方界」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,3,nil,e,tp)
		-- 发动检查：确认卡组存在至少1张可加入手卡的「方界」卡
		and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记将这张卡送回额外卡组的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOEXTRA,c,1,0,0)
	-- 登记从自己墓地特殊召唤3只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,LOCATION_GRAVE)
	-- 登记从自己卡组把1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果的处理函数：把这张卡送回额外卡组，校验空位与墓地数量后从墓地特殊召唤3只「方界」怪兽并从卡组检索1张「方界」卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡仍在连锁中并尝试以效果将其送回额外卡组
	if c:IsRelateToChain() and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0
		and c:IsLocation(LOCATION_EXTRA) then
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.GetLocationCount(tp,LOCATION_MZONE)<3 or Duel.IsPlayerAffectedByEffect(tp,59822133)
			-- 若受王家长眠之谷影响后墓地可特殊召唤的「方界」怪兽不足3只则中断后续处理
			or Duel.GetMatchingGroupCount(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)<3 then return end
		-- 向发动玩家发送选择要特殊召唤的卡的提示信息
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己墓地选择3只满足条件且不受王家长眠之谷影响的「方界」怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,3,3,nil,e,tp)
		-- 执行特殊召唤并判断3只怪兽是否全部成功特殊召唤
		if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)==3 then
			-- 向发动玩家发送选择要加入手卡的卡的提示信息
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			-- 从卡组选择1张满足条件的「方界」卡
			local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
			if g:GetCount()>0 then
				-- 将选中的「方界」卡以效果加入手卡
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				-- 向对方展示确认加入手卡的「方界」卡
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
end
