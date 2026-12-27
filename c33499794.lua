--ネムレリア・レペッテ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己场上有其他的「妮穆蕾莉娅」卡存在的场合，可以把「梦见之妮穆蕾莉娅」以外的额外卡组的卡的以下数量里侧除外，那个效果发动。
-- ●1张：从自己墓地把1张「妮穆蕾莉娅」卡加入手卡。
-- ●2张：这个回合，自己受到的全部伤害变成一半。
-- ●3张：自己场上1只兽族·10星怪兽送去墓地，对方场上的全部表侧表示怪兽的效果直到回合结束时无效。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续陷阱的发动效果 e1，以及共用“1回合1次”次数限制的3个自由时点二速效果 e2（除外1张回收）、e3（除外2张伤害减半）、e4（除外3张送墓并无效）
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己场上有其他的「妮穆蕾莉娅」卡存在的场合，可以把「梦见之妮穆蕾莉娅」以外的额外卡组的卡的以下数量里侧除外，那个效果发动。●1张：从自己墓地把1张「妮穆蕾莉娅」卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"1张：从自己墓地把1张「妮穆蕾莉娅」卡加入手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.effcon)
	e2:SetCost(s.effcost)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	e2:SetLabel(1)
	c:RegisterEffect(e2)
	-- ●2张：这个回合，自己受到的全部伤害变成一半。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"2张：这个回合，自己受到的全部伤害变成一半"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMING_END_PHASE)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.effcon)
	e3:SetCost(s.effcost)
	e3:SetOperation(s.changeop)
	e3:SetLabel(2)
	c:RegisterEffect(e3)
	-- ●3张：自己场上1只兽族·10星怪兽送去墓地，对方场上的全部表侧表示怪兽的效果直到回合结束时无效。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"3张：对方场上的全部表侧表示怪兽的效果无效"
	e4:SetCategory(CATEGORY_TOGRAVE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id)
	e4:SetCondition(s.effcon)
	e4:SetCost(s.effcost)
	e4:SetTarget(s.tgtg)
	e4:SetOperation(s.tgop)
	e4:SetLabel(3)
	c:RegisterEffect(e4)
end
-- 发动条件过滤函数：筛选表侧表示的「妮穆蕾莉娅」卡
function s.cfilter(c)
	return c:IsSetCard(0x191) and c:IsFaceup()
end
-- ①效果的发动条件函数：检查自己场上是否存在除这张卡以外的表侧表示「妮穆蕾莉娅」卡
function s.effcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上除本卡外是否存在至少1张表侧表示的「妮穆蕾莉娅」卡
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,e:GetHandler())
end
-- Cost 过滤函数：筛选额外卡组中非「梦见之妮穆蕾莉娅」且可作为代价除外的卡。【真实缺陷：IsAbleToRemoveAsCost 未传入 POS_FACEDOWN】
function s.rmfilter(c)
	-- 筛选可作为代价除外且卡名不是「梦见之妮穆蕾莉娅」（70155677）的卡。【真实脚本缺陷 / YGO319：ocgcore 的 card_is_able_to_remove_as_cost 未传第 2 参数时默认按 POS_FACEUP 校验，而 s.effcost 第 70 行实际执行的是里侧除外 Duel.Remove(g,POS_FACEDOWN,REASON_COST)；在 card::is_removeable_as_cost 中，里侧除外还会额外校验禁止里侧除外及重定向限制（redirchk && (pos & POS_FACEDOWN) 返回 false）。此处校验与实际 Cost 执行不一致，应改为 c:IsAbleToRemoveAsCost(POS_FACEDOWN)】
	return c:IsAbleToRemoveAsCost() and not c:IsCode(70155677)
