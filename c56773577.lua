--ネクロバレーの神殿
-- 效果：
-- ①：只要「守墓」怪兽以及「王家长眠之谷」在场上存在，对方场上的怪兽的攻击力·守备力下降500。
-- ②：自己的场地区域没有卡存在的场合，1回合1次，自己·对方的主要阶段才能发动。从自己的手卡·墓地选1张「王家长眠之谷」发动。
-- ③：这张卡被对方的效果破坏送去墓地的场合才能发动。从卡组选「王家长眠之谷的神殿」以外的1张「王家长眠之谷」魔法·陷阱卡在自己场上盖放。
function c56773577.initial_effect(c)
	-- 永续陷阱卡发动（允许在伤害步骤伤害计算前发动）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 限制发动条件：仅在非伤害步骤或伤害步骤尚未进行伤害计算时可以发动
	e1:SetCondition(aux.dscon)
	c:RegisterEffect(e1)
	-- ①：只要「守墓」怪兽以及「王家长眠之谷」在场上存在，对方场上的怪兽的攻击力·守备力下降500。（e3克隆此效果修改守备力）【脚本缺陷(YGO315)】atkcon作为永续效果Condition运行时仅收到参数(e)，形参tp恒为nil
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCondition(c56773577.atkcon)
	e2:SetValue(-500)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	-- ②：自己的场地区域没有卡存在的场合，1回合1次，自己·对方的主要阶段才能发动。从自己的手卡·墓地选1张「王家长眠之谷」发动。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(56773577,0))
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetCountLimit(1)
	e4:SetCondition(c56773577.accon)
	e4:SetTarget(c56773577.actg)
	e4:SetOperation(c56773577.acop)
	c:RegisterEffect(e4)
	-- ③：这张卡被对方的效果破坏送去墓地的场合才能发动。从卡组选「王家长眠之谷的神殿」以外的1张「王家长眠之谷」魔法·陷阱卡在自己场上盖放。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(56773577,1))
	e5:SetCategory(CATEGORY_SSET)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_TO_GRAVE)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCondition(c56773577.setcon)
	e5:SetTarget(c56773577.settg)
	e5:SetOperation(c56773577.setop)
	c:RegisterEffect(e5)
end
-- 过滤场上的表侧表示「守墓」怪兽
function c56773577.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x2e)
end
-- ①效果适用条件：检查双方场上是否存在表侧「守墓」怪兽且场地为「王家长眠之谷」；【脚本缺陷(YGO315)】ocgcore调用永续效果condition仅传1个参数(e)，形参tp运行时恒为nil，应改为e:GetHandlerPlayer()
function c56773577.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本疑似缺陷(YGO315)】e2为永续效果，ocgcore/effect.cpp仅传入参数(e)，此处读取的tp恒为nil；因双方区域对称且lua_tointeger(nil)得0碰巧未影响结果，建议改用e:GetHandlerPlayer()
	return Duel.IsExistingMatchingCard(c56773577.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
		-- 检查当前生效的场地卡是否为「王家长眠之谷」(47355498)
		and Duel.IsEnvironment(47355498)
end
-- ②效果发动条件：检查当前是否为自己或对方的主要阶段1/2，且自己场地区域没有卡存在
function c56773577.accon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前阶段是否为主要阶段1或主要阶段2
	return (Duel.GetCurrentPhase()==PHASE_MAIN1 or Duel.GetCurrentPhase()==PHASE_MAIN2)
		-- 检查自己的场地区域是否没有任何卡片存在
		and not Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_FZONE,0,1,nil)
end
-- 过滤可发动的「王家长眠之谷」：卡号为47355498且拥有可满足发动条件的效果（忽略场地占用与通常发动位置限制）
function c56773577.filter(c,tp)
	return c:IsCode(47355498) and c:GetActivateEffect() and c:GetActivateEffect():IsActivatable(tp,true,true)
end
-- ②效果发动合法性检查：确认自己的手卡或墓地存在可发动的「王家长眠之谷」
function c56773577.actg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡或墓地是否存在至少1张可发动的「王家长眠之谷」
	if chk==0 then return Duel.IsExistingMatchingCard(c56773577.filter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,tp) end
end
-- ②效果处理：从手卡·墓地选1张不受王谷影响的「王家长眠之谷」移至自己场地区域，手动结算其发动代价并触发场地发动事件(4179255)
function c56773577.acop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要放置到场上的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 让玩家从自己的手卡·墓地选择1张满足过滤且不受「王家长眠之谷」影响的「王家长眠之谷」
	local tc=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c56773577.filter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,tp):GetFirst()
	if tc then
		-- 获取自己场地区域当前的卡片（防御性清理模板，若已有场地则按规则送墓）
		local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
		if fc then
			-- 将自己场地区域原有的场地卡按规则原因送去墓地
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 中断当前效果处理，使旧场地送墓与新场地放置视为不同时处理
			Duel.BreakEffect()
		end
		-- 将选中的「王家长眠之谷」表侧表示移动到自己的场地区域并立刻适用其效果
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		local te=tc:GetActivateEffect()
		te:UseCountLimit(tp,1,true)
		local tep=tc:GetControler()
		local cost=te:GetCost()
		if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
		-- 触发场地魔法发动事件(4179255)，以便相关诱发效果正常响应
		Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
	end
end
-- ③效果发动条件：检查这张卡是否在自己控制下被对方的效果破坏并送去墓地
function c56773577.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsReason(REASON_DESTROY) and c:IsReason(REASON_EFFECT) and c:IsPreviousControler(tp)
end
-- 过滤盖放目标卡：必须是「王家长眠之谷」字段、排除「王家长眠之谷的神殿」自身且能够盖放的魔法·陷阱卡
function c56773577.setfilter(c)
	return c:IsSetCard(0x91) and not c:IsCode(56773577) and c:IsSSetable()
end
-- ③效果发动合法性检查：确认自己卡组存在可盖放的其他「王家长眠之谷」魔法·陷阱卡
function c56773577.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少1张可盖放的其他「王家长眠之谷」魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c56773577.setfilter,tp,LOCATION_DECK,0,1,nil) end
end
-- ③效果处理：让玩家从卡组选择1张自身以外的「王家长眠之谷」魔法·陷阱卡在自己场上盖放
function c56773577.setop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	-- 让玩家从自己卡组选择1张可盖放的其他「王家长眠之谷」魔法·陷阱卡
	local tc=Duel.SelectMatchingCard(tp,c56773577.setfilter,tp,LOCATION_DECK,0,1,1,nil):GetFirst()
	if tc then
		-- 将选中的「王家长眠之谷」魔法·陷阱卡盖放到自己场上
		Duel.SSet(tp,tc)
	end
end
