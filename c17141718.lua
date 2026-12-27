--花札衛－芒－
-- 效果：
-- ①：自己场上有7星以下的「花札卫」怪兽存在的场合才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己不是「花札卫」怪兽不能召唤·特殊召唤。
-- ②：这张卡召唤·特殊召唤成功的场合才能发动。手卡的「花札卫」怪兽任意数量给对方观看，回到卡组洗切。那之后，自己从卡组抽出回到卡组的数量。
function c17141718.initial_effect(c)
	-- ①：自己场上有7星以下的「花札卫」怪兽存在的场合才能发动。这张卡从手卡特殊召唤。这个效果的发动后，直到回合结束时自己不是「花札卫」怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c17141718.spcon)
	e1:SetTarget(c17141718.sptg)
	e1:SetOperation(c17141718.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤成功的场合才能发动。手卡的「花札卫」怪兽任意数量给对方观看，回到卡组洗切。那之后，自己从卡组抽出回到卡组的数量。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(c17141718.target)
	e2:SetOperation(c17141718.operation)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 过滤函数：判定是否为自己场上表侧表示的7星以下的「花札卫」怪兽
function c17141718.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe6) and c:IsLevelBelow(7)
end
-- 检查①效果发动条件：自己场上有满足 cfilter 条件的怪兽
function c17141718.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检测自己怪兽区是否存在至少1只表侧表示的7星以下「花札卫」怪兽
	return Duel.IsExistingMatchingCard(c17141718.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 检查①效果发动目标：判断自己怪兽区是否有空位且这张卡可特殊召唤，并设置操作信息
function c17141718.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动时自己主要怪兽区是否有至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：特殊召唤这张卡本身（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 执行①效果处理：从手卡特殊召唤自身，并施加本回合只能召唤·特殊召唤「花札卫」怪兽的誓约限制
function c17141718.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡在自己场上表侧表示特殊召唤
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
	-- 这个效果的发动后，直到回合结束时自己不是「花札卫」怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c17141718.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向己方注册直到回合结束时的特殊召唤限制效果 e1
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SUMMON)
	-- 向己方注册直到回合结束时的通常召唤限制效果 e2
	Duel.RegisterEffect(e2,tp)
end
-- 召唤限制过滤函数：禁止召唤·特殊召唤字段不为「花札卫」(0xe6) 的怪兽
function c17141718.splimit(e,c)
	return not c:IsSetCard(0xe6)
end
-- 过滤函数：筛选手卡中可回到卡组且未公开的「花札卫」卡（注意缺少怪兽类型判定，详见第58行诊断）
function c17141718.filter(c)
	-- 【真实边界缺陷 - YGO264】卡文②效果明确限定手卡的「花札卫」怪兽，但非怪兽区（手卡）过滤函数 c17141718.filter 仅检查了 IsSetCard(0xe6) 而缺少 c:IsType(TYPE_MONSTER)。一旦存在或后续扩充「花札卫」魔法·陷阱卡将会被误检并允许返回卡组抽卡。应改为 c:IsSetCard(0xe6) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck() and not c:IsPublic()。
	return c:IsSetCard(0xe6) and c:IsAbleToDeck() and not c:IsPublic()
end
-- 检查②效果发动目标：判断自己能否抽卡且手卡存在符合 filter 的卡，并设定目标玩家与操作信息
function c17141718.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测自己是否可以进行效果抽卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp)
		-- 检测手卡中是否存在至少1张满足 filter 条件的「花札卫」卡
		and Duel.IsExistingMatchingCard(c17141718.filter,tp,LOCATION_HAND,0,1,nil) end
	-- 将当前连锁的对象玩家设置为己方玩家 tp
	Duel.SetTargetPlayer(tp)
	-- 登记操作信息：从自己手卡将至少1张卡返回卡组（CATEGORY_TODECK）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
end
-- 执行②效果处理：选择手卡任意数量「花札卫」怪兽展示并洗回卡组，再抽出相同数量的卡并洗切手卡
function c17141718.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的目标玩家 p
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 提示玩家 p 选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家 p 从手卡中选择1至99张满足 filter 条件的卡
	local g=Duel.SelectMatchingCard(p,c17141718.filter,p,LOCATION_HAND,0,1,99,nil)
	if g:GetCount()>0 then
		-- 将选中的卡向对方玩家展示确认
		Duel.ConfirmCards(1-p,g)
		-- 将选中的卡以效果返回持有者卡组并标记洗切，返回实际回卡组数量 ct。【真实脚本缺陷 - YGO402】发动型效果 e2 的 Operation 调用了 Duel.SendtoDeck，但 e2:SetCategory 仅声明了 CATEGORY_DRAW 而遗漏了 CATEGORY_TODECK（尽管 target 内写了 SetOperationInfo），可能影响基于 Effect Category 的连锁/判定检测。应补为 CATEGORY_TODECK+CATEGORY_DRAW。
		local ct=Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		-- 手动洗切玩家 p 的卡组
		Duel.ShuffleDeck(p)
		-- 中断效果处理，使之后的抽卡视为与回卡组不同时处理
		Duel.BreakEffect()
		-- 让玩家 p 从卡组以效果抽出与回到卡组数量相同的 ct 张卡
		Duel.Draw(p,ct,REASON_EFFECT)
		-- 手动洗切玩家 p 的手卡
		Duel.ShuffleHand(p)
	end
end
