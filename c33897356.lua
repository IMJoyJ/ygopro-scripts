--シューティングコード・トーカー
-- 效果：
-- 电子界族怪兽2只以上
-- ①：自己战斗阶段开始时才能发动。这次战斗阶段中，这张卡可以向对方怪兽作出最多有这张卡所连接区的怪兽数量＋1次的攻击。这个回合，对方场上的怪兽只有1只的场合，和那只怪兽进行战斗的这张卡的攻击力只在那次伤害计算时下降400。
-- ②：自己·对方的战斗阶段结束时才能发动。自己从卡组抽出这个回合这张卡战斗破坏的怪兽的数量。
function c33897356.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加连接召唤手续：需要2只以上电子界族怪兽作为连接素材
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkRace,RACE_CYBERSE),2)
	-- ①：自己战斗阶段开始时才能发动。这次战斗阶段中，这张卡可以向对方怪兽作出最多有这张卡所连接区的怪兽数量＋1次的攻击。这个回合，对方场上的怪兽只有1只的场合，和那只怪兽进行战斗的这张卡的攻击力只在那次伤害计算时下降400。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33897356,0))
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c33897356.condition)
	e1:SetTarget(c33897356.target)
	e1:SetOperation(c33897356.operation)
	c:RegisterEffect(e1)
	-- 记录这个回合这张卡战斗破坏的怪兽数量的持续辅助效果（为②效果服务）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetOperation(c33897356.regop)
	c:RegisterEffect(e2)
	-- ②：自己·对方的战斗阶段结束时才能发动。自己从卡组抽出这个回合这张卡战斗破坏的怪兽的数量。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(c33897356.drtg)
	e3:SetOperation(c33897356.drop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件：检查当前是否是自己回合
function c33897356.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为效果控制者tp
	return Duel.GetTurnPlayer()==tp
end
-- ①效果发动条件检查：要求这张卡所连接区至少存在1只怪兽（符合官方补足信息）
function c33897356.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetLinkedGroupCount()>0 end
end
-- ①效果处理函数：若自身仍与效果保持联系，为自身分别注册直到战斗阶段结束的多段攻击效果e1（存在真实缺陷：缺少EFFECT_FLAG_CANNOT_DISABLE）与直到回合结束的伤害计算时降攻效果e2
function c33897356.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这次战斗阶段中，这张卡可以向对方怪兽作出最多有这张卡所连接区的怪兽数量＋1次的攻击。（真实缺陷：e1缺少EFFECT_FLAG_CANNOT_DISABLE；据官方FAQ 10325，本效果适用后即使受到技能抽取等无效也依然保持适用，而ocgcore会因owner==handler且无防无效标志令e1失效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
		e1:SetValue(e:GetHandler():GetLinkedGroupCount())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		c:RegisterEffect(e1)
		-- 这个回合，对方场上的怪兽只有1只的场合，和那只怪兽进行战斗的这张卡的攻击力只在那次伤害计算时下降400。（据官方FAQ 10325，此效果在伤害计算时自身效果无效的情况下不适用，当前不加RESET_DISABLE且不加防无效标志的写法恰当）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e2:SetRange(LOCATION_MZONE)
		e2:SetCondition(c33897356.atkcon)
		e2:SetValue(-400)
		-- 【误报/不适用 YGO401】此处不应盲目补充RESET_DISABLE；据官方FAQ 10325，本效果为回合内每次伤害计算时判定的不入连锁下降400效果，官方明文说明「在该次伤害计算时自身效果处于无效状态的场合不适用」，并非FAQ 18191那类已结算的持续攻守数值变更。若加上RESET_DISABLE，在两次战斗之间临时被无效后解除（如技抽离场），反而会导致后续未无效的伤害计算错误失去降攻效果（真正与FAQ 10325冲突的缺陷在于上方e1的EFFECT_EXTRA_ATTACK_MONSTER缺少EFFECT_FLAG_CANNOT_DISABLE）
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
-- e2降攻效果的生效条件：仅在伤害计算时、对方怪兽区恰有1只怪兽且该怪兽正是与自身战斗的对象时返回true
function c33897356.atkcon(e)
	-- 判定当前是否处于伤害计算时（PHASE_DAMAGE_CAL）
	if Duel.GetCurrentPhase()~=PHASE_DAMAGE_CAL then return false end
	local tp=e:GetHandlerPlayer()
	-- 获取对方怪兽区的全部怪兽卡片组
	local g=Duel.GetFieldGroup(tp,0,LOCATION_MZONE)
	if #g~=1 then return false end
	local c=e:GetHandler()
	local bc=g:GetFirst()
	-- 判断是否为这张卡攻击对方那唯一怪兽，或对方那唯一怪兽攻击这张卡
	return (c==Duel.GetAttacker() and bc==Duel.GetAttackTarget()) or (bc==Duel.GetAttacker() and c==Duel.GetAttackTarget())
end
-- 战斗破坏记录函数：自身仍与战斗相关时，在自身注册或累加标识效果33897356的Label值（直到回合结束或离场/里侧重置）
function c33897356.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToBattle() then return end
	local ct=c:GetFlagEffectLabel(33897356)
	if ct then
		c:SetFlagEffectLabel(33897356,ct+1)
	else
		c:RegisterFlagEffect(33897356,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,1)
	end
end
-- ②效果发动条件与操作信息设置：检查存在本回合战斗破坏记录ct且玩家tp能够抽ct张卡，并设置抽卡操作信息
function c33897356.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=e:GetHandler():GetFlagEffectLabel(33897356)
	-- 判定能否发动：要求存在战斗破坏记录ct且tp能以效果抽ct张卡
	if chk==0 then return ct and Duel.IsPlayerCanDraw(tp,ct) end
	-- 设置当前连锁的抽卡操作信息，预计由tp抽ct张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,ct)
end
-- ②效果处理函数：读取自身标识效果记录的战破数量ct并执行抽卡（小缺陷：未判空ct，若发动后处理前自身离场/里侧导致标识重置，ct为nil会传给Duel.Draw抽0张）
function c33897356.drop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetHandler():GetFlagEffectLabel(33897356)
	-- 让玩家tp以效果原因抽ct张卡（注：ct为nil时Lua C API按0处理）
	Duel.Draw(tp,ct,REASON_EFFECT)
end
