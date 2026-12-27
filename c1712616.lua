--騎甲虫空殺舞隊
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。
-- ①：自己场上有「骑甲虫」怪兽存在，对方把怪兽的效果发动时才能发动。那个发动无效并破坏。
-- ②：这张卡在墓地存在，自己场上有攻击力3000以上的昆虫族怪兽存在的场合，自己结束阶段从自己墓地把1只昆虫族怪兽除外才能发动。这张卡在自己场上盖放。
function c1712616.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个。①：自己场上有「骑甲虫」怪兽存在，对方把怪兽的效果发动时才能发动。那个发动无效并破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,1712616)
	e1:SetCondition(c1712616.condition)
	e1:SetTarget(c1712616.target)
	e1:SetOperation(c1712616.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在，自己场上有攻击力3000以上的昆虫族怪兽存在的场合，自己结束阶段从自己墓地把1只昆虫族怪兽除外才能发动。这张卡在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,1712616)
	e2:SetCondition(c1712616.setcon)
	e2:SetCost(c1712616.setcost)
	e2:SetTarget(c1712616.settg)
	e2:SetOperation(c1712616.setop)
	c:RegisterEffect(e2)
end
-- 效果①的场上条件过滤函数：表侧表示的「骑甲虫」怪兽（字段 0x170）
function c1712616.cfilter1(c)
	return c:IsFaceup() and c:IsSetCard(0x170)
end
-- 效果①的发动条件函数：对方发动怪兽效果、该连锁可被无效，且自己怪兽区存在表侧「骑甲虫」怪兽
function c1712616.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查连锁发动玩家是否为对方、发动效果是否为怪兽效果且该连锁可被无效（注：YGO104 属防御性风格建议而非实际 Bug，见说明：ocgcore/processor.cpp:4286 中 EVENT_CHAINING 传入的 rp 仅为发动玩家 0 或 1，不可能为 PLAYER_NONE，故 rp~=tp 与 rp==1-tp 在此等价，但写成 rp==1-tp 更规范）
	return rp~=tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainNegatable(ev)
		-- 检查自己怪兽区是否存在表侧表示的「骑甲虫」怪兽
		and Duel.IsExistingMatchingCard(c1712616.cfilter1,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果①的发动目标函数：设置无效发动操作信息，若对方卡片可破坏且与效果有关联则同时设置破坏操作信息
function c1712616.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁包含“使发动无效”的操作信息（对象为触发连锁的卡组 eg）
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置当前连锁包含“破坏”的操作信息（对象为触发连锁的卡组 eg）
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 效果①的处理函数：使对方怪兽效果的发动无效，若成功且原因卡仍与效果有关联则将其破坏
function c1712616.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁 ev 的发动无效，并确认原卡仍与被无效的连锁效果 re 保持关联
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果原因破坏触发连锁的怪兽卡 eg
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- 效果②的场上条件过滤函数：表侧表示、昆虫族且当前攻击力 3000 以上的怪兽
function c1712616.cfilter2(c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT) and c:IsAttackAbove(3000)
end
-- 效果②的发动条件函数：当前为自己的结束阶段，且自己怪兽区存在攻击力 3000 以上的表侧昆虫族怪兽
function c1712616.setcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家为自己且自己场上存在至少1只表侧、攻击力 3000 以上的昆虫族怪兽
	return Duel.GetTurnPlayer()==tp and Duel.IsExistingMatchingCard(c1712616.cfilter2,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果②的代价过滤函数：墓地里可作为代价除外的昆虫族怪兽
function c1712616.costfilter(c)
	return c:IsRace(RACE_INSECT) and c:IsAbleToRemoveAsCost()
end
-- 效果②的代价支付函数：从自己墓地选择1只昆虫族怪兽表侧除外
function c1712616.setcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只可作为代价除外的昆虫族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c1712616.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向操作玩家发出提示：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只可作为代价除外的昆虫族怪兽
	local g=Duel.SelectMatchingCard(tp,c1712616.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选择的昆虫族怪兽以表侧表示除外作为发动代价
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 效果②的目标函数：检查这张卡能否盖放到魔法与陷阱区，并登记离开墓地的操作信息
function c1712616.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsSSetable() end
	-- 设置当前连锁包含“这张卡离开墓地”的操作信息（用于王家长眠之谷等检测）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,c,1,0,0)
end
-- 效果②的处理函数：若这张卡仍与效果有关联，则将其盖放到自己场上
function c1712616.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认此卡仍与当前效果保持关联后，将其盖放到自己场上
	if c:IsRelateToEffect(e) then Duel.SSet(tp,c) end
end
