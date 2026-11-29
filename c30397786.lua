--白き幻獣－青眼の白龍
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡从卡组加入手卡时或者自己怪兽被战斗破坏时，把手卡的这张卡给对方观看才能发动。这张卡特殊召唤。
-- ②：这张卡从手卡·卡组特殊召唤的场合才能发动。对方场上的怪兽全部破坏。这个回合，自己不用「青眼」怪兽不能直接攻击。
-- ③：场上的这张卡为对象的效果发动时，丢弃1张手卡才能发动。那个效果无效。
local s,id,o=GetID()
-- 初始化卡片效果：注册从手卡特召自身(e1/e2)、破坏对方场上全部怪兽(e3)及无效以自身为对象的效果(e4)
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡从卡组加入手卡时，把手卡的这张卡给对方观看才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon1)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ①：自己怪兽被战斗破坏时，把手卡的这张卡给对方观看才能发动。这张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon2)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ②：这张卡从手卡·卡组特殊召唤的场合才能发动。对方场上的怪兽全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	-- ③：场上的这张卡为对象的效果发动时，丢弃1张手卡才能发动。那个效果无效。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"效果无效"
	e4:SetCategory(CATEGORY_DISABLE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(s.discon)
	e4:SetCost(s.discost)
	e4:SetTarget(s.distg)
	e4:SetOperation(s.disop)
	c:RegisterEffect(e4)
end
-- ①效果（从卡组加入手卡分支）的发动条件：检查这张卡之前是否在卡组
function s.spcon1(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_DECK)
end
-- 过滤函数：检查被破坏的怪兽之前是否由自己控制
function s.cfilter(c,tp)
	return c:IsPreviousControler(tp)
end
-- ①效果（自己怪兽被战斗破坏分支）的发动条件：检查事件组中是否存在此前由自己控制的怪兽
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- ①效果的代价：检查手卡的这张卡是否处于未公开状态（发动时向对方展示）
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:IsPublic() end
end
-- ①效果的发动检查与信息设置：确认自己怪兽区有空位且这张卡可特殊召唤，并设置特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁包含将这张卡特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理：若此卡仍与当前连锁保持联系，则以表侧表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将这张卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的发动条件：检查这张卡是否从手卡或卡组特殊召唤
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonLocation(LOCATION_HAND+LOCATION_DECK)
end
-- ②效果的发动检查与信息设置：确认对方场上有怪兽并设置破坏全部对方怪兽的操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方怪兽区是否存在至少1只怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区全部怪兽组成的卡片组
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 设置当前连锁包含破坏对方场上全部怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ②效果的处理：破坏对方场上全部怪兽，并给自己施加本回合非「青眼」怪兽不能直接攻击的限制
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取对方怪兽区全部怪兽组成的卡片组
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 以效果破坏对方怪兽区的全部怪兽
	Duel.Destroy(sg,REASON_EFFECT)
	-- 这个回合，自己不用「青眼」怪兽不能直接攻击。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己注册持续到回合结束的不能直接攻击限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 限制目标过滤：筛选不属于「青眼」字段的怪兽（使其无法直接攻击）
function s.atktg(e,c)
	return not c:IsSetCard(0xdd)
end
-- ③效果的发动条件：自身未确定战斗破坏、连锁可被无效、且该取对象效果以场上的这张卡为对象
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	-- 检查引发连锁的效果是否可以被无效
	if not Duel.IsChainDisablable(ev) then return false end
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取引发连锁的效果所选择的全部对象卡
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	return tg and tg:IsContains(c)
end
-- ③效果的代价：确认并从手卡丢弃1张卡
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查手卡中是否存在至少1张可以丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 从自己手卡选择1张卡作为代价丢弃
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ③效果的发动检查与信息设置：设置使目标连锁效果无效的操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁包含使该效果无效的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ③效果的处理：使引发此连锁的效果无效
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使编号为ev的连锁效果无效
	Duel.NegateEffect(ev)
end
