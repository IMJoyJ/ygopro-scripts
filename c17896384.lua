--魔法族の結界
-- 效果：
-- ①：每次场上的表侧表示的魔法师族怪兽被破坏给这张卡放置1个魔力指示物（最多4个）。
-- ②：把有魔力指示物放置的这张卡和自己场上1只表侧表示的魔法师族怪兽送去墓地才能发动。自己从卡组抽出这张卡放置的魔力指示物的数量。
function c17896384.initial_effect(c)
	c:EnableCounterPermit(0x1)
	c:SetCounterLimit(0x1,4)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：每次场上的表侧表示的魔法师族怪兽被破坏给这张卡放置1个魔力指示物（最多4个）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCondition(c17896384.ctcon)
	e2:SetOperation(c17896384.ctop)
	c:RegisterEffect(e2)
	-- ②：把有魔力指示物放置的这张卡和自己场上1只表侧表示的魔法师族怪兽送去墓地才能发动。自己从卡组抽出这张卡放置的魔力指示物的数量。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(17896384,0))  --"抽卡"
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(c17896384.drcost)
	e3:SetTarget(c17896384.drtg)
	e3:SetOperation(c17896384.drop)
	c:RegisterEffect(e3)
end
c17896384.mentioned_counter={
	[0x1]=true,
}
-- 过滤器：判断卡片在离开前是否位于怪兽区、为表侧表示且原本在场上的种族包含魔法师族。
function c17896384.ctfilter(c)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP) and bit.band(c:GetPreviousRaceOnField(),RACE_SPELLCASTER)~=0
end
-- 检查②（脚本e2）触发条件：被破坏的卡组 eg 中是否存在至少1张满足 ctfilter 条件的魔法师族怪兽。
function c17896384.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c17896384.ctfilter,1,nil)
end
-- 不入连锁的处理：给这张卡自身放置1个魔力指示物（计数器类型 0x1）。
function c17896384.ctop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():AddCounter(0x1,1)
end
-- 过滤器：筛选自己场上表侧表示、魔法师族且可以作为代价送去墓地的怪兽。
function c17896384.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_SPELLCASTER) and c:IsAbleToGraveAsCost()
end
-- ②效果的发动代价检查与支付：检查自身与自己场上1只表侧表示魔法师族怪兽能否送去墓地，支付前记录自身魔力指示物数量到 Label 并一同送去墓地。
function c17896384.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost()
		-- 检查自己怪兽区是否存在至少1只满足 cfilter 条件的表侧表示魔法师族怪兽。
		and Duel.IsExistingMatchingCard(c17896384.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	e:SetLabel(e:GetHandler():GetCounter(0x1))
	-- 向自己玩家发送选择要送去墓地的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己怪兽区选择1只满足 cfilter 条件的魔法师族怪兽。
	local g=Duel.SelectMatchingCard(tp,c17896384.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	g:AddCard(e:GetHandler())
	-- 将选中的怪兽和这张卡自身作为代价（REASON_COST）送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果的发动检查与操作信息设置：检查自身是否至少有1个魔力指示物，并设置抽卡对象玩家、数量参数与抽卡操作信息。（脚本缺陷：chk==0 分支缺少 Duel.IsPlayerCanDraw(tp, e:GetHandler():GetCounter(0x1)) 检查。）
function c17896384.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetCounter(0x1)>0 end
	-- 将当前连锁的对象玩家设置为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为代价支付前记录的魔力指示物数量（e:GetLabel()）。
	Duel.SetTargetParam(e:GetLabel())
	-- 声明当前连锁包含由自己（tp）抽出 e:GetLabel() 张卡的操作信息（CATEGORY_DRAW）。（确认真实脚本缺陷/YGO360：drtg 的 chk==0 仅检查魔力指示物数量>0，缺少 Duel.IsPlayerCanDraw 检查，当卡组剩余数量不足或处于不能抽卡状态时可能导致非法空发。）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,e:GetLabel())
end
-- ②效果处理：读取连锁中记录的对象玩家与抽卡数量，让玩家从卡组抽出对应数量的卡。
function c17896384.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家 p 与抽卡数量参数 d。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 以效果原因从卡组抽出 d 张卡。
	Duel.Draw(p,d,REASON_EFFECT)
end
