--全弾発射
-- 效果：
-- 这张卡发动后，把手卡全部送去墓地。给与对方基本分送去墓地的卡数量×200数值的伤害。
function c70865988.initial_effect(c)
	-- 这张卡发动后，把手卡全部送去墓地。给与对方基本分送去墓地的卡数量×200数值的伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c70865988.target)
	e1:SetOperation(c70865988.activate)
	c:RegisterEffect(e1)
end
-- 效果e1的发动条件与对象设置函数：检查自己手卡是否至少有1张，并设置对方为效果伤害对象玩家及预估伤害信息（注意：第17行计算预估伤害误用了1-tp的手卡数）
function c70865988.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件：检查自己（tp）的手卡数量是否大于0
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 end
	-- 将连锁的对象玩家设置为对方（1-tp）
	Duel.SetTargetPlayer(1-tp)
	-- [真实缺陷] 计算预估伤害时误将统计玩家写成对方（1-tp），与卡文及第15/22行操作自己手卡不符；虽实际伤害在activate中按送墓数重算，但会影响SetTargetParam与SetOperationInfo的预估值（应改为tp）
	local dam=Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)*200
	-- 将连锁的对象参数设置为计算出的预估伤害值dam
	Duel.SetTargetParam(dam)
	-- 设置操作信息：预计给与对方（1-tp）dam点效果伤害（未同时声明CATEGORY_TOGRAVE的操作信息）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,dam)
end
-- 效果e1的处理函数：获取自己全部手卡并送去墓地，按实际进入墓地的卡数量×200给与对象玩家效果伤害
function c70865988.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己（tp）当前全部手卡组成卡片组g
	local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	-- [真实缺陷/YGO402] 将自己手卡以效果送去墓地并判断是否有卡被操作；但效果e1的SetCategory仅写了CATEGORY_DAMAGE，漏标了CATEGORY_TOGRAVE（target中也未设置CATEGORY_TOGRAVE的SetOperationInfo），可能导致依赖分类检测的连锁/AI无法识别本卡含送去墓地效果。正确做法是在SetCategory中补上CATEGORY_TOGRAVE+CATEGORY_DAMAGE
	if Duel.SendtoGrave(g,REASON_EFFECT)>0 then
		-- 获取上一次Duel.SendtoGrave实际操作的卡片组og
		local og=Duel.GetOperatedGroup()
		local dam=og:FilterCount(Card.IsLocation,nil,LOCATION_GRAVE)*200
		-- 从当前连锁信息中读取发动时设置的对象玩家p（对方）
		local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
		-- 以效果伤害原因对玩家p造成dam（实际送去墓地的卡数量×200）点伤害
		Duel.Damage(p,dam,REASON_EFFECT)
	end
end
