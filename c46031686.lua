--ダメージ・ポラリライザー
-- 效果：
-- 给与伤害的效果发动时才能发动。那个发动和效果无效，双方玩家抽1张卡。
function c46031686.initial_effect(c)
	-- ①：给与自己或对方伤害的怪兽的效果·魔法·陷阱卡发动时才能发动。那个发动无效，双方抽1张。（真实缺陷：activate 函数丢弃了 Duel.NegateActivation(ev) 的返回值，详见第24行）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c46031686.condition)
	e1:SetTarget(c46031686.target)
	e1:SetOperation(c46031686.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查当前连锁是否包含伤害效果操作信息、是否为怪兽效果或魔法·陷阱卡的发动，以及该发动能否被无效
function c46031686.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁 ev 中是否包含 CATEGORY_DAMAGE（给与伤害）的操作信息
	local ex=Duel.GetOperationInfo(ev,CATEGORY_DAMAGE)
	-- 要求连锁包含伤害操作信息，且为怪兽效果或魔陷发动，同时该连锁的发动可以被无效
	return ex and (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE)) and Duel.IsChainNegatable(ev)
end
-- 目标函数：检查双方是否均能抽1张卡，并登记无效发动与双方抽卡的操作信息
function c46031686.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己和对方都能从卡组抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsPlayerCanDraw(1-tp,1) end
	-- 设置操作信息：预计无效连锁对象 eg 的发动（1张）
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	-- 设置操作信息：预计让双方玩家（PLAYER_ALL）各抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,1)
end
-- 效果处理函数：尝试无效连锁发动，随后让双方各抽1张卡（真实缺陷：未判断 NegateActivation 返回值，详见第24行）
function c46031686.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / YGO310】Duel.NegateActivation(ev) 的返回值被丢弃，后续双方抽卡无条件执行。按 OCG 规则「那个发动无效，双方抽1张」，若发动未能被无效（如目标不受影响等导致返回 false），则后续双方抽卡不应处理。应改为：if Duel.NegateActivation(ev) then Duel.Draw(tp,1,REASON_EFFECT) Duel.Draw(1-tp,1,REASON_EFFECT) end
	Duel.NegateActivation(ev)
	-- 让己方玩家以效果抽1张卡（受第24行缺陷影响，即使发动无效失败也会错误执行）
	Duel.Draw(tp,1,REASON_EFFECT)
	-- 让对方玩家以效果抽1张卡（受第24行缺陷影响，即使发动无效失败也会错误执行）
	Duel.Draw(1-tp,1,REASON_EFFECT)
end
