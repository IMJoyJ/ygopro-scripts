--獣累々
-- 效果：
-- ①：把这个回合没有召唤·特殊召唤的场上的怪兽全部变成守备表示。这个回合，自身场上有守备表示怪兽存在的玩家不能用这个回合召唤·特殊召唤的怪兽攻击宣言。
function c19974890.initial_effect(c)
	-- ①：把这个回合没有召唤·特殊召唤的场上的怪兽全部变成守备表示。（陷阱卡自由时点发动，提示时点为对方怪兽表侧上场与结束阶段）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(c19974890.target)
	e1:SetOperation(c19974890.activate)
	c:RegisterEffect(e1)
	if not c19974890.global_check then
		c19974890.global_check=true
		-- 辅助监听逻辑：记录这个回合通常召唤·特殊召唤成功的怪兽，供①中“这个回合没有召唤·特殊召唤的”与“这个回合召唤·特殊召唤的”判定使用
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SUMMON_SUCCESS)
		ge1:SetOperation(c19974890.checkop)
		-- 在决斗中仅注册一次监听通常召唤成功事件的全局不入连锁效果（注册给玩家0即可监听双方）
		Duel.RegisterEffect(ge1,0)
		local ge2=ge1:Clone()
		ge2:SetCode(EVENT_SPSUMMON_SUCCESS)
		-- 在决斗中仅注册一次监听特殊召唤成功事件的全局不入连锁效果（注册给玩家0即可监听双方）
		Duel.RegisterEffect(ge2,0)
	end
end
-- 遍历本次通常召唤·特殊召唤成功的怪兽组，为每只怪兽赋予本回合有效的标识（暂时除外归还后仍保留）
function c19974890.checkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	while tc do
		tc:RegisterFlagEffect(19974890,RESET_EVENT+RESETS_STANDARD-RESET_TEMP_REMOVE+RESET_PHASE+PHASE_END,0,1)
		tc=eg:GetNext()
	end
end
-- 筛选条件：攻击表示、可以被效果改变表示形式，且没有本卡标识（即本回合未召唤·特殊召唤）的怪兽
function c19974890.filter(c)
	return c:IsAttackPos() and c:IsCanChangePosition() and c:GetFlagEffect(19974890)==0
end
-- 效果发动检测与信息登记：确认双方场上存在可被改变表示形式的未召唤·未特召怪兽，并设置表示形式变更操作信息
function c19974890.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查双方怪兽区域是否至少存在1只符合筛选条件的攻击表示怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c19974890.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 获取双方怪兽区域内所有符合筛选条件的怪兽组
	local g=Duel.GetMatchingGroup(c19974890.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 登记本次连锁的操作信息：将改变该怪兽组的表示形式，目标数量为该组怪兽数
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- 效果处理：将符合条件的怪兽全部变为表侧守备表示，并注册本回合内限制攻击宣言的两个场地永续效果（注：atkcon1/atkcon2 存在 YGO315 缺陷）
function c19974890.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时重新获取当前双方怪兽区域内所有符合筛选条件的怪兽组
	local g=Duel.GetMatchingGroup(c19974890.filter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()>0 then
		-- 将筛选出的怪兽组全部变为表侧守备表示
		Duel.ChangePosition(g,POS_FACEUP_DEFENSE)
	end
	-- 这个回合，自身场上有守备表示怪兽存在的玩家不能用这个回合召唤·特殊召唤的怪兽攻击宣言。（注：atkcon1/atkcon2 存在 YGO315 参数缺陷，玩家1发动时双方场地守备判定会错位）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetCondition(c19974890.atkcon1)
	e1:SetTarget(c19974890.atkfilter)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 注册限制发动方本回合用带有本卡标识的怪兽攻击宣言的场地永续效果（无视免疫，回合结束重置）
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCondition(c19974890.atkcon2)
	-- 注册限制对方本回合用带有本卡标识的怪兽攻击宣言的场地永续效果（无视免疫，回合结束重置）
	Duel.RegisterEffect(e2,tp)
end
-- 发动方攻击限制条件；【脚本缺陷(YGO315)】EFFECT_TYPE_FIELD永续效果的condition仅接收1个参数(e)，形参tp恒为nil并被当作玩家0，应改用e:GetHandlerPlayer()等
function c19974890.atkcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷(YGO315)】ocgcore/effect.cpp:125调用永续效果condition时仅传入(e)，此处tp运行时恒为nil并被lua_tointeger转为0，导致玩家1发动时错查玩家0场地而非自身场地，应改用e:GetHandlerPlayer()（或SetLabel保存tp）
	return Duel.IsExistingMatchingCard(Card.IsDefensePos,tp,LOCATION_MZONE,0,1,nil)
end
-- 对方攻击限制条件；【脚本缺陷(YGO315)】EFFECT_TYPE_FIELD永续效果的condition仅接收1个参数(e)，形参tp恒为nil并被当作玩家0，应改用e:GetHandlerPlayer()等
function c19974890.atkcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷(YGO315)】ocgcore/effect.cpp:125调用永续效果condition时仅传入(e)，此处tp运行时恒为nil并被lua_tointeger转为0，导致玩家1发动时错查玩家1自身场地而非对方场地，应改用e:GetHandlerPlayer()（或SetLabel保存tp）
	return Duel.IsExistingMatchingCard(Card.IsDefensePos,tp,0,LOCATION_MZONE,1,nil)
end
-- 攻击宣言限制的目标过滤：仅对带有本卡标识（本回合通常召唤·特殊召唤成功）的怪兽生效
function c19974890.atkfilter(e,c)
	return c:GetFlagEffect(19974890)~=0
end
