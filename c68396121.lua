--CNo.107 超銀河眼の時空龍
-- 效果：
-- 9星怪兽×3
-- ①：1回合1次，把这张卡1个超量素材取除才能发动。这个回合对方不能把场上发动的效果发动，这张卡以外的场上的全部表侧表示卡的效果直到回合结束时无效化。
-- ②：这张卡有「No.107 银河眼时空龙」在作为超量素材的场合，得到以下效果。
-- ●把自己场上2只其他怪兽解放才能发动。这个回合，这张卡在同1次的战斗阶段中最多3次可以向怪兽攻击。
function c68396121.initial_effect(c)
	-- 设置「混沌No.107 超银河眼时空龙」的超量召唤手续：使用3只9星怪兽作为超量素材
	aux.AddXyzProcedure(c,nil,9,3)
	c:EnableReviveLimit()
	-- ①：1回合1次，把这张卡1个超量素材取除才能发动。这个回合对方不能把场上发动的效果发动，这张卡以外的场上的全部表侧表示卡的效果直到回合结束时无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(68396121,0))  --"效果无效"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c68396121.negcost)
	e1:SetOperation(c68396121.negop)
	c:RegisterEffect(e1)
	-- ②：这张卡有「No.107 银河眼时空龙」在作为超量素材的场合，得到以下效果。●把自己场上2只其他怪兽解放才能发动。这个回合，这张卡在同1次的战斗阶段中最多3次可以向怪兽攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(68396121,1))  --"多次攻击"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c68396121.atkcon)
	e2:SetCost(c68396121.atkcost)
	e2:SetTarget(c68396121.atktg)
	e2:SetOperation(c68396121.atkop)
	c:RegisterEffect(e2)
end
-- 记录该怪兽的「No.」编号为107（供涉及「No.」数字的效果判定）
aux.xyz_number[68396121]=107
-- 效果①的发动代价函数：检查并取除这张卡的1个超量素材
function c68396121.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 效果①的处理函数：无效化这张卡以外场上全部表侧表示卡的效果，并限制对方本回合不能把场上发动的效果发动（注意：内部第45行 e2 存在真实缺陷，未调用 SetValue(RESET_TURN_SET)）
function c68396121.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取场上除这张卡（若仍与效果有联系）以外全部可被无效化效果的表侧表示卡
	local g=Duel.GetMatchingGroup(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
	local tc=g:GetFirst()
	while tc do
		-- 这张卡以外的场上的全部表侧表示卡的效果直到回合结束时无效化（对目标卡施加 EFFECT_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 这张卡以外的场上的全部表侧表示卡的效果直到回合结束时无效化（对目标卡施加 EFFECT_DISABLE_EFFECT，但缺少 e2:SetValue(RESET_TURN_SET)）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 / YGO307】单卡无效化效果 e2 (EFFECT_DISABLE_EFFECT) 缺少 e2:SetValue(RESET_TURN_SET)。在 ocgcore (processor.cpp L2060/L4109) 中，由此派生的 EFFECT_DISABLE_CHAIN 使用 RESET_EVENT | deffect->get_value() 作为 reset_flag，不复用 e2 自身 reset_flag；缺少 SetValue(RESET_TURN_SET) 会导致该卡变为里侧表示时，其连锁效果的无效状态无法正确重置。正确做法：补充 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
	-- 这个回合对方不能把场上发动的效果发动（注册玩家目标的全局禁止发动效果）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(0,1)
	e1:SetValue(c68396121.aclimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将禁止对方发动场上效果的全局持续效果注册到决斗中
	Duel.RegisterEffect(e1,tp)
end
-- 禁止发动判定函数：若效果的发动卡在场上，或者属于魔法·陷阱卡的发动（EFFECT_TYPE_ACTIVATE），则禁止对方发动
function c68396121.aclimit(e,re,tp)
	return re:GetHandler():IsOnField() or re:IsHasType(EFFECT_TYPE_ACTIVATE)
end
-- 效果②的发动条件函数：检查当前回合玩家能否进入战斗阶段，且这张卡的超量素材中包含「No.107 银河眼时空龙」（88177324）
function c68396121.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查回合玩家当前是否能够进入战斗阶段
	return Duel.IsAbleToEnterBP()
		and e:GetHandler():GetOverlayGroup():IsExists(Card.IsCode,1,nil,88177324)
end
-- 效果②的发动代价函数：检查并解放自己场上这张卡以外的2只怪兽
function c68396121.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：确认自己场上是否存在除这张卡以外至少2只可解放的怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,nil,2,e:GetHandler()) end
	-- 让控制者从自己场上选择这张卡以外的2只怪兽作为解放对象
	local g=Duel.SelectReleaseGroup(tp,nil,2,2,e:GetHandler())
	-- 以代价（REASON_COST）解放所选的2只怪兽
	Duel.Release(g,REASON_COST)
end
-- 效果②的发动对象/校验函数：确认这张卡尚未获得额外攻击怪兽次数效果（EFFECT_EXTRA_ATTACK_MONSTER）
function c68396121.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEffectCount(EFFECT_EXTRA_ATTACK_MONSTER)==0 end
end
-- 效果②的处理函数：若这张卡仍与效果有联系，赋予其本回合最多3次向怪兽攻击的能力
function c68396121.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 这个回合，这张卡在同1次的战斗阶段中最多3次可以向怪兽攻击（通过 EFFECT_EXTRA_ATTACK_MONSTER 设值 2，即基础1次+额外2次）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK_MONSTER)
		e1:SetValue(2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
