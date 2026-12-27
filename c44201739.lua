--ミラァと燐寸之仔
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合才能发动。同名卡在对方墓地存在的3张卡从手卡·卡组给对方观看（同名卡最多1张），这张卡特殊召唤。
-- ②：对方把魔法·陷阱·怪兽的效果发动时，把这张卡的①的效果特殊召唤的这张卡送去墓地才能发动。把1张对方发动的那张卡的同名卡从卡组·额外卡组送去墓地，那个发动无效。
function c44201739.initial_effect(c)
	-- ①：这张卡在手卡存在的场合才能发动。同名卡在对方墓地存在的3张卡从手卡·卡组给对方观看（同名卡最多1张），这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(44201739,0))  --"从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,44201739)
	e1:SetTarget(c44201739.sptg)
	e1:SetOperation(c44201739.spop)
	c:RegisterEffect(e1)
	-- ②：对方把魔法·陷阱·怪兽的效果发动时，把这张卡的①的效果特殊召唤的这张卡送去墓地才能发动。把1张对方发动的那张卡的同名卡从卡组·额外卡组送去墓地，那个发动无效。（注：存在YGO402缺陷，e2:SetCategory仅写了CATEGORY_NEGATE，漏写了CATEGORY_TOGRAVE，卡组送墓还应留意CATEGORY_DECKDES）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(44201739,1))  --"发动无效"
	e2:SetCategory(CATEGORY_NEGATE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,44201739+1)
	e2:SetCondition(c44201739.negcon)
	e2:SetCost(c44201739.negcost)
	e2:SetTarget(c44201739.negtg)
	e2:SetOperation(c44201739.negop)
	c:RegisterEffect(e2)
end
-- 过滤函数：检查卡的同名卡是否存在于对方墓地，且该卡当前未公开展示
function c44201739.cfilter(c,tp)
	-- 判定对方墓地是否存在与c卡号相同的卡，并且c不是已公开状态
	return Duel.IsExistingMatchingCard(Card.IsCode,tp,0,LOCATION_GRAVE,1,nil,c:GetCode()) and not c:IsPublic()
end
-- ①效果的发动目标函数：检查手卡·卡组是否存在3张卡名互不相同的候选卡、自己怪兽区有空位且自身可特殊召唤
function c44201739.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己手卡·卡组中所有满足cfilter条件的卡片组g
	local g=Duel.GetMatchingGroup(c44201739.cfilter,tp,LOCATION_DECK+LOCATION_HAND,0,nil,tp)
	-- 检查g中是否能选出3张卡名互不相同的卡，且自己主要怪兽区有至少1个空位
	if chk==0 then return g:CheckSubGroup(aux.dncheck,3,3) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的特殊召唤操作信息（对象为自身，数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：从手卡·卡组选择3张卡名互不相同的符合条件的卡给对方确认，洗切手卡与卡组后将自身以SUMMON_VALUE_SELF特殊召唤
function c44201739.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 重新获取自己手卡·卡组中所有满足cfilter条件的卡片组g
	local g=Duel.GetMatchingGroup(c44201739.cfilter,tp,LOCATION_DECK+LOCATION_HAND,0,nil,tp)
	-- 检查g中是否仍能选出3张卡名互不相同的卡
	if g:CheckSubGroup(aux.dncheck,3,3) then
		-- 向控制者发送提示信息：请选择给对方确认的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		-- 让控制者从g中选择3张卡名互不相同的卡组成卡片组sg
		local sg=g:SelectSubGroup(tp,aux.dncheck,false,3,3,nil)
		-- 将选中的3张卡sg给对方确认观看
		Duel.ConfirmCards(1-tp,sg)
		-- 手动洗切自己的手卡
		Duel.ShuffleHand(tp)
		-- 手动洗切自己的卡组
		Duel.ShuffleDeck(tp)
		if not c:IsRelateToEffect(e) then return end
		-- 将自身以SUMMON_VALUE_SELF标记的特殊召唤方式表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的发动条件：自身未被战斗破坏、对方发动效果且该连锁的发动可被无效
function c44201739.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自身不处于战斗破坏待移动状态、发动者ep不是自己且连锁ev可以被无效
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and ep~=tp and Duel.IsChainNegatable(ev)
end
-- ②效果的发动代价函数：检查自身是否由①效果（SUMMON_VALUE_SELF）特殊召唤且可作为代价送墓，并将自身送去墓地
function c44201739.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF and e:GetHandler():IsAbleToGraveAsCost() end
	-- 作为发动代价将这张卡送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤函数：检查卡片是否与对方发动的效果的卡同名，且可以送去墓地
function c44201739.filter(c,re)
	return c:IsCode(re:GetHandler():GetCode()) and c:IsAbleToGrave()
end
-- ②效果的发动目标函数：检查卡组·额外卡组是否存在可送去墓地的同名卡，并设置无效发动与送墓操作信息
function c44201739.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组·额外卡组是否存在至少1张满足filter条件的同名卡
	if chk==0 then return Duel.IsExistingMatchingCard(c44201739.filter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,nil,re) end
	-- 设置当前连锁的无效发动操作信息（对象为连锁卡组eg，数量1）
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 设置当前连锁的送去墓地操作信息（预计从自己卡组·额外卡组送墓1张）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK+LOCATION_EXTRA)
end
-- ②效果的处理函数：从卡组·额外卡组选1张同名卡送去墓地，确认成功送入墓地后使对方效果的发动无效
function c44201739.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者发送提示信息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让控制者从自己卡组·额外卡组选择1张与对方发动卡同名的卡
	local g=Duel.SelectMatchingCard(tp,c44201739.filter,tp,LOCATION_DECK+LOCATION_EXTRA,0,1,1,nil,re)
	-- 【真实缺陷/YGO402】此处以REASON_EFFECT将卡组·额外卡组的卡送去墓地且negtg已调用SetOperationInfo(0,CATEGORY_TOGRAVE,...)，但e2:SetCategory(CATEGORY_NEGATE)漏写了CATEGORY_TOGRAVE（同时从卡组送墓按惯例也漏了CATEGORY_DECKDES）。这会导致依赖GetCategory()判定是否含送墓分类的效果无法识别本效果属于送墓效果；正确做法应补充为e2:SetCategory(CATEGORY_NEGATE+CATEGORY_TOGRAVE)。
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)~=0 and g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 使连锁ev的效果发动无效
		Duel.NegateActivation(ev)
	end
end
