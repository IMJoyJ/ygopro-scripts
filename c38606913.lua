--方界縁起
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把最多有自己场上的「方界」怪兽数量的方界指示物给对方场上的表侧表示怪兽放置。有方界指示物放置的怪兽不能攻击，效果无效化。
-- ②：把墓地的这张卡除外，以自己场上1只「方界」怪兽为对象才能发动。这个回合，每次那只怪兽战斗破坏有方界指示物放置的怪兽，给与对方那只破坏的怪兽的原本攻击力数值的伤害。
function c38606913.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：把最多有自己场上的「方界」怪兽数量的方界指示物给对方场上的表侧表示怪兽放置。有方界指示物放置的怪兽不能攻击，效果无效化。（注：target/activate 缺少 IsCanAddCounter 校验，且循环强制放满未支持「最多」）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38606913,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,38606913)
	e1:SetTarget(c38606913.target)
	e1:SetOperation(c38606913.activate)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外，以自己场上1只「方界」怪兽为对象才能发动。这个回合，每次那只怪兽战斗破坏有方界指示物放置的怪兽，给与对方那只破坏的怪兽的原本攻击力数值的伤害。（注：damop 中 e2 存在 SetRange 无效及 SetReset 误用 EVENT_PHASE 导致永不重置的严重缺陷，e1 也未设 Reset）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,38606914)
	-- 支付墓地发动代价：将墓地的这张卡表侧除外（aux.bfgcost）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c38606913.damtg)
	e2:SetOperation(c38606913.damop)
	c:RegisterEffect(e2)
end
c38606913.mentioned_counter={
	[0x1038]=true,
}
-- 过滤条件：场上表侧表示的「方界」怪兽（字段 0xe3）
function c38606913.ctfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe3)
end
-- ①效果的目标检查函数：确认自己场上有「方界」怪兽且对方场上有表侧表示怪兽（注：第 35 行缺少 IsCanAddCounter 校验）
function c38606913.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：自己怪兽区是否存在至少 1 只表侧表示的「方界」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c38606913.ctfilter,tp,LOCATION_MZONE,0,1,nil)
		-- [缺陷/YGO319] 仅用 Card.IsFaceup 检查对方怪兽而缺少 IsCanAddCounter(0x1038,1)；即使 0x1038 含 COUNTER_WITHOUT_PERMIT，ocgcore card.cpp:2399 仍会校验 is_player_can_place_counter 与 EFFECT_COUNTER_LIMIT，存在禁放/上限时会导致误发动或放置失败
		and Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
end
-- ①效果的结算函数：按自己场上「方界」怪兽数量循环选择对方表侧怪兽放置方界指示物并附加不能攻击与效果无效（注：第 41 行缺 IsCanAddCounter 且 for 循环强制放满未允许「最多」提前结束）
function c38606913.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 统计自己怪兽区表侧表示的「方界」怪兽数量作为可放置指示物数量 ct
	local ct=Duel.GetMatchingGroupCount(c38606913.ctfilter,tp,LOCATION_MZONE,0,nil)
	if ct==0 then return end
	-- [缺陷/YGO319] 获取对方怪兽组仅筛选 Card.IsFaceup 而未校验 IsCanAddCounter(0x1038,1)，可能选中无法放置指示物的怪兽导致 AddCounter 失败
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	if g:GetCount()==0 then return end
	for i=1,ct do
		-- 向自己客户端发送选择提示：请选择要放置指示物的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_COUNTER)  --"请选择要放置指示物的卡"
		local tc=g:Select(tp,1,1,nil):GetFirst()
		tc:AddCounter(0x1038,1)
		-- 有方界指示物放置的怪兽不能攻击，效果无效化。（为被放置指示物的怪兽注册带数量条件检查的不能攻击效果，随后克隆注册效果无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetCondition(c38606913.condition)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_DISABLE)
		tc:RegisterEffect(e2)
	end
