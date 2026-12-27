--古代の機械竜
-- 效果：
-- 这张卡不能特殊召唤。这个卡名的②的效果1回合只能使用1次。
-- ①：自己场上的怪兽不存在的场合或者只有机械族·地属性怪兽的场合，这张卡可以不用解放作召唤。
-- ②：对方把魔法·陷阱卡的效果发动时，把自己的手卡·场上（表侧表示）1只机械族怪兽或者卡组1只「古代的机械巨人」送去墓地才能发动。那个效果无效。
local s,id,o=GetID()
-- 卡片初始化函数：登记卡名关联「古代的机械巨人」，并依次注册不能特殊召唤的规则效果、①不用解放作召唤的手续效果、②无效对方魔法·陷阱卡效果的诱发即时效果。
function s.initial_effect(c)
	-- 记录本卡文本记载了卡名「古代的机械巨人」(83104731)，用于卡名关联检索与判定。
	aux.AddCodeList(c,83104731)
	-- 这张卡不能特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 将特殊召唤条件返回值设为 aux.FALSE（恒返回 false），禁止以任何方式特殊召唤这张卡。
	e0:SetValue(aux.FALSE)
	c:RegisterEffect(e0)
	-- ①：自己场上的怪兽不存在的场合或者只有机械族·地属性怪兽的场合，这张卡可以不用解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"不用解放作召唤"
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(s.ntcon)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：对方把魔法·陷阱卡的效果发动时，把自己的手卡·场上（表侧表示）1只机械族怪兽或者卡组1只「古代的机械巨人」送去墓地才能发动。那个效果无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"魔法·陷阱卡无效"
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.discon)
	e2:SetCost(s.discost)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示且种族为机械族、属性为地属性的怪兽。
function s.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_EARTH)
end
-- ①效果召唤手续条件函数：检查在无需解放召唤(minc==0)、等级5以上且自己怪兽区有空位时，自己场上无怪兽或仅存在表侧表示的机械族·地属性怪兽。
function s.ntcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查当前无需解放即可通常召唤(minc==0)、本卡等级5以上且自己怪兽区至少有1个空位。
	return minc==0 and c:IsLevelAbove(5) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 分支一：检查自己怪兽区存在至少1只表侧表示的机械族·地属性怪兽，
		and (Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
			-- 且自己怪兽区不存在任何不满足 s.cfilter（非表侧、非机械族或非地属性）的怪兽。
			and not Duel.IsExistingMatchingCard(aux.NOT(s.cfilter),tp,LOCATION_MZONE,0,1,nil)
			-- 或者分支二：自己怪兽区域不存在任何怪兽。
			or not Duel.IsExistingMatchingCard(nil,tp,LOCATION_MZONE,0,1,nil))
end
-- ②效果发动条件函数：排除自身已战斗破坏确定的状态，并检查当前连锁是否为对方发动的魔法·陷阱卡效果且可被无效。
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	return ep==1-tp
		-- 判断触发连锁是否为魔法·陷阱卡的效果且调用了 Duel.IsChainNegatable(ev)；【规范缺陷/YGO347】结算执行的是 Duel.NegateEffect(ev) 而非 NegateActivation，按规范与语义应改用 Duel.IsChainDisablable(ev)（注：当前 ocgcore 源码 libduel.cpp:4605-4619 中两函数在发动条件阶段均恒返回 true，故现行引擎下无实际运行差异）。
		and re:IsActiveType(TYPE_SPELL+TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
-- 过滤函数：筛选手卡或怪兽区的机械族怪兽、或卡组中的「古代的机械巨人」(83104731)，且满足表侧表示（IsFaceupEx）及可作为代价送去墓地。
function s.cgfilter(c)
	return (c:IsRace(RACE_MACHINE) and c:IsLocation(LOCATION_HAND+LOCATION_MZONE)
		or c:IsCode(83104731) and c:IsLocation(LOCATION_DECK))
		and c:IsAbleToGraveAsCost() and c:IsFaceupEx()
end
-- ②效果代价函数：检查并选择1张符合 cgfilter 的手卡·场上（表侧表示）机械族怪兽或卡组「古代的机械巨人」作为代价送去墓地。
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡·怪兽区·卡组是否存在至少1张满足 cgfilter 的代价卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cgfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_DECK,0,1,nil) end
	-- 提示发动玩家选择要送去墓地的代价卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己手卡·怪兽区·卡组中选择1张符合条件的代价卡。
	local g=Duel.SelectMatchingCard(tp,s.cgfilter,tp,LOCATION_HAND+LOCATION_MZONE+LOCATION_DECK,0,1,1,nil)
	-- 将选出的代价卡以代价原因(REASON_COST)送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果目标检查函数：无额外发动条件，并将被连锁的魔法·陷阱卡效果(eg)登记为 CATEGORY_DISABLE 操作信息。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计将被连锁的对方魔法·陷阱卡(eg)的效果无效化。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ②效果结算函数：使对应连锁编号 ev 的效果无效。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁编号为 ev 的对方魔法·陷阱卡的那个效果无效。
	Duel.NegateEffect(ev)
end
