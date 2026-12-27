--超重武者ヒキャ－Q
-- 效果：
-- 「超重武者 飞脚-Q」的②的效果1回合只能使用1次。
-- ①：自己墓地没有魔法·陷阱卡存在的场合，这张卡可以从手卡特殊召唤。这个方法特殊召唤成功的回合，自己不是「超重武者」怪兽不能特殊召唤。
-- ②：自己墓地没有魔法·陷阱卡存在的场合，把这张卡解放才能发动。从手卡把最多2只怪兽在对方场上守备表示特殊召唤。那之后，自己从卡组抽出这个效果特殊召唤的怪兽的数量。
function c41141943.initial_effect(c)
	-- ①：自己墓地没有魔法·陷阱卡存在的场合，这张卡可以从手卡特殊召唤。这个方法特殊召唤成功的回合，自己不是「超重武者」怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(41141943,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c41141943.hspcon)
	e1:SetOperation(c41141943.hspop)
	c:RegisterEffect(e1)
	-- ②：自己墓地没有魔法·陷阱卡存在的场合，把这张卡解放才能发动。从手卡把最多2只怪兽在对方场上守备表示特殊召唤。那之后，自己从卡组抽出这个效果特殊召唤的怪兽的数量。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,41141943)
	e2:SetCondition(c41141943.spcon)
	e2:SetCost(c41141943.spcost)
	e2:SetTarget(c41141943.sptg)
	e2:SetOperation(c41141943.spop)
	c:RegisterEffect(e2)
end
-- 定义墓地检查过滤函数：判断卡片是否为魔法卡或陷阱卡。
function c41141943.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ①效果的特殊召唤手续条件：确认自己怪兽区有空位，且自己墓地没有魔法·陷阱卡。
function c41141943.hspcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上怪兽区域是否至少有1个可用空位。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地不存在任何魔法卡或陷阱卡。
		and not Duel.IsExistingMatchingCard(c41141943.filter,tp,LOCATION_GRAVE,0,1,nil)
end
-- ①效果特殊召唤时适用的誓约自肃：注册持续至回合结束的效果，限制自己不能特殊召唤「超重武者」以外的怪兽。
function c41141943.hspop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个方法特殊召唤成功的回合，自己不是「超重武者」怪兽不能特殊召唤。（注：本段切片附带了后续②效果代码，其中spop第68行存在GetLocationCount查错玩家侧的YGO125真实缺陷）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c41141943.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将不能特殊召唤「超重武者」以外怪兽的自肃效果注册到控制者tp上。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制函数：返回true以禁止特殊召唤卡名不带有「超重武者」(0x9a)的怪兽。
function c41141943.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x9a)
end
-- ②效果的发动条件：检查自己墓地没有魔法·陷阱卡。
function c41141943.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地不存在任何魔法卡或陷阱卡。
	return not Duel.IsExistingMatchingCard(c41141943.filter,tp,LOCATION_GRAVE,0,1,nil)
end
-- ②效果的发动代价：确认这张卡可被解放并作为代价解放自身。
function c41141943.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 以代价原因解放这张卡自身。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 定义②效果的手卡怪兽过滤函数：检查卡片能否由tp以表侧守备表示特殊召唤到对方(1-tp)场上。
function c41141943.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE,1-tp)
end
-- ②效果的发动前提检查：确认对方怪兽区有空位、自己可以抽1张卡且手卡有满足特召条件的怪兽。
function c41141943.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上怪兽区域是否至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查自己是否可以通过效果抽1张卡。
		and Duel.IsPlayerCanDraw(tp,1)
		-- 检查自己手卡至少有1张能表侧守备表示特殊召唤到对方场上的怪兽。
		and Duel.IsExistingMatchingCard(c41141943.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从自己手卡特殊召唤至少1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	-- 设置连锁操作信息：预计自己从卡组抽卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果处理：从手卡选最多2只怪兽表侧守备表示特召到对方场上，再按实际特召数量抽卡。【真实缺陷 / YGO125】第68行误查了己方tp而非目标方1-tp的怪兽区空位，导致己方格满时无法特召且数量上限算错。
function c41141943.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己手卡中所有可表侧守备表示特殊召唤到对方场上的怪兽组。
	local g=Duel.GetMatchingGroup(c41141943.spfilter,tp,LOCATION_HAND,0,nil,e,tp)
	-- 【真实缺陷 / YGO125】同一函数第74行及sptg第60行均面向对方(1-tp)场上特召，但此处误查了己方(tp)的怪兽区空位！后果：己方怪兽区已满时会直接return无法特召与抽卡；双方空位不同时会错限数量（己少对多时少召，己多对少时允许玩家多选但实际仅能召出对方空位数）。正确写法应为local ft=math.min(Duel.GetLocationCount(1-tp,LOCATION_MZONE),2)。
	local ft=math.min((Duel.GetLocationCount(tp,LOCATION_MZONE)),2)
	if g:GetCount()==0 or ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向控制者显示选择提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=g:Select(tp,1,ft,nil)
	-- 让tp把所选怪兽以表侧守备表示特殊召唤到对方(1-tp)场上，记录实际成功数量ct。
	local ct=Duel.SpecialSummon(sg,0,tp,1-tp,false,false,POS_FACEUP_DEFENSE)
	if ct>0 then
		-- 中断当前效果处理，使后续抽卡与前面的特殊召唤视为不同时处理。
		Duel.BreakEffect()
		-- 自己以效果原因从卡组抽出ct张卡（与实际特殊召唤成功的怪兽数量相同）。
		Duel.Draw(tp,ct,REASON_EFFECT)
	end
end
