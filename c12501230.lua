--コンバット・ホイール
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- ①：场上的这张卡1回合只有1次不会被对方的效果破坏。
-- ②：对方战斗阶段1次，丢弃1张手卡才能发动。这张卡的攻击力上升自己场上的其他怪兽的攻击力合计数值的一半。那之后，给这张卡放置1个指示物。这个回合中，对方怪兽不能选择其他怪兽作为攻击对象。
-- ③：有指示物放置的这张卡被战斗破坏的场合发动。自己场上的怪兽全部破坏。
local s,id,o=GetID()
-- 初始化卡片效果：注册苏生限制、同调手续、指示物许可，以及①效果抗破坏、②对方战阶加攻放指示物并限制攻击目标、③离场前记录指示物与战破送墓自场全炸效果
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 定义同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableCounterPermit(0x67)
	-- ①：场上的这张卡1回合只有1次不会被对方的效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.indct)
	c:RegisterEffect(e1)
	-- ②：对方战斗阶段1次，丢弃1张手卡才能发动。这张卡的攻击力上升自己场上的其他怪兽的攻击力合计数值的一半。那之后，给这张卡放置1个指示物。这个回合中，对方怪兽不能选择其他怪兽作为攻击对象。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMING_BATTLE_START+TIMING_DAMAGE_STEP)
	e2:SetCondition(s.ctcon)
	e2:SetCost(s.ctcost)
	e2:SetTarget(s.cttg)
	e2:SetOperation(s.ctop)
	c:RegisterEffect(e2)
	-- ③（辅助记录）：这张卡离开场上前检查自身是否放置有指示物（0x67），并用 SetLabel 记录供战破送墓后的③效果判定
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e0:SetCode(EVENT_LEAVE_FIELD_P)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e0:SetOperation(s.regop)
	c:RegisterEffect(e0)
	-- ③：有指示物放置的这张卡被战斗破坏的场合发动。自己场上的怪兽全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	e3:SetLabelObject(e0)
	c:RegisterEffect(e3)
end
-- 定义①效果的抗破坏计数回调函数：判断本次破坏是否为对方效果导致，是则返回1次免疫次数
function s.indct(e,re,r,rp)
	-- 判断破坏原因含 REASON_EFFECT 且破坏玩家 rp 不等于 e:GetOwnerPlayer()（[防御性建议 / 正常对局非缺陷 / YGO104] 核查 ocgcore：effect::get_owner_player() 对卡上注册的效果返回 owner->current.controler，控制权转移后仍指向当前控制者；EFFECT_INDESTRUCTABLE_COUNT 的 rp 取自 current.reason_player，常规 Duel.Destroy 与自爆 EFFECT_SELF_DESTROY 下 rp 均为 0 或 1；仅当其他脚本显式向 Duel.Destroy 第4参数传入 PLAYER_NONE 或异常未初始化值 UINT8_MAX 时 ~= 才会误判为对方破坏，改为 rp==1-e:GetOwnerPlayer() 更稳妥）
	if r&REASON_EFFECT>0 and e:GetOwnerPlayer()~=rp then
		return 1
	else return 0 end
end
-- 定义②效果的发动条件函数：限定在对方回合战斗阶段（伤害计算前）才能发动
function s.ctcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家不是自己（1-tp）且满足伤害步骤伤害计算前条件（aux.dscon）
	return Duel.GetTurnPlayer()~=tp and aux.dscon(e,tp,eg,ep,ev,re,r,rp)
		-- 确认当前阶段处于战斗阶段开始（PHASE_BATTLE_START）至战斗阶段结束（PHASE_BATTLE）之间
		and (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE)
end
-- 定义②效果的发动代价函数：检查自身能否放置1个指示物（0x67）且手卡存在可丢弃的卡
function s.ctcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanAddCounter(0x67,1)
		-- 继续检查自己手卡中是否存在至少1张可丢弃的卡
		and Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,nil) end
	-- 以代价原因丢弃1张手卡（REASON_COST+REASON_DISCARD）
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 定义②效果的目标函数：检查自己场上其他表侧表示怪兽的攻击力合计是否大于0
function s.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己场上除自身外的表侧表示怪兽攻击力总和大于0
	if chk==0 then return Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,e:GetHandler()):GetSum(Card.GetAttack)>0 end
end
-- 定义②效果的处理函数：上升自身攻击力（其他怪兽合计的一半），BreakEffect 后放置1个指示物，并注册本回合对方只能攻击此卡的全局限制效果
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己怪兽区除自身外的所有表侧表示怪兽组成的卡片组 g
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,c)
	if c:IsFaceup() and c:IsRelateToEffect(e) and #g>0 then
		local atk=g:GetSum(Card.GetAttack)/2
		-- 这张卡的攻击力上升自己场上的其他怪兽的攻击力合计数值的一半（此处已正确包含 +RESET_DISABLE 符合 FAQ 18191；注：ocgcore effect_set_value 会对浮点数执行 (int32_t)lua_tonumber 截断，奇数除以2自动向下取整）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetValue(atk)
		c:RegisterEffect(e1)
		-- 中断当前效果（BreakEffect），使「攻击力上升」与「放置指示物」视为非同时处理
		Duel.BreakEffect()
		if c:IsCanAddCounter(0x67,1) then c:AddCounter(0x67,1) end
	end
	local fid=0
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		fid=c:GetFieldID()
	end
	-- 这个回合中，对方怪兽不能选择其他怪兽作为攻击对象。③：有指示物放置的这张卡被战斗破坏的场合发动。自己场上的怪兽全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_SELECT_BATTLE_TARGET)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetLabel(fid)
	e2:SetValue(s.atlimit)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 向发动玩家 tp 注册全局场地效果 e2，持续至回合结束（RESET_PHASE+PHASE_END）
	Duel.RegisterEffect(e2,tp)
end
-- 定义攻击对象限制函数：若被选目标不是该卡自身或 FieldID 已变更（即离开过场地），则禁止对方选其为攻击对象
function s.atlimit(e,c)
	return c~=e:GetHandler() or e:GetHandler():GetFieldID()~=e:GetLabel()
end
-- 定义离场前持续记录函数：若离开前自身有指示物（0x67），将标签置为1，否则置为0
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetCounter(0x67)>0 then
		e:SetLabel(1)
	else
		e:SetLabel(0)
	end
end
-- 定义③效果的发动条件函数：这张卡因战斗破坏（REASON_BATTLE）送墓且离场前标签记录为1（有指示物）
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return e:GetHandler():IsReason(REASON_BATTLE) and e:GetLabelObject():GetLabel()==1
end
-- 定义③效果的目标函数：必发效果（chk==0 恒返回 true），获取自己怪兽区全部怪兽并登记破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取自己怪兽区全部怪兽组成的卡片组 sg
	local sg=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	-- 设置连锁操作信息：预计破坏自己怪兽区全部怪兽（数量为 #sg）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,#sg,0,0)
end
-- 定义③效果的处理函数：破坏自己场上的全部怪兽
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时重新获取自己怪兽区全部怪兽组成的卡片组 sg
	local sg=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	-- 以效果原因（REASON_EFFECT）破坏自己怪兽区全部怪兽
	Duel.Destroy(sg,REASON_EFFECT)
end
