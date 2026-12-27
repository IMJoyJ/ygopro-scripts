--ラヴァルバル・サラマンダー
-- 效果：
-- 调整＋调整以外的炎属性怪兽1只以上
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡同调召唤成功的场合才能发动。自己从卡组抽2张，那之后从手卡把包含炎属性怪兽的2张卡送去墓地。手卡没有炎属性怪兽的场合，手卡全部公开，回到卡组。
-- ②：1回合1次，从自己墓地把1只炎属性怪兽除外才能发动。选最多有自己场上的「熔岩」怪兽数量的对方场上的表侧表示怪兽变成里侧守备表示。
function c67797569.initial_effect(c)
	-- 定义同调召唤手续：调整1只＋调整以外的炎属性怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsAttribute,ATTRIBUTE_FIRE),1)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤成功的场合才能发动。自己从卡组抽2张，那之后从手卡把包含炎属性怪兽的2张卡送去墓地。手卡没有炎属性怪兽的场合，手卡全部公开，回到卡组。（注：脚本e1的SetCategory漏写了CATEGORY_TODECK，详见第58行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(67797569,0))
	e1:SetCategory(CATEGORY_DRAW+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,67797569)
	e1:SetCondition(c67797569.drcon)
	e1:SetTarget(c67797569.drtg)
	e1:SetOperation(c67797569.drop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，从自己墓地把1只炎属性怪兽除外才能发动。选最多有自己场上的「熔岩」怪兽数量的对方场上的表侧表示怪兽变成里侧守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(67797569,1))
	e2:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(c67797569.cost)
	e2:SetTarget(c67797569.settg)
	e2:SetOperation(c67797569.setop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：自身必须是通过同调召唤方式特殊召唤成功的
function c67797569.drcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果的目标函数：chk==0时检查玩家是否可以抽2张卡，并设置目标玩家为自己、目标参数为2以及抽卡操作信息
function c67797569.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查控制者tp当前是否可以抽2张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将当前连锁的目标玩家设为自己（tp）
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的目标参数设为2（抽卡数量）
	Duel.SetTargetParam(2)
	-- 登记本次连锁的操作信息：自己从卡组抽2张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 选卡校验函数：确认选出的2张手卡中至少包含1只炎属性怪兽
function c67797569.tgcheck(g)
	return g:IsExists(Card.IsAttribute,1,nil,ATTRIBUTE_FIRE)
end
-- ①效果的处理函数：先抽2张卡，然后中断效果（BreakEffect），尝试从手卡选择包含炎属性怪兽的2张卡送去墓地；若无法选出则将手卡全部给对方确认并洗回卡组
function c67797569.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中取出目标玩家p与抽卡数量d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家p以效果原因抽d张卡（2张）
	Duel.Draw(p,d,REASON_EFFECT)
	-- 中断当前效果，使抽卡与后续手卡送墓/回卡组视为不同时处理
	Duel.BreakEffect()
	-- 获取控制者tp当前的所有手卡
	local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	-- 向控制者发送选择提示：“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local tg=g:SelectSubGroup(tp,c67797569.tgcheck,false,2,2)
	if tg then
		-- 尝试将选中的2张手卡送去墓地，若实际送墓数量为0则改为洗切手卡
		if Duel.SendtoGrave(tg,REASON_EFFECT)==0 then
			-- 若送墓未成功（如被其他效果替代或限制），洗切玩家p的手卡
			Duel.ShuffleHand(p)
		end
	else
		-- 当无法选出包含炎属性怪兽的2张手卡时，重新获取玩家p的全部手卡
		local sg=Duel.GetFieldGroup(p,LOCATION_HAND,0)
		-- 将玩家p的全部手卡公开给对方（1-p）确认
		Duel.ConfirmCards(1-p,sg)
		-- [真实缺陷(分类漏写)/YGO402] 将玩家p的全部手卡洗回卡组。卡文①明确包含“手卡没有炎属性怪兽的场合，手卡全部公开，回到卡组”的必发条件分支，但e1:SetCategory仅设置了CATEGORY_DRAW+CATEGORY_TOGRAVE，漏写了CATEGORY_TODECK，应补全为CATEGORY_DRAW+CATEGORY_TOGRAVE+CATEGORY_TODECK。
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ②效果的代价过滤函数：炎属性怪兽且可以作为代价除外
function c67797569.refilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- ②效果的发动代价：chk==0时检查自己墓地是否存在满足refilter条件的卡，支付代价时从自己墓地选1只表侧除外
function c67797569.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只满足refilter条件的炎属性怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c67797569.refilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向控制者发送选择提示：“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让控制者从自己墓地选择1只满足refilter条件的炎属性怪兽
	local g=Duel.SelectMatchingCard(tp,c67797569.refilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将选中的怪兽以表侧表示（POS_FACEUP）作为代价除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 计数过滤函数：表侧表示的「熔岩」（0x39）怪兽
function c67797569.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x39)
end
-- 目标过滤函数：表侧表示且可以被变成里侧守备表示的怪兽
function c67797569.posfilter(c)
	return c:IsFaceup() and c:IsCanTurnSet()
end
-- ②效果的目标函数：chk==0时检查自己怪兽区是否有「熔岩」怪兽且对方怪兽区是否有可里侧守备表示的怪兽
function c67797569.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只表侧表示的「熔岩」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c67797569.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查对方怪兽区是否存在至少1只表侧表示且可变里侧的怪兽
		and Duel.IsExistingMatchingCard(c67797569.posfilter,tp,0,LOCATION_MZONE,1,nil) end
end
-- ②效果的处理函数：统计自己场上「熔岩」怪兽数量ct，从对方场上选1至ct只表侧怪兽并提示对象动画后变为里侧守备表示
function c67797569.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 统计自己场上当前表侧表示的「熔岩」怪兽数量ct
	local ct=Duel.GetMatchingGroupCount(c67797569.cfilter,tp,LOCATION_MZONE,0,nil)
	-- 向控制者发送选择提示：“请选择要改变表示形式的怪兽”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让控制者从对方怪兽区选择1到ct只满足posfilter条件的怪兽（不取对象）
	local g=Duel.SelectMatchingCard(tp,c67797569.posfilter,tp,0,LOCATION_MZONE,1,ct,nil)
	if #g>0 then
		-- 显示所选怪兽被选中的提示动画（非取对象选择提示）
		Duel.HintSelection(g)
		-- 将选中的对方怪兽全部变成里侧守备表示
		Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)
	end
end
