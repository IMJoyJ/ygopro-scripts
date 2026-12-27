--特別ダイヤ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：从卡组把1张「临时行车时间表」或「紧急行车时间表」加入手卡。那之后，可以在对方场上把1只「行车时间表衍生物」（机械族·地·10星·攻/守3000）特殊召唤。
-- ②：把墓地的这张卡除外，以自己的墓地·除外状态的1只机械族·10星怪兽为对象才能发动。自己场上1张卡送去墓地，作为对象的怪兽特殊召唤。
local s,id,o=GetID()
-- 注册卡片「特别行车时间表」的记载卡名以及①②效果。
function s.initial_effect(c)
	-- 记录本卡效果文本中记载了「紧急行车时间表」(25274141)与「临时行车时间表」(97520701)的卡名。
	aux.AddCodeList(c,25274141,97520701)
	-- 这个卡名的①②的效果1回合各能使用1次。①：从卡组把1张「临时行车时间表」或「紧急行车时间表」加入手卡。那之后，可以在对方场上把1只「行车时间表衍生物」（机械族·地·10星·攻/守3000）特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_TOKEN+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：把墓地的这张卡除外，以自己的墓地·除外状态的1只机械族·10星怪兽为对象才能发动。自己场上1张卡送去墓地，作为对象的怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	-- 设置②效果的发动代价为将墓地的这张卡表侧表示除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果的检索过滤函数：判定卡片为「紧急行车时间表」或「临时行车时间表」且能加入手卡。
function s.thfilter(c)
	return c:IsCode(25274141,97520701) and c:IsAbleToHand()
end
-- ①效果的发动合法性检查与操作信息设置函数：chk==0时确认卡组存在满足条件的检索目标，并设置加入手卡操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张满足s.thfilter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选1张「临时行车时间表」或「紧急行车时间表」加入手卡并向对方展示，那之后可选择在对方场上特殊召唤1只「行车时间表衍生物」。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示信息：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己从卡组恰好选择1张满足s.thfilter条件的卡。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入其持有者（自己）的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示加入手卡的那张卡。
		Duel.ConfirmCards(1-tp,g)
		-- 检查对方主要怪兽区是否至少有1个空位。
		if Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
			-- 检查自己是否可以在对方场上表侧表示特殊召唤参数为机械族·地·10星·攻守3000的「行车时间表衍生物」。
			and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,3000,3000,10,RACE_MACHINE,ATTRIBUTE_EARTH,POS_FACEUP,1-tp)
			-- 询问自己是否要在对方场上特殊召唤衍生物。
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否特殊召唤衍生物？"
			-- 中断当前效果处理，使之后的衍生物特殊召唤与检索加入手卡视为不同时处理。
			Duel.BreakEffect()
			-- 创建1只「行车时间表衍生物」卡对象（卡号为id+o）。
			local token=Duel.CreateToken(tp,id+o)
			-- 将创建的衍生物以表侧表示特殊召唤到对方场上。
			Duel.SpecialSummon(token,0,tp,1-tp,false,false,POS_FACEUP)
		end
	end
end
-- ②效果的对象过滤函数：判定卡片在墓地或除外状态为表侧表示（IsFaceupEx）、是机械族且等级为10，且能被当前效果特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsRace(RACE_MACHINE) and c:IsLevel(10)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果处理时要送去墓地的卡的过滤函数：判定卡片可以送去墓地，且当chk为true时要求该卡离场后自己至少能空出1个主要怪兽区。
function s.cfilter(c,tp,chk)
	-- 要求卡片可以送去墓地，并且在需要腾格子（chk为true）时，送墓后自己主要怪兽区数量大于0。
	return c:IsAbleToGrave() and (not chk or Duel.GetMZoneCount(tp,c)>0)
end
-- ②效果的对象检查与设置函数：包含chkc转移对象校验、chk==0发动条件检查、选择墓地/除外区对象以及设置送墓与特殊召唤操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移时的合法性校验（防御性缺陷[YGO304]：缺少单侧控制者限定chkc:IsControler(tp)。卡文②及下方chk==0的Duel.IsExistingTarget均限定为自己的墓地·除外状态，若发生对象转移则可能错误接受对方的墓地·除外卡为合法对象；虽当前OCG暂无非场上转对象卡，仍建议补充chkc:IsControler(tp)以保持严格一致）。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.spfilter(chkc,e,tp) end
	-- chk==0时检查自己墓地·除外状态是否存在至少1只可特殊召唤的机械族·10星怪兽作为对象。
	if chk==0 then return Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
		-- 并且检查自己场上是否存在至少1张满足送去墓地后能腾出主怪兽区空位（s.cfilter的chk为true）的卡。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil,tp,true) end
	-- 向自己发送选择提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从自己墓地·除外状态选择1只满足s.spfilter条件的怪兽并设为连锁对象。
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 设置操作信息：预计将自己场上1张卡送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_ONFIELD)
	-- 设置操作信息：预计将作为对象的怪兽g（1只）特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数：优先选择能让怪兽区空出的自己场上1张卡送去墓地（若已无此类卡则退化为任选场上1张可送墓的卡），送墓成功且对象仍与连锁关联、不受王家长眠之谷影响时刷新场地并特殊召唤该对象。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	local g=Group.CreateGroup()
	-- 向自己发送选择提示信息：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 检查自己场上是否仍存在送去墓地后能保证至少有1个主怪兽区空位的卡。
	if Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil,tp,true) then
		-- 若存在，则必须从这些能腾出空位的卡中选择1张送去墓地。
		g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp,true)
	else
		-- 否则（如自己怪兽区已被封锁或无单卡能腾出空位），从自己场上任意可送墓的卡中选择1张送去墓地。
		g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp,false)
	end
	-- 若选到了卡、以效果原因送墓成功且该卡确实进入墓地，则继续判断对象。
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)>0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_GRAVE)
		-- 并且对象怪兽仍与当前连锁关联、且不受王家长眠之谷的影响（若在墓地）。
		and tc:IsRelateToChain() and aux.NecroValleyFilter()(tc) then
		-- 立即刷新场地状态信息，确保怪兽区空位与效果状态已更新。
		Duel.AdjustAll()
		-- 将作为对象的机械族·10星怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
