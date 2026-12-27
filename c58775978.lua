--悪夢の鉄檻
-- 效果：
-- 这张卡发动后继续留在场上，用对方回合计算的2回合后的对方结束阶段破坏。
-- ①：只要这张卡在魔法与陷阱区域存在，怪兽不能攻击。
function c58775978.initial_effect(c)
	-- 这张卡发动后继续留在场上，用对方回合计算的2回合后的对方结束阶段破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c58775978.target)
	e1:SetOperation(c58775978.activate)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，怪兽不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetCondition(c58775978.atkcon)
	c:RegisterEffect(e2)
	-- 这张卡发动后继续留在场上【脚本缺陷】e3缺少EFFECT_FLAG_CANNOT_DISABLE，被无效化时会被引擎错误自动送墓
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	-- 【脚本缺陷/YGO368】留场效果e3(EFFECT_REMAIN_FIELD)缺少EFFECT_FLAG_CANNOT_DISABLE；经核实ocgcore源码(processor.cpp:4275-4277)，通常魔法发动时若!phandler->is_affected_by_effect(EFFECT_REMAIN_FIELD)会标记STATUS_LEAVE_CONFIRMED并在连锁处理后自动送墓，因此被无效化时无法按官方裁定留在场上；应在e3上补上e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EFFECT_REMAIN_FIELD)
	c:RegisterEffect(e3)
end
-- 魔法卡发动时的target函数：注册对方结束阶段计数的自毁连续效果与标记，使这张卡在2个对方回合后破坏
function c58775978.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 用对方回合计算的2回合后的对方结束阶段破坏
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(c58775978.descon)
	e1:SetOperation(c58775978.desop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN,2)
	e:GetHandler():RegisterEffect(e1)
	e:GetHandler():RegisterFlagEffect(1082946,RESET_PHASE+PHASE_END+RESET_OPPO_TURN,0,2)
	c58775978[e:GetHandler()]=e1
end
-- 魔法卡发动时的处理函数：将自身回合计数器初始化为0
function c58775978.activate(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():SetTurnCounter(0)
end
-- 自毁计数效果的条件函数：限制为对方回合
function c58775978.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方
	return tp~=Duel.GetTurnPlayer()
end
-- 自毁计数效果的处理函数：每到对方结束阶段计数器加1，达到2时以规则破坏自身并清除标记
function c58775978.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetTurnCounter()
	ct=ct+1
	c:SetTurnCounter(ct)
	if ct==2 then
		-- 以规则原因破坏这张卡（无视抗性与代破）
		Duel.Destroy(c,REASON_RULE)
		c:ResetFlagEffect(1082946)
	end
end
-- 攻击封锁效果的适用条件函数：仅在自身作为魔法卡在魔陷区存在时生效（排除被装备或变成怪兽等情况）
function c58775978.atkcon(e)
	return e:GetHandler():GetType()==TYPE_SPELL
end
