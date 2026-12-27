--エレキー
-- 效果：
-- 自己场上表侧表示存在的名字带有「电气」的怪兽在这个回合可以直接攻击对方玩家。
function c53193261.initial_effect(c)
	-- 效果：自己场上表侧表示存在的名字带有「电气」的怪兽在这个回合可以直接攻击对方玩家。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c53193261.target)
	e1:SetOperation(c53193261.activate)
	-- 真实缺陷（YGO400）：本卡仅施加本回合可直接攻击这一战阶相关临时效果，但注册 e1 时未设置 SetCondition(aux.bpcon) 且 target 未检查 Duel.IsAbleToEnterBP()；按 OCG 规则在无法进入战斗阶段的回合（先攻第1回合、跳过战阶）及主要阶段2/结束阶段不应允许空发，建议补充 aux.bpcon 或 Duel.IsAbleToEnterBP()。（注：官网 cid=9345 补充信息未单列战阶条目，此为通用战阶效果发动限制裁定）
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示且卡名带有「电气」(0xe)的怪兽
function c53193261.filter(c)
	return c:IsFaceup() and c:IsSetCard(0xe)
end
-- 发动检测函数：确认自己场上存在可适用直接攻击效果的表侧表示「电气」怪兽（注：缺 Duel.IsAbleToEnterBP() 检测，见第10行诊断）
function c53193261.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只表侧表示的「电气」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c53193261.filter,tp,LOCATION_MZONE,0,1,nil) end
end
-- 效果处理函数：获取处理时自己场上所有表侧表示「电气」怪兽，逐一赋予本回合直接攻击效果（符合官方补充信息：仅适用效果处理时在场的怪兽）
function c53193261.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区当前所有表侧表示「电气」怪兽的卡片组
	local g=Duel.GetMatchingGroup(c53193261.filter,tp,LOCATION_MZONE,0,nil)
	local tc=g:GetFirst()
	while tc do
		-- 自己场上表侧表示存在的名字带有「电气」的怪兽在这个回合可以直接攻击对方玩家。（逐只注册持续至回合结束或离场/变里侧的直接攻击效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
end
