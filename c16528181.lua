--王の棺
-- 效果：
-- 这个卡名的②的效果1回合可以使用最多4次。
-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「荷鲁斯」怪兽不会被不以自身为对象的卡的效果破坏。
-- ②：把1张手卡送去墓地才能发动。从卡组把1只「荷鲁斯」怪兽送去墓地。
-- ③：1回合1次，自己的「荷鲁斯」怪兽和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽送去墓地。
function c16528181.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己场上的「荷鲁斯」怪兽不会被不以自身为对象的卡的效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 【缺陷/错配】e1为EFFECT_TYPE_FIELD效果，却设置了仅对EFFECT_TYPE_SINGLE（或XMATERIAL）生效的EFFECT_FLAG_SINGLE_RANGE；据ocgcore源码effect.cpp第59-68行，EFFECT_TYPE_FIELD完全不会走该标志检查分支，属于无效冗余错配标志，应移除
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_SZONE)
	e1:SetValue(c16528181.efilter)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c16528181.intg)
	c:RegisterEffect(e1)
	-- ②：把1张手卡送去墓地才能发动。从卡组把1只「荷鲁斯」怪兽送去墓地。（注：e2为EFFECT_TYPE_IGNITION起动效果，额外设置的EVENT_FREE_CHAIN代码属冗余写法）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCountLimit(4,16528181)
	e2:SetCost(c16528181.cost)
	e2:SetTarget(c16528181.target)
	e2:SetOperation(c16528181.activate)
	c:RegisterEffect(e2)
	-- ③：1回合1次，自己的「荷鲁斯」怪兽和对方怪兽进行战斗的伤害步骤开始时才能发动。那只对方怪兽送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(16528181,1))
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_START)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c16528181.descon)
	e3:SetTarget(c16528181.destg)
	e3:SetOperation(c16528181.desop)
	c:RegisterEffect(e3)
end
-- 效果①的适用对象筛选：限定为自己场上表侧表示的「荷鲁斯」怪兽
function c16528181.intg(e,c)
	return c:IsFaceup() and c:IsSetCard(0x19d)
end
-- 效果①的不被破坏判定：若引发破坏的效果不是取对象效果，或连锁对象不包含当前怪兽，则免疫该效果破坏
function c16528181.efilter(e,re,rp,c)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return true end
	-- 获取当前正在处理连锁的对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	return not g or not g:IsContains(c)
end
-- 效果②的发动代价：确认除本卡外存在可作为代价送墓的手卡，并丢弃（送墓）1张手卡
function c16528181.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在除本卡外至少1张可作为代价送去墓地的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让控制者从手卡选择1张可作为代价送墓的卡以REASON_COST送去墓地
	Duel.DiscardHand(tp,Card.IsAbleToGraveAsCost,1,1,REASON_COST)
end
-- 效果②的卡组筛选器：判定卡是否为可送去墓地的「荷鲁斯」怪兽
function c16528181.filter(c)
	return c:IsSetCard(0x19d) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- 效果②的目标函数：检查卡组是否存在可送墓的「荷鲁斯」怪兽并登记操作信息
function c16528181.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1只满足条件的「荷鲁斯」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c16528181.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置本次连锁从卡组将1张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- 效果②的处理：从卡组选择1只「荷鲁斯」怪兽以效果原因送去墓地
function c16528181.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示消息：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组选择1只满足条件的「荷鲁斯」怪兽
	local g=Duel.SelectMatchingCard(tp,c16528181.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end
-- 效果③的发动条件：伤害步骤开始时确认自己参与战斗的是表侧「荷鲁斯」怪兽且对方战斗怪兽存在并关联本次战斗
function c16528181.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前战斗中自己操控的怪兽
	local ac=Duel.GetBattleMonster(tp)
	if not (ac and ac:IsFaceup() and ac:IsSetCard(0x19d)) then return false end
	local bc=ac:GetBattleTarget()
	e:SetLabelObject(bc)
	return bc and bc:IsControler(1-tp) and bc:IsRelateToBattle()
end
-- 效果③的目标函数：检查暂存的对方战斗怪兽存在并登记送去墓地的操作信息
function c16528181.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetLabelObject()
	if chk==0 then return bc end
	-- 设置本次连锁将那只对方战斗怪兽送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,bc,1,0,0)
end
-- 效果③的处理：若对方战斗怪兽仍在对方场上且关联本次战斗，将其以效果原因送去墓地
function c16528181.desop(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetLabelObject()
	if bc and bc:IsControler(1-tp) and bc:IsRelateToBattle() then
		-- 将那只对方战斗怪兽以效果原因送去墓地
		Duel.SendtoGrave(bc,REASON_EFFECT)
	end
end
