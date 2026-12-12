--暗黒の太陽神－ラーの翼神竜
-- 效果：
-- 「拉之翼神龙」＋「太阳神」怪兽×3
-- ①：场上的这张卡不受其他卡的效果影响。
-- ②：1回合1次，自己·对方的主要阶段，从手卡把「太阳神」卡任意数量丢弃，指定那个数量的使用中的对方的主要怪兽区域才能发动。对方必须把那些区域的怪兽送去墓地。
-- ③：这张卡进行战斗的攻击宣言时，把基本分支付到变成1基本分才能发动。这张卡的攻击力·守备力上升支付的数值以及自己墓地的「太阳神」怪兽的攻击力的合计数值。
local s,id,o=GetID()
-- 初始化卡片效果：设置融合召唤手续及苏生限制，并注册①效果（全抗性）、②效果（丢弃手卡「太阳神」卡令对方将对应主要怪兽区怪兽送去墓地）和③效果（攻击宣言时支付LP至1以提升自身攻守）。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：指定融合素材为「拉之翼神龙」1只加上「太阳神」怪兽3只（可使用融合素材替代卡）。
	aux.AddFusionProcCodeFun(c,10000010,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1ef),3,true,true)
	-- ①：场上的这张卡不受其他卡的效果影响。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	-- ②：1回合1次，自己·对方的主要阶段，从手卡把「太阳神」卡任意数量丢弃，指定那个数量的使用中的对方的主要怪兽区域才能发动。对方必须把那些区域的怪兽送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"送去墓地"
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e2:SetCondition(s.tgcon)
	e2:SetCost(s.tgcost)
	e2:SetTarget(s.tgtg)
	e2:SetOperation(s.tgop)
	c:RegisterEffect(e2)
	-- ③：这张卡进行战斗的攻击宣言时，把基本分支付到变成1基本分才能发动。这张卡的攻击力·守备力上升支付的数值以及自己墓地的「太阳神」怪兽的攻击力的合计数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"攻击力上升"
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_ATTACK_ANNOUNCE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.atkcon)
	e3:SetCost(s.atkcost)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
end
-- 免疫效果过滤函数：判断触发效果的持有者不是这张卡自身（即不受其他卡的效果影响）。
function s.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end
-- ②效果的发动条件判断函数：检查当前是否处于自己或对方的主要阶段。
function s.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于主要阶段（自己·对方的主要阶段皆可）。
	return Duel.IsMainPhase()
end
-- 代价过滤函数：筛选手卡中可以丢弃的「太阳神」卡。
function s.cfilter(c)
	return c:IsSetCard(0x1ef) and c:IsDiscardable()
end
-- 怪兽筛选函数：检查对方主要怪兽区（序号小于5）中是否存在可送去墓地的怪兽。
function s.tgfilter(c)
	return c:GetSequence()<5 and c:IsAbleToGrave()
end
-- ②效果的发动代价函数入口：在发动检查时确认对方主要怪兽区有可送墓怪兽，且自己手卡有可丢弃的「太阳神」卡。
function s.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在检查阶段（chk==0），确认对方主要怪兽区存在至少1只（除自身外）可送去墓地的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tgfilter,tp,0,LOCATION_MZONE,1,e:GetHandler())
		-- 在检查阶段（chk==0），确认自己手卡存在至少1张可丢弃的「太阳神」卡。
		and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 获取对方主要怪兽区中可送去墓地的怪兽数量，作为本次丢弃手卡的最大数量上限。
	local rt=Duel.GetMatchingGroupCount(s.tgfilter,tp,0,LOCATION_MZONE,e:GetHandler())
	-- 让玩家从手卡选择1张至上限数量的「太阳神」卡作为代价丢弃，并记录实际丢弃的张数。
	local ct=Duel.DiscardHand(tp,s.cfilter,1,rt,REASON_COST+REASON_DISCARD,nil)
	e:SetLabel(ct)
end
-- 区域检查过滤函数：判断序号为 i 的对方主要怪兽区是否存在可送去墓地的怪兽。
function s.fdfilter(c,i)
	return c:IsAbleToGrave() and c:GetSequence()==i
end
-- 目标怪兽过滤函数：筛选位于已指定区域掩码 dis 内且可送去墓地的对方怪兽。
function s.tgfilter2(c,dis)
	return c:IsAbleToGrave() and (2^c:GetSequence())*0x10000&dis~=0
