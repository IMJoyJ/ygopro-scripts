--ノクトビジョン・ドラゴン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有龙族·暗属性怪兽特殊召唤的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡作为连接素材送去墓地的场合才能发动。自己抽1张。
-- ③：自己场上的里侧表示卡为对象的魔法·陷阱·怪兽的效果由对方发动时，把墓地的这张卡除外才能发动。那个效果无效。这个回合，对方不能把那些里侧表示卡作为效果的对象。
function c70333910.initial_effect(c)
	-- ①：自己场上有龙族·暗属性怪兽特殊召唤的场合才能发动。这张卡从手卡特殊召唤。（这个卡名的①的效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(70333910,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,70333910)
	e1:SetCondition(c70333910.spcon)
	e1:SetTarget(c70333910.sptg)
	e1:SetOperation(c70333910.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡作为连接素材送去墓地的场合才能发动。自己抽1张。（这个卡名的②的效果1回合只能使用1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(70333910,1))
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_BE_MATERIAL)
	e2:SetCountLimit(1,70333911)
	e2:SetCondition(c70333910.drcon)
	e2:SetTarget(c70333910.drtg)
	e2:SetOperation(c70333910.drop)
	c:RegisterEffect(e2)
	-- ③：自己场上的里侧表示卡为对象的魔法·陷阱·怪兽的效果由对方发动时，把墓地的这张卡除外才能发动。那个效果无效。这个回合，对方不能把那些里侧表示卡作为效果的对象。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(70333910,2))
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCondition(c70333910.discon)
	-- 设置③效果的发动代价：将墓地的这张卡表侧表示除外（aux.bfgcost）。
	e3:SetCost(aux.bfgcost)
	e3:SetOperation(c70333910.disop)
	c:RegisterEffect(e3)
end
-- 定义①效果的怪兽过滤函数spfilter：筛选自己场上表侧表示的龙族·暗属性怪兽。
function c70333910.spfilter(c,tp)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsControler(tp)
end
-- 定义①效果的发动条件spcon：事件中有自己场上的龙族·暗属性怪兽被特殊召唤，且不包含这张卡自身。
function c70333910.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c70333910.spfilter,1,nil,tp) and not eg:IsContains(e:GetHandler())
end
-- 定义①效果的目标检查函数sptg：确认自己怪兽区有空位且这张卡可以从手卡常规特殊召唤。
function c70333910.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己的怪兽区域至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置连锁操作信息：声明本次效果将把这张卡特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数spop：若这张卡仍与效果关联，则从手卡表侧表示特殊召唤到自己场上。
function c70333910.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果的发动条件drcon：确认这张卡是因连接召唤素材而送去墓地的。
function c70333910.drcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and r==REASON_LINK
end
-- 定义②效果的目标检查函数drtg：确认自己可以抽1张卡，设置对象玩家与数量并登记抽卡操作信息。
function c70333910.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己可以效果抽1张卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 将本次连锁的对象玩家设置为发动者tp。
	Duel.SetTargetPlayer(tp)
	-- 将本次连锁的对象参数设置为抽卡数量1。
	Duel.SetTargetParam(1)
	-- 设置连锁操作信息：声明本次效果将由自己抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 定义②效果的处理函数drop：读取目标玩家与抽卡数量并执行效果抽卡。
function c70333910.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁记录的对象玩家p与抽卡数量d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果抽d张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
-- 定义③效果的对象筛选函数tfilter：筛选位于自己场上的里侧表示卡片。
function c70333910.tfilter(c,tp)
	return c:IsOnField() and c:IsControler(tp) and c:IsFacedown()
end
-- 定义③效果的发动条件discon：对方发动了取对象效果，对象中包含自己场上的里侧表示卡，且该连锁效果可以被无效。
function c70333910.discon(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取被连锁的对方效果ev的所有对象卡片组tg。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	-- 确认对象卡片组tg非空且包含至少1张自己场上的里侧表示卡，并且该效果ev可被无效。
	return tg and tg:IsExists(c70333910.tfilter,1,nil,tp) and Duel.IsChainDisablable(ev)
end
-- 定义③效果的处理函数disop：无效对方效果ev，并给ev中仍与效果关联的里侧表示对象卡施加本回合不能成为对方效果对象的单卡永续效果。
function c70333910.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 【静态误报 / YGO310】无效被连锁的对方效果ev。卡文为两句独立陈述“那个效果无效。这个回合，对方不能把那些里侧表示卡作为效果的对象”，并无“无效的场合”或“无效并……”等条件连词；即使ev在连锁处理时变得无法被无效，后续赋予防取对象抗性的处理仍应独立适用，因此不检查Duel.NegateEffect(ev)返回值符合OCG裁定与合法脚本写法。
	Duel.NegateEffect(ev)
	-- 获取对方效果ev的对象中目前仍为里侧表示且与ev有联系的卡片组tg。
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS):Filter(Card.IsFacedown,nil):Filter(Card.IsRelateToEffect,nil,re)
	local tc=tg:GetFirst()
	while tc do
		-- 这个回合，对方不能把那些里侧表示卡作为效果的对象。（为每张符合条件的里侧表示对象卡注册持续至回合结束的防取对象单卡效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
		e1:SetValue(c70333910.tgoval)
		e1:SetCondition(c70333910.tgocon)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetOwnerPlayer(tp)
		tc:RegisterEffect(e1)
		tc=tg:GetNext()
	end
end
-- 定义防取对象效果的适用条件tgoval：仅限制效果拥有者的对方玩家（1-e:GetOwnerPlayer()）不能将其选为对象。
function c70333910.tgoval(e,re,rp)
	return rp==1-e:GetOwnerPlayer()
end
-- 定义防取对象效果的生效条件tgocon：仅在卡片保持里侧表示期间有效。
function c70333910.tgocon(e)
	return e:GetHandler():IsFacedown()
end
