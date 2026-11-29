--業火の魔神エクゾディア
local s,id,o=GetID()
-- 定义业火之魔神艾克佐迪亚的初始化函数，注册抽到时特招、特招成功时封锁双方发动与己方召特招、以及战斗开始时全炸并烧血的效果
function s.initial_effect(c)
	-- ①：自己回合抽到这张卡时，把这张卡给对手观看才能发动。这张卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_DRAW)
	e1:SetCondition(s.spcon)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己回合这张卡特殊召唤成功的场合才能发动。直到回合结束时，双方不能把这张卡名以外的卡的效果发动，自己不能召唤·特殊召唤怪兽。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.spcon)
	e2:SetOperation(s.naop)
	c:RegisterEffect(e2)
	-- ③：这张卡进行战斗的伤害步骤开始时才能发动。对手场上的怪兽全部破坏，给与对手破坏的怪兽的原本攻击力合计数值的伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_START)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 抽卡特招与特招封锁的发动条件函数：判断当前是否为自己的回合
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为效果控制者tp
	return Duel.GetTurnPlayer()==tp
end
-- 抽卡特招效果e1的代价函数：发动前检查手卡中的这张卡是否未处于公开状态
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsPublic() end
end
-- 抽卡特招效果e1的目标函数头与发动前检查：确认己方怪兽区有空位且这张卡可被特殊召唤
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动前检查己方怪兽区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的操作信息：声明将特殊召唤效果所在卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- 抽卡特招效果e1的效果处理函数：若自身仍与连锁相关，则将其表侧表示特殊召唤到自己场上
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将效果所在卡以表侧表示特殊召唤到己方怪兽区域
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 封锁效果e2的效果处理函数：注册直到回合结束时限制双方效果发动以及限制己方召唤、特殊召唤的全局效果
function s.naop(e,tp,eg,ep,ev,re,r,rp)
	-- 直到回合结束时，双方不能把这张卡名以外的卡的效果发动。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(1,1)
	e1:SetValue(s.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向对局全局注册限制双方效果发动的效果e1
	Duel.RegisterEffect(e1,tp)
	-- 直到回合结束时，自己不能把怪兽特殊召唤。
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetReset(RESET_PHASE+PHASE_END)
	e2:SetTargetRange(1,0)
	-- 向对局全局注册限制己方特殊召唤怪兽的效果e2
	Duel.RegisterEffect(e2,tp)
	-- 直到回合结束时，自己不能把怪兽召唤；以及③效果：这张卡进行战斗的伤害步骤开始时，将对手场上的怪兽全部破坏，并给与对手破坏怪兽原本攻击力合计数值的伤害。
	local e3=Effect.CreateEffect(e:GetHandler())
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_CANNOT_SUMMON)
	e3:SetReset(RESET_PHASE+PHASE_END)
	e3:SetTargetRange(1,0)
	-- 向对局全局注册限制己方通常召唤怪兽的效果e3
	Duel.RegisterEffect(e3,tp)
end
-- 发动限制过滤函数：禁止发动卡片密码不是本卡id的效果
function s.aclimit(e,re,tp)
	local c=re:GetHandler()
	return not c:IsCode(id)
end
-- 伤害计算过滤函数：筛选卡片记载的攻击力非负且满足aux.covcheck校验的怪兽
function s.calfilter(c)
	if c:GetTextAttack()<0 then return false end
	-- 调用aux.covcheck检查怪兽卡的公开/表侧状态是否允许计算其原本攻击力
	return aux.covcheck(c)
end
-- 全炸烧血效果e3的目标函数：检查对手怪兽区存在怪兽，声明破坏对手全部怪兽及可能造成原本攻击力合计值伤害的操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查对手怪兽区域是否至少存在1只怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对手怪兽区域的所有怪兽卡片组sg
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	-- 设置当前连锁的操作信息：声明将破坏对手怪兽区域的全部怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
	local cg=sg:Filter(s.calfilter,nil)
	if cg:GetCount()>0 then
		-- 设置当前连锁的操作信息：声明将给与对手玩家等于可计伤怪兽原本攻击力总和的伤害
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,cg:GetSum(Card.GetTextAttack))
	end
end
-- 全炸烧血效果e3的效果处理函数：破坏对手场上全部怪兽，若成功破坏则计算实际破坏怪兽中可计伤部分的原本攻击力总和并给予对手效果伤害
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对手怪兽区域当前的全部怪兽卡片组sg
	local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
	local cg=sg:Filter(s.calfilter,nil)
	-- 检查对手场上存在怪兽并执行效果破坏，确认实际破坏数量大于0
	if sg:GetCount()>0 and Duel.Destroy(sg,REASON_EFFECT)>0 then
		-- 取实际被破坏的卡片组与可计伤卡片组cg的交集，计算其卡片记载攻击力的总和
		local dam=(Duel.GetOperatedGroup()&cg):GetSum(Card.GetTextAttack)
		if dam~=0 then
			-- 对手玩家受到数值等于dam的效果伤害
			Duel.Damage(1-tp,dam,REASON_EFFECT)
		end
	end
end
