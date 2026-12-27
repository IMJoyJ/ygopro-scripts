--堕天使ゼラート
-- 效果：
-- 自己墓地有暗属性怪兽4种类以上存在的场合，这张卡可以把1只暗属性怪兽解放作上级召唤。
-- ①：从手卡把1只暗属性怪兽送去墓地才能发动。对方场上的怪兽全部破坏。
-- ②：这张卡的①的效果发动的回合的结束阶段发动。这张卡破坏。
function c40921744.initial_effect(c)
	-- 自己墓地有暗属性怪兽4种类以上存在的场合，这张卡可以把1只暗属性怪兽解放作上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40921744,0))  --"把1只暗属性怪兽解放上级召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c40921744.sumcon)
	e1:SetOperation(c40921744.sumop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	-- ①：从手卡把1只暗属性怪兽送去墓地才能发动。对方场上的怪兽全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(40921744,1))  --"对方场上存在的怪兽全部破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(c40921744.descost)
	e2:SetTarget(c40921744.destg)
	e2:SetOperation(c40921744.desop)
	c:RegisterEffect(e2)
	-- ②：这张卡的①的效果发动的回合的结束阶段发动。这张卡破坏。；【脚本缺陷 YGO402】注册e3时漏写了 e3:SetCategory(CATEGORY_DESTROY)。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(40921744,2))  --"这张卡破坏"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c40921744.sdescon)
	e3:SetTarget(c40921744.sdestg)
	e3:SetOperation(c40921744.sdesop)
	c:RegisterEffect(e3)
end
-- 祭品过滤函数：筛选出暗属性怪兽，且为自己场上的卡或对方场上表侧表示的卡（如受可解放对方怪兽效果影响时）。
function c40921744.mfilter(c,tp)
	return c:IsAttribute(ATTRIBUTE_DARK) and (c:IsControler(tp) or c:IsFaceup())
end
-- 上级召唤手续条件函数：判断是否满足“墓地有4种类以上暗属性怪兽，且存在1只可作为祭品的暗属性怪兽”的条件。
function c40921744.sumcon(e,c,minc)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取双方怪兽区域满足mfilter条件的暗属性怪兽组，作为候选祭品。
	local mg=Duel.GetMatchingGroup(c40921744.mfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,tp)
	-- 获取自己墓地所有暗属性怪兽。
	local ag=Duel.GetMatchingGroup(Card.IsAttribute,tp,LOCATION_GRAVE,0,nil,ATTRIBUTE_DARK)
	-- 检查这张卡等级在7以上、最少所需解放数不超过1，且能从mg中选择1只暗属性怪兽作为祭品。
	return c:IsLevelAbove(7) and minc<=1 and Duel.CheckTribute(c,1,1,mg)
		and ag:GetClassCount(Card.GetCode)>=4
end
-- 上级召唤手续处理函数：选择1只暗属性怪兽作为祭品并解放。
function c40921744.sumop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取双方怪兽区域满足mfilter条件的暗属性怪兽组。
	local mg=Duel.GetMatchingGroup(c40921744.mfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil,tp)
	-- 让玩家从候选祭品组mg中选择1只怪兽作为本次上级召唤的祭品。
	local sg=Duel.SelectTribute(tp,c,1,1,mg)
	c:SetMaterial(sg)
	-- 以召唤素材原因（REASON_SUMMON+REASON_MATERIAL）解放所选祭品。
	Duel.Release(sg,REASON_SUMMON+REASON_MATERIAL)
end
-- ①效果代价过滤函数：筛选出暗属性且可作为代价送去墓地的卡。
function c40921744.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToGraveAsCost()
end
-- ①效果代价函数：检查并丢弃手卡1只暗属性怪兽，同时给自身注册本回合结束阶段自毁用的FlagEffect（40921744）。
function c40921744.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1只满足cfilter的暗属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c40921744.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 以代价原因（REASON_COST）从自己手卡丢弃1只暗属性怪兽。
	Duel.DiscardHand(tp,c40921744.cfilter,1,1,REASON_COST)
	e:GetHandler():RegisterFlagEffect(40921744,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- ①效果目标与发动检查函数：检查对方怪兽区是否存在怪兽，并设置破坏操作信息。
function c40921744.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区域（LOCATION_MZONE）至少存在1只怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区域的所有怪兽。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 设置操作信息：本次连锁将破坏对方场上的全部怪兽g（数量为g:GetCount()）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ①效果处理函数：获取对方场上所有怪兽并全部破坏。
function c40921744.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方怪兽区域的当前所有怪兽。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 以效果原因（REASON_EFFECT）将对方场上所有怪兽破坏。
	Duel.Destroy(g,REASON_EFFECT)
end
-- ②效果发动条件函数：检查自身是否带有①效果发动时注册的FlagEffect（40921744），即是否在本回合发动过①效果。
function c40921744.sdescon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(40921744)~=0
end
-- ②效果目标函数：必发效果始终返回true，并设置破坏自身的操作信息（CATEGORY_DESTROY）。
function c40921744.sdestg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：本次连锁将破坏自身e:GetHandler()（数量为1）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- ②效果处理函数：若自身仍与本效果关联且为表侧表示，则将自身破坏。
function c40921744.sdesop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 【脚本缺陷 YGO402】以效果原因（REASON_EFFECT）破坏自身c，但e3在initial_effect中未调用 e3:SetCategory(CATEGORY_DESTROY)（尽管sdestg中已设置了CATEGORY_DESTROY的SetOperationInfo）。影响：依赖Effect.GetCategory/IsHasCategory检测破坏效果的判定会漏识别e3。正确做法是在e3注册前补上 e3:SetCategory(CATEGORY_DESTROY)。
		Duel.Destroy(c,REASON_EFFECT)
	end
end