end
-- 持续条件函数：检查当前宿主机怪兽身上的方界指示物数量是否大于 0
function c38606913.condition(e)
	return e:GetHandler():GetCounter(0x1038)>0
end
-- 过滤条件：场上表侧表示的「方界」怪兽
function c38606913.damfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xe3) and c:IsType(TYPE_MONSTER)
end
-- ②效果的目标处理函数：检查并选择自己怪兽区 1 只表侧表示的「方界」怪兽作为对象
function c38606913.damtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c38606913.damfilter(chkc) end
	-- 发动条件检查：自己怪兽区是否存在至少 1 只可成为对象的表侧表示「方界」怪兽
	if chk==0 then return Duel.IsExistingTarget(c38606913.damfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己客户端发送选择提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让 tp 从自己怪兽区选择 1 只表侧表示的「方界」怪兽设为效果对象
	Duel.SelectTarget(tp,c38606913.damfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果的结算函数：为目标怪兽附加辅助监听效果 e1 与战破烧血效果 e2 及持续到回合结束的标记（注：e2 存在 YGO332 与 LUA111/YGO101/YGO102/YGO334 严重缺陷）
function c38606913.damop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果发动时选定的自己场上「方界」怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 每次那只怪兽战斗破坏有方界指示物放置的怪兽（辅助连续效果：监听离场前事件并由 regop 记录指示物数量；注：e1 未设 Reset 会永久残留，且在同归于尽时因 STATUS_BATTLE_DESTROYED 会被 effect.cpp:339 禁用，不符 FAQ 22434）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_LEAVE_FIELD_P)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetTargetRange(0,LOCATION_MZONE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetOperation(c38606913.regop)
		tc:RegisterEffect(e1)
		-- 这个回合，每次那只怪兽战斗破坏有方界指示物放置的怪兽，给与对方那只破坏的怪兽的原本攻击力数值的伤害。（注：e2 第 84 行 SetRange 无效，第 87 行 SetReset 误写 EVENT_PHASE 导致永不重置）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
		-- [缺陷/YGO332] e2 为 EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS 且未设 EFFECT_FLAG_SINGLE_RANGE，ocgcore effect.cpp:341-346 不会检查其 SetRange，此行属于无效冗余配置，应删除
		e2:SetRange(LOCATION_MZONE)
		e2:SetCode(EVENT_BATTLE_DESTROYING)
		e2:SetOperation(c38606913.damop2)
		-- [缺陷/LUA111,YGO101,YGO102,YGO334] 严重错误：RESET_EVENT(0x1000) 与 EVENT_PHASE(0x1000) 位重叠，相加进位成 0x2000(RESET_CARD) 清除了 RESET_EVENT 位，且缺少 RESET_PHASE(0x40000000)；ocgcore effect.cpp:632-655 判定均返回 FALSE 导致 e2 永久残留不重置（仅靠带正确 Reset 的 FlagEffect 屏蔽过期触发），应改为 RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+EVENT_PHASE+PHASE_END)
		e2:SetLabelObject(e1)
		tc:RegisterEffect(e2)
		tc:RegisterFlagEffect(38606913,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
	end
end
-- 离场前辅助操作：读取 eg:GetFirst() 身上的方界指示物数量并存入 Label（注：未遍历全部离场卡且未核对离场对象是否正是战斗目标）
function c38606913.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=eg:GetFirst()
	local ct=c:GetCounter(0x1038)
	e:SetLabel(ct)
end
-- 战破烧血操作：若自身带有标记 38606913 且记录的指示物数量大于 0，按战斗对象原本攻击力给予对方效果伤害
function c38606913.damop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	local ct=e:GetLabelObject():GetLabel()
	if c:GetFlagEffect(38606913)>0 and ct>0 then
		local atk=tc:GetBaseAttack()
		-- 给予对方玩家 1-tp 等于被破坏怪兽原本攻击力数值的效果伤害
		Duel.Damage(1-tp,atk,REASON_EFFECT)
	end
end