end
-- ①效果的代价函数：根据效果标签 ct（1/2/3），检查并从额外卡组选择 ct 张满足 rmfilter 的卡里侧表示除外
function s.effcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=e:GetLabel()
	-- 检查自己额外卡组是否存在至少 ct 张满足 rmfilter 的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.rmfilter,tp,LOCATION_EXTRA,0,ct,nil) end
	-- 向控制者提示“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己额外卡组选择恰好 ct 张满足 rmfilter 的卡
	local g=Duel.SelectMatchingCard(tp,s.rmfilter,tp,LOCATION_EXTRA,0,ct,ct,nil)
	-- 将选中的卡以代价原因里侧表示除外
	Duel.Remove(g,POS_FACEDOWN,REASON_COST)
end
-- 1张选项的回收过滤函数：筛选墓地中可加入手卡的「妮穆蕾莉娅」卡
function s.thfilter(c)
	return c:IsSetCard(0x191) and c:IsAbleToHand()
end
-- 1张选项的发动检测函数：检查自己墓地是否存在可加入手卡的「妮穆蕾莉娅」卡并设置操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1张满足 thfilter 的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 设置操作信息：预定从自己墓地将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- 1张选项的效果处理函数：从自己墓地选1张「妮穆蕾莉娅」卡加入手卡并向对方展示确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者提示“请选择要加入手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张满足 thfilter 的卡
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	if #g>0 then
		-- 将选中的卡以效果加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方展示确认加入手卡的卡 g
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 2张选项的效果处理函数：注册一个持续至回合结束的场地效果，使自己受到的全部伤害减半
function s.changeop(e,tp,eg,ep,ev,re,r,rp)
	-- ●2张：这个回合，自己受到的全部伤害变成一半。●3张：自己场上1只兽族·10星怪兽送去墓地，对方场上的全部表侧表示怪兽的效果直到回合结束时无效。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CHANGE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(s.damval)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将伤害减半效果注册给玩家 tp（自己）
	Duel.RegisterEffect(e1,tp)
end
-- 伤害变更值函数：将受到的伤害值减半并向下取整
function s.damval(e,re,val,r,rp,rc)
	return math.floor(val/2)
end
-- 3张选项的送墓过滤函数：筛选自己场上可送去墓地的兽族·10星怪兽
function s.tgfilter(c)
	return c:IsRace(RACE_BEAST) and c:IsLevel(10) and c:IsAbleToGrave()
end
-- 3张选项的发动检测函数：检查自己场上是否有兽族·10星可送墓怪兽且对方场上是否有可被无效的表侧表示效果怪兽
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只满足 tgfilter 的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 并且检查对方怪兽区是否存在至少1只表侧表示且未被无效的效果怪兽
		and Duel.IsExistingMatchingCard(aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 设置操作信息：预定从自己怪兽区将1只怪兽送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_MZONE)
end
-- 3张选项的效果处理函数：将自己场上1只兽族·10星怪兽送去墓地，若成功进入墓地则使对方场上当前全部表侧表示效果怪兽的效果直到回合结束时无效
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 向控制者提示“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己怪兽区选择1只满足 tgfilter 的怪兽
	local tc=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil):GetFirst()
	-- 若选中怪兽并成功以效果送去墓地且确实进入墓地，则继续执行无效化处理
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_GRAVE) then
		-- 获取对方怪兽区全部表侧表示且未被无效的效果怪兽
		local dg=Duel.GetMatchingGroup(aux.NegateEffectMonsterFilter,tp,0,LOCATION_MZONE,nil)
		local dc=dg:GetFirst()
		while dc do
			-- 使与怪兽 dc 相关的已发动连锁效果无效化（变成里侧表示时重置）
			Duel.NegateRelatedChain(dc,RESET_TURN_SET)
			-- 为对方每只表侧表示效果怪兽附加持续至回合结束或离场/变里侧的 EFFECT_DISABLE（无效持续/永续等效果）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			dc:RegisterEffect(e1)
			-- 为对方每只表侧表示效果怪兽附加持续至回合结束或离场/变里侧的 EFFECT_DISABLE_EFFECT（无效发动的效果）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			dc:RegisterEffect(e2)
			dc=dg:GetNext()
		end
	end
end
