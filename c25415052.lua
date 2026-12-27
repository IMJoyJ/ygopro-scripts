--霊魂鳥神－姫孔雀
-- 效果：
-- 「灵魂的降神」降临。这张卡不用仪式召唤不能特殊召唤。
-- ①：这张卡仪式召唤成功的场合才能发动。选对方场上最多3张魔法·陷阱卡回到持有者卡组。那之后，可以从卡组把1只4星以下的灵魂怪兽无视召唤条件特殊召唤。
-- ②：这张卡特殊召唤的回合的结束阶段发动。这张卡回到持有者手卡，在自己场上把2只「灵魂鸟衍生物」（鸟兽族·风·4星·攻/守1500）特殊召唤。
function c25415052.initial_effect(c)
	-- 注册卡片记载的卡名列表：记录「灵魂的降神」（73055622）
	aux.AddCodeList(c,73055622)
	c:EnableReviveLimit()
	-- 「灵魂的降神」降临。这张卡不用仪式召唤不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	-- 设置特殊召唤限制值：仅允许以仪式召唤方式特殊召唤
	e1:SetValue(aux.ritlimit)
	c:RegisterEffect(e1)
	-- ①：这张卡仪式召唤成功的场合才能发动。选对方场上最多3张魔法·陷阱卡回到持有者卡组。那之后，可以从卡组把1只4星以下的灵魂怪兽无视召唤条件特殊召唤。【脚本缺陷/YGO402】e2:SetCategory错写为CATEGORY_TOHAND而漏掉了CATEGORY_TODECK，与tdtg及tdop的回卡组操作不一致
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(25415052,0))  --"对方魔法·陷阱回到卡组"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c25415052.tdcon)
	e2:SetTarget(c25415052.tdtg)
	e2:SetOperation(c25415052.tdop)
	c:RegisterEffect(e2)
	-- ②：这张卡特殊召唤的回合的结束阶段发动。这张卡回到持有者手卡，在自己场上把2只「灵魂鸟衍生物」（鸟兽族·风·4星·攻/守1500）特殊召唤。（通过特殊召唤成功时动态注册结束阶段诱发效果实现）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetOperation(c25415052.retreg)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：判定这张卡是否是通过仪式召唤特殊召唤成功的
function c25415052.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 筛选函数：判定对方场上的卡是否为魔法或陷阱卡且能返回卡组
function c25415052.tdfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToDeck()
end
-- 筛选函数：判定自己卡组的怪兽是否为4星以下的灵魂怪兽且能无视召唤条件特殊召唤
function c25415052.spfilter(c,e,tp)
	return c:IsType(TYPE_SPIRIT) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ①效果的目标函数：确认对方场上至少有1张可返回卡组的魔法·陷阱卡并设置回卡组操作信息
function c25415052.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检测对方场上是否存在至少1张满足tdfilter条件的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c25415052.tdfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 设置当前连锁的操作信息为返回卡组，数量至少1张（不确定具体对象故targets为nil）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,0,0)
end
-- 辅助筛选函数：判定卡片是否在指定玩家p的卡组中
function c25415052.cfilter(c,p)
	return c:IsLocation(LOCATION_DECK) and c:IsControler(p)
end
-- ①效果的处理函数：选对方场上1至3张魔法·陷阱卡返回卡组并洗切，若至少有1张回到卡组或额外卡组，可再从卡组无视召唤条件特召1只4星以下灵魂怪兽
function c25415052.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上所有满足tdfilter条件的魔法·陷阱卡
	local g=Duel.GetMatchingGroup(c25415052.tdfilter,tp,0,LOCATION_ONFIELD,nil)
	if g:GetCount()<=0 then return end
	-- 向发动玩家发送提示信息：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local sg=g:Select(tp,1,3,nil)
	-- 将选中的1至3张魔法·陷阱卡以效果原因洗回持有者卡组并判断是否至少有1张成功执行。【脚本缺陷/YGO402】此处执行了Duel.SendtoDeck且tdtg已设置CATEGORY_TODECK，但e2:SetCategory(第17行)误写了CATEGORY_TOHAND而漏掉了CATEGORY_TODECK；这会导致依赖效果分类(CATEGORY_TODECK)的连锁检测或UI提示误判，应将e2:SetCategory中的CATEGORY_TOHAND替换为CATEGORY_TODECK
	if Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		-- 获取刚刚返回卡组操作实际影响的卡片组
		local sg2=Duel.GetOperatedGroup()
		-- 若实际有卡回到发动玩家的卡组，则洗切发动玩家的卡组
		if sg2:IsExists(c25415052.cfilter,1,nil,tp) then Duel.ShuffleDeck(tp) end
		-- 若实际有卡回到对方的卡组，则洗切对方的卡组
		if sg2:IsExists(c25415052.cfilter,1,nil,1-tp) then Duel.ShuffleDeck(1-tp) end
		if not sg2:IsExists(Card.IsLocation,1,nil,LOCATION_DECK+LOCATION_EXTRA) then return end
		-- 获取自己卡组中所有满足spfilter条件的4星以下灵魂怪兽
		local tg=Duel.GetMatchingGroup(c25415052.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
		-- 检查卡组存在可选灵魂怪兽且己方怪兽区至少有1个空位
		if tg:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 询问发动玩家是否要从卡组把1只灵魂怪兽特殊召唤
			and Duel.SelectYesNo(tp,aux.Stringid(25415052,1)) then  --"是否从卡组把灵魂怪兽特殊召唤？"
			-- 中断当前效果，使回卡组与随后的特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 向发动玩家发送提示信息：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local tc=tg:Select(tp,1,1,nil)
			-- 将选中的灵魂怪兽以表侧表示无视召唤条件特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,true,false,POS_FACEUP)
		end
	end
