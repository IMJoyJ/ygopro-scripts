--超銀河眼の光子龍
-- 效果：
-- 8星怪兽×3
-- 「银河眼光子龙」作为素材让这张卡超量召唤成功时，这张卡以外的场上表侧表示存在的卡的效果无效。1回合1次，把这张卡1个超量素材取除才能发动。对方场上的超量素材全部取除，这个回合这张卡的攻击力上升取除数量×500的数值。并且，这个回合这张卡在同1次的战斗阶段中可以作出最多有取除数量的攻击。
function c39272762.initial_effect(c)
	-- 为这张卡添加超量召唤手续：使用任意3只8星怪兽进行叠放召唤。
	aux.AddXyzProcedure(c,nil,8,3)
	c:EnableReviveLimit()
	-- 对应效果原文：「「银河眼光子龙」作为素材让这张卡超量召唤成功时，这张卡以外的场上表侧表示存在的卡的效果无效。」
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(39272762,0))  --"效果无效"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c39272762.negcon)
	e1:SetOperation(c39272762.negop)
	c:RegisterEffect(e1)
	-- 配合e1使用的素材检查效果（EFFECT_MATERIAL_CHECK），在超量召唤时判定「银河眼光子龙」是否作为了超量素材，用于支撑「「银河眼光子龙」作为素材让这张卡超量召唤成功时……」的发动条件。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_MATERIAL_CHECK)
	e2:SetValue(c39272762.valcheck)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	-- 对应效果原文：「1回合1次，把这张卡1个超量素材取除才能发动。对方场上的超量素材全部取除，这个回合这张卡的攻击力上升取除数量×500的数值。并且，这个回合这张卡在同1次的战斗阶段中可以作出最多有取除数量的攻击。」
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetDescription(aux.Stringid(39272762,1))  --"取除素材"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(c39272762.atcost)
	e3:SetTarget(c39272762.attg)
	e3:SetOperation(c39272762.atop)
	c:RegisterEffect(e3)
end
-- 素材检查回调函数：获取本次超量召唤使用的素材组，若其中存在卡号为93717133（「银河眼光子龙」）的卡，则将标签对象e1的Label设为1，否则设为0。
function c39272762.valcheck(e,c)
	local g=c:GetMaterial()
	if g:IsExists(Card.IsCode,1,nil,93717133) then
		e:GetLabelObject():SetLabel(1)
	else
		e:GetLabelObject():SetLabel(0)
	end
end
-- 发动条件检查：确认这张卡是以超量召唤（SUMMON_TYPE_XYZ）的方式特殊召唤的，且素材检查记录的Label为1（即使用了「银河眼光子龙」作为素材）。
function c39272762.negcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ) and e:GetLabel()==1
end
-- 效果处理函数：获取场上除这张卡（若仍与本效果有联系）以外的所有表侧表示的卡，逐一赋予效果无效（EFFECT_DISABLE、EFFECT_DISABLE_EFFECT），若为陷阱怪兽则额外赋予EFFECT_DISABLE_TRAPMONSTER。
function c39272762.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取双方场上所有表侧表示的卡作为卡片组，若这张卡自身仍与本效果有联系则将其排除（对应「这张卡以外的场上表侧表示存在的卡」）。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
	local tc=g:GetFirst()
	while tc do
		-- 对应效果原文：「（这张卡以外的场上表侧表示存在的卡的）效果无效。」（此处通过EFFECT_DISABLE无效化怪兽的永续/自身效果）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 对应效果原文：「（这张卡以外的场上表侧表示存在的卡的）效果无效。」（此处通过EFFECT_DISABLE_EFFECT无效化已发动或将发动的效果；注意该效果块缺少e2:SetValue(RESET_TURN_SET)，存在脚本缺陷）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷 / YGO307】此处注册的 EFFECT_DISABLE_EFFECT 缺少 e2:SetValue(RESET_TURN_SET)。经核查 ocgcore 源码（processor.cpp），在创建 EFFECT_DISABLE_CHAIN 时会把 deffect->get_value() 拼入 reset_flag，缺少 RESET_TURN_SET 会导致被无效的卡在发动效果后变为里侧表示时，其已生成的连锁无效标记无法按规则重置（尽管 e2 本身的 RESETS_STANDARD 含 RESET_TURN_SET）。正确写法应补充 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 对应效果原文：「（这张卡以外的场上表侧表示存在的卡的）效果无效。」（针对陷阱怪兽，追加EFFECT_DISABLE_TRAPMONSTER将其效果无效化）。
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
		tc=g:GetNext()
	end
end
-- 发动代价函数：检查并取除这张卡的1个超量素材作为发动COST（REASON_COST）。
function c39272762.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 发动条件/对象检查函数：仅在chk==0时判定对方场上是否存在至少1个超量素材。
function c39272762.attg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上（以tp视角o=1）当前所有叠放的超量素材总数是否不为0，确保能满足「对方场上的超量素材全部取除」的发动前提。
	if chk==0 then return Duel.GetOverlayCount(tp,0,1)~=0 end
end
-- 效果处理函数：取得对方场上的全部超量素材并送去墓地，随后执行BreakEffect；若这张卡仍表侧表示且与本效果有联系，则直到回合结束时攻击力上升原取除素材组数量×500，并赋予最多可进行取除数量次攻击的能力。
function c39272762.atop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上（s=0, o=1）所有叠放的超量素材组成的卡片组。
	local g=Duel.GetOverlayGroup(tp,0,1)
	if g:GetCount()==0 then return end
	-- 以效果原因（REASON_EFFECT）将对方场上的全部超量素材送去墓地。
	Duel.SendtoGrave(g,REASON_EFFECT)
	-- 中断当前效果处理，使「取除超量素材」与后续「攻击力上升·增加攻击次数」视为不同时处理（会影响时点判定）。
	Duel.BreakEffect()
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 对应效果原文：「这个回合这张卡的攻击力上升取除数量×500的数值。」
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(g:GetCount()*500)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e1)
	-- 对应效果原文：「并且，这个回合这张卡在同1次的战斗阶段中可以作出最多有取除数量的攻击。」（通过EFFECT_EXTRA_ATTACK设置额外攻击次数为取除数量-1）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_EXTRA_ATTACK)
	e2:SetValue(g:GetCount()-1)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	c:RegisterEffect(e2)
end