end
-- ②效果的目标设置函数：检测对方使用中且有可送墓怪兽的主要怪兽区，供玩家选择与丢弃数量相同的区域，提示所选区域与怪兽并登记送去墓地的操作信息。
function s.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local fdzone=0
	for i=0,4 do
		-- 遍历对方5个主要怪兽区，检查第 i 号区域是否存在可送去墓地的怪兽。
		if Duel.IsExistingMatchingCard(s.fdfilter,tp,0,LOCATION_MZONE,1,nil,i) then
			fdzone=fdzone|1<<i
		end
	end
	if chk==0 then return fdzone&0x1f>0 end
	-- 让发动玩家从对方有可送墓怪兽的主要怪兽区中，选择与之前丢弃「太阳神」卡数量相同的使用中区域。
	local dis=Duel.SelectField(tp,e:GetLabel(),0,LOCATION_MZONE,(~fdzone|0x60)<<16)
	e:SetLabel(dis)
	-- 获取位于所选主要怪兽区内的可送去墓地的对方怪兽组。
	local g=Duel.GetMatchingGroup(s.tgfilter2,tp,0,LOCATION_MZONE,nil,dis)
	-- 向玩家提示所指定的使用中主要怪兽区域。
	Duel.Hint(HINT_ZONE,tp,dis)
	-- 为所指定区域内的对方怪兽显示被选中的高亮提示动画。
	Duel.HintSelection(g)
	-- 登记将所选区域内的对方怪兽送去墓地的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,g:GetCount(),0,0)
end
-- ②效果的处理函数：获取之前指定的区域内的对方怪兽，若存在则由对方将其送去墓地。
function s.tgop(e,tp,eg,ep,ev,re,r,rp)
	local dis=e:GetLabel()
	-- 根据记录的区域掩码重新获取位于指定对方主要怪兽区且可送去墓地的怪兽组。
	local g=Duel.GetMatchingGroup(s.tgfilter2,tp,0,LOCATION_MZONE,nil,dis)
	if g:GetCount()>0 then
		-- 令对方（1-tp）以规则原因（REASON_RULE）将这些区域内的怪兽送去墓地。
		Duel.SendtoGrave(g,REASON_RULE,1-tp)
	end
end
-- ③效果的发动条件判断函数：检查这张卡是否为此次战斗的攻击怪兽或被攻击对象。
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断当前进行战斗的攻击怪兽或被攻击怪兽是否为这张卡。
	return (Duel.GetAttacker()==c or Duel.GetAttackTarget()==c)
end
-- ③效果的发动代价函数：检查基本分能否支付至1，支付“当前基本分-1”点基本分并将支付的数值记录在效果标签中。
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取效果发动玩家当前的剩余基本分。
	local lp=Duel.GetLP(tp)
	-- 在检查阶段（chk==0），确认玩家是否可以支付“当前基本分-1”点基本分（即基本分大于1）。
	if chk==0 then return Duel.CheckLPCost(tp,lp-1,true) end
	e:SetLabel(lp-1)
	-- 让发动玩家支付“当前基本分-1”点基本分，使其剩余基本分变成1。
	Duel.PayLPCost(tp,lp-1,true)
end
-- 墓地怪兽过滤函数：筛选自己墓地中原本攻击力大于0的「太阳神」怪兽。
function s.atkfilter(c)
	return c:IsSetCard(0x1ef) and c:IsType(TYPE_MONSTER) and c:GetTextAttack()>0
end
-- ③效果的处理函数：确认这张卡在场上表侧表示且与当前连锁关联时，计算支付的基本分与自己墓地「太阳神」怪兽攻击力之和，并赋予自身永久的攻击力与守备力上升效果。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToChain() then
		-- 获取自己墓地中所有攻击力大于0的「太阳神」怪兽卡片组。
		local g=Duel.GetMatchingGroup(s.atkfilter,tp,LOCATION_GRAVE,0,nil)
		local atk=g:GetSum(Card.GetAttack)+e:GetLabel()
		-- 这张卡的攻击力·守备力上升支付的数值以及自己墓地的「太阳神」怪兽的攻击力的合计数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		c:RegisterEffect(e2)
	end
end
