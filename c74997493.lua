--鎖龍蛇－スカルデット
-- 效果：
-- 卡名不同的怪兽2只以上
-- ①：这张卡得到作为这张卡的连接素材的怪兽数量的以下效果。
-- ●2只以上：这张卡所连接区有怪兽召唤·特殊召唤的场合发动。那些怪兽的攻击力·守备力上升300。
-- ●3只以上：1回合1次，自己主要阶段才能发动。从手卡把1只怪兽特殊召唤。
-- ●4只：这张卡连接召唤时才能发动。自己抽4张。那之后，选自己3张手卡用喜欢的顺序回到卡组下面。
function c74997493.initial_effect(c)
	-- 注册连接召唤手续：需要2只以上满足lcheck（卡名各不相同）的怪兽作为连接素材。
	aux.AddLinkProcedure(c,nil,2,nil,c74997493.lcheck)
	c:EnableReviveLimit()
	-- ①：这张卡得到作为这张卡的连接素材的怪兽数量的以下效果。连接召唤成功时根据素材数量（2只以上/3只以上）动态赋予对应效果并添加客户端提示。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c74997493.regcon)
	e2:SetOperation(c74997493.regop)
	c:RegisterEffect(e2)
	-- ●4只：这张卡连接召唤时才能发动。自己抽4张。那之后，选自己3张手卡用喜欢的顺序回到卡组下面。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(74997493,2))  --"抽滤"
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCondition(c74997493.drcon)
	e3:SetTarget(c74997493.drtg)
	e3:SetOperation(c74997493.drop)
	c:RegisterEffect(e3)
end
-- 连接素材组合检查函数：验证所选素材的卡名种类数等于素材总数，即卡名各不相同。
function c74997493.lcheck(g,lc)
	return g:GetClassCount(Card.GetLinkCode)==g:GetCount()
end
-- 连接召唤赋予效果的条件函数：确认这张卡是以连接召唤方式特殊召唤的。
function c74997493.regcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_LINK)
end
-- 连接召唤赋予效果的处理函数：当连接素材为2只以上时赋予连接区召唤加攻防必发效果，为3只以上时额外赋予手卡特召起动效果。
function c74997493.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetMaterialCount()>=2 then
		-- ●2只以上：这张卡所连接区有怪兽召唤·特殊召唤的场合发动。那些怪兽的攻击力·守备力上升300。（注意：atkcon仅用GetLinkedGroup()检查，召唤后立刻离场的怪兽会漏触发）
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(74997493,0))  --"攻击力·守备力上升"
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
		e1:SetProperty(EFFECT_FLAG_DELAY)
		e1:SetCode(EVENT_SUMMON_SUCCESS)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCondition(c74997493.atkcon)
		e1:SetOperation(c74997493.atkop)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EVENT_SPSUMMON_SUCCESS)
		c:RegisterEffect(e2)
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(74997493,3))  --"2只以上怪兽为素材"
	end
	if c:GetMaterialCount()>=3 then
		-- ●3只以上：1回合1次，自己主要阶段才能发动。从手卡把1只怪兽特殊召唤。
		local e3=Effect.CreateEffect(c)
		e3:SetDescription(aux.Stringid(74997493,1))  --"从手卡把1只怪兽特殊召唤"
		e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
		e3:SetType(EFFECT_TYPE_IGNITION)
		e3:SetRange(LOCATION_MZONE)
		e3:SetCountLimit(1)
		e3:SetTarget(c74997493.sptg)
		e3:SetOperation(c74997493.spop)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e3)
		c:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(74997493,4))  --"3只以上怪兽为素材"
	end
end
-- 过滤表侧表示且包含在指定卡片组g（连接区怪兽）中的卡。
function c74997493.cfilter(c,g)
	return c:IsFaceup() and g:IsContains(c)
end
-- ●2只以上效果的发动条件函数：检查本次召唤/特召的卡片组eg中是否有怪兽位于这张卡的连接区。
function c74997493.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- [真实缺陷/YGO396] 仅通过GetLinkedGroup()检查eg，未配合GetLinkedZone与GetPreviousSequence记录/判定召唤当时的位置；当怪兽召唤·特殊召唤到连接区后立刻离场（如彼岸怪兽自爆等场景）时，GetLinkedGroup()已不包含该怪兽，会导致此必发效果漏触发。应结合GetLinkedZone()及PreviousControler/PreviousLocation/PreviousSequence判断。
	local lg=e:GetHandler():GetLinkedGroup()
	return lg and eg:IsExists(c74997493.cfilter,1,nil,lg)
end
-- ●2只以上效果的处理函数：筛选eg中目前位于这张卡连接区的表侧表示怪兽，令其攻击力·守备力永久上升300（直到离场或变里侧）。
function c74997493.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local lg=c:GetLinkedGroup()
	if not lg then return end
	local g=eg:Filter(c74997493.cfilter,nil,lg)
	local tc=g:GetFirst()
	while tc do
		-- 那些怪兽的攻击力·守备力上升300。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(300)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- 过滤可被当前效果通常特殊召唤的怪兽。
function c74997493.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ●3只以上效果的发动检测函数：检查自己怪兽区是否有空位且手卡是否存在可特殊召唤的怪兽。
function c74997493.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且检查自己手卡是否至少有1只满足spfilter的可特召怪兽。
		and Duel.IsExistingMatchingCard(c74997493.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- ●3只以上效果的处理函数：确认有空位后从手卡选择1只怪兽特殊召唤到自己场上。
function c74997493.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己怪兽区仍有可用空位，否则中断处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向发动方显示提示信息“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动方从自己手卡选择1只可特殊召唤的怪兽。
	local g=Duel.SelectMatchingCard(tp,c74997493.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ●4只效果的发动条件函数：确认这张卡是以连接召唤方式特殊召唤且使用了恰好4只连接素材。
function c74997493.drcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_LINK) and c:GetMaterialCount()==4
end
-- ●4只效果的发动检测函数：检查自己能否抽4张卡，并设置目标玩家、数量及抽卡/回卡组的操作信息。
function c74997493.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己可以效果抽4张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,4) end
	-- 将当前连锁的目标玩家设置为发动方tp。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的目标参数（抽卡数量）设置为4。
	Duel.SetTargetParam(4)
	-- 设置操作信息：预计由发动方从卡组抽4张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,4)
	-- 设置操作信息：预计将发动方3张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,3)
end
-- ●4只效果的处理函数：执行抽4张卡，若恰好抽了4张且手卡有至少3张可回卡组的卡，则洗切手卡后选3张按喜欢的顺序放回卡组底部。
function c74997493.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁的目标玩家p与目标数量d（4）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 令玩家p抽4张卡，并判断是否成功抽到了4张。
	if Duel.Draw(p,d,REASON_EFFECT)==4 then
		-- 获取玩家p手卡中所有可以返回卡组的卡。
		local g=Duel.GetMatchingGroup(Card.IsAbleToDeck,p,LOCATION_HAND,0,nil)
		if g:GetCount()<3 then return end
		-- 手动洗切玩家p的手卡。
		Duel.ShuffleHand(p)
		-- 中断当前效果处理，使抽卡与选卡放回卡组底视为不同时处理。
		Duel.BreakEffect()
		-- 向玩家p显示提示信息“请选择要返回卡组的卡”。
		Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local sg=g:Select(p,3,3,nil)
		-- 让玩家p按喜欢的顺序将所选3张卡放回卡组底部。
		aux.PlaceCardsOnDeckBottom(p,sg)
	end
end