end
-- ②效果的注册函数：在自身特殊召唤成功时动态注册强制版与选发版两个结束阶段返回手卡并特召衍生物的效果
function c25415052.retreg(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ②：这张卡特殊召唤的回合的结束阶段发动。这张卡回到持有者手卡，在自己场上把2只「灵魂鸟衍生物」（鸟兽族·风·4星·攻/守1500）特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetDescription(1104)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetReset(RESET_EVENT+0x1ee0000+RESET_PHASE+PHASE_END)
	-- 设置强制发动条件：未持有不返回效果且未持有可选择不返回效果时必须发动
	e1:SetCondition(aux.SpiritReturnConditionForced)
	e1:SetTarget(c25415052.rettg)
	e1:SetOperation(c25415052.retop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	-- 设置选发发动条件：未持有不返回效果但持有可选择不返回效果时可选择发动
	e2:SetCondition(aux.SpiritReturnConditionOptional)
	c:RegisterEffect(e2)
end
-- ②效果的目标函数：强制发动时恒可发动，选发时检查空格、青眼精灵龙限制及能否特召衍生物，并设置回手卡与特召衍生物的操作信息
function c25415052.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if e:IsHasType(EFFECT_TYPE_TRIGGER_F) then
			return true
		else
			-- 检查自己怪兽区域是否有至少2个可用空格
			return Duel.GetLocationCount(tp,LOCATION_MZONE)>1
				-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
				and not Duel.IsPlayerAffectedByEffect(tp,59822133)
				-- 检查玩家是否可以特殊召唤「灵魂鸟衍生物」（鸟兽族·风·4星·攻/守1500）
				and Duel.IsPlayerCanSpecialSummonMonster(tp,25415053,0,TYPES_TOKEN_MONSTER,1500,1500,4,RACE_WINDBEAST,ATTRIBUTE_WIND)
		end
	end
	-- 设置当前连锁的操作信息：将这张卡返回手卡，数量为1
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
	-- 设置当前连锁的操作信息：生成2只衍生物
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,0,0)
	-- 设置当前连锁的操作信息：特殊召唤2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,0,0)
end
-- ②效果的处理函数：若这张卡仍表侧在场并成功返回手卡，在满足空位、青眼精灵龙限制与特召条件时同时特召2只「灵魂鸟衍生物」
function c25415052.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否与效果保持联系、表侧表示，并成功将其以效果原因返回持有者手卡
	if c:IsRelateToEffect(e) and c:IsFaceup() and Duel.SendtoHand(c,nil,REASON_EFFECT)~=0
		-- 检查自己怪兽区域是否仍有至少2个可用空格
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查玩家此时是否仍可以特殊召唤「灵魂鸟衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,25415053,0,TYPES_TOKEN_MONSTER,1500,1500,4,RACE_WINDBEAST,ATTRIBUTE_WIND) then
		for i=1,2 do
			-- 创建1只「灵魂鸟衍生物」（25415053）
			local token=Duel.CreateToken(tp,25415053)
			-- 分步特殊召唤该衍生物到自己场上表侧表示
			Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 结束分步特殊召唤并统一完成特殊召唤流程与时点触发
		Duel.SpecialSummonComplete()
	end
end
