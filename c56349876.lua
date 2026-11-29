--獄神封門－共滅の剣－
local s,id,o=GetID()
-- 初始化卡片效果，注册发动时从额外卡组放置「狱神」灵摆怪兽的①效果与墓地除外强化攻击力的②效果。
function s.initial_effect(c)
	-- ①：这个卡名的①②的效果1回合各能使用1次。从手卡把1张「狱神」卡丢弃才能发动。从自己的额外卡组把1只「狱神」灵摆怪兽在自己的灵摆区域放置。这个效果把融合怪兽放置的场合，可以再从卡组把1只「狱神」灵摆怪兽在自己的灵摆区域放置。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_LIMIT_ZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	e1:SetValue(s.zones)
	c:RegisterEffect(e1)
	-- ②：自己场上有「狱神」怪兽存在的场合，把墓地的这张卡除外，以场上1只表侧表示怪兽为对象才能发动。那只怪兽的攻击力上升1500，这个回合不能攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.atkcon)
	-- 设置②效果的发动代价为将墓地的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
end
-- 定义限制发动区域的判定函数，当存在已占用的灵摆区域时禁用对应魔陷格，确保能留出放置灵摆怪兽的空位。
function s.zones(e,tp,eg,ep,ev,re,r,rp)
	local zone=0xff
	-- 检查自己左侧灵摆区域（序号0）是否为空。
	local p0=Duel.CheckLocation(tp,LOCATION_PZONE,0)
	-- 检查自己右侧灵摆区域（序号1）是否为空。
	local p1=Duel.CheckLocation(tp,LOCATION_PZONE,1)
	if not p0 or not p1 then zone=zone-0x11 end
	return zone
end
-- 过滤条件：手卡中可丢弃的「狱神」卡。
function s.cfilter(c)
	return c:IsSetCard(0x1ce) and c:IsDiscardable()
end
-- 定义①效果的代价函数：从手卡丢弃1张这张卡以外的「狱神」卡。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 发动条件检查：手卡是否存在至少1张这张卡以外可丢弃的「狱神」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,c) end
	-- 让玩家从手卡选择1张这张卡以外的「狱神」卡作为代价丢弃。
	Duel.DiscardHand(tp,s.cfilter,1,1,REASON_COST+REASON_DISCARD,c)
end
-- 过滤条件：未被禁止放置的「狱神」灵摆怪兽卡。
function s.psfilter(c)
	return c:IsSetCard(0x1ce) and c:IsAllTypes(TYPE_PENDULUM+TYPE_MONSTER) and not c:IsForbidden()
end
-- 定义①效果的发动检测与目标设定函数，检查灵摆区域空位及额外卡组可放置的怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：检查自己左右灵摆区域是否至少有1处空位。
	if chk==0 then return (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		-- 检查自己额外卡组是否存在满足条件的「狱神」灵摆怪兽。
		and Duel.IsExistingMatchingCard(s.psfilter,tp,LOCATION_EXTRA,0,1,nil) end
end
-- 定义①效果的处理函数：将额外卡组的「狱神」灵摆怪兽放置到灵摆区域，若为融合怪兽则可选再从卡组放置1只。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理前再次检查自己灵摆区域是否有空位，若无则结束处理。
	if not Duel.CheckLocation(tp,LOCATION_PZONE,0) and not Duel.CheckLocation(tp,LOCATION_PZONE,1) then return end
	-- 提示玩家选择要放置到场上的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	-- 从自己额外卡组选择1只「狱神」灵摆怪兽。
	local g=Duel.SelectMatchingCard(tp,s.psfilter,tp,LOCATION_EXTRA,0,1,1,nil)
	local tc=g:GetFirst()
	local res=tc and tc:IsType(TYPE_FUSION)
	-- 将所选怪兽表侧表示放置到灵摆区域，并判断该怪兽放置前是否为融合怪兽。
	if tc and Duel.MoveToField(tc,tp,tp,LOCATION_PZONE,POS_FACEUP,true) and res
		-- 检查自己灵摆区域是否仍有空位。
		and (Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1))
		-- 检查自己卡组是否存在可放置的「狱神」灵摆怪兽。
		and Duel.IsExistingMatchingCard(s.psfilter,tp,LOCATION_DECK,0,1,nil)
		-- 询问玩家是否再从卡组放置1只「狱神」灵摆怪兽。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 提示玩家选择要放置到场上的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
		-- 从自己卡组选择1只「狱神」灵摆怪兽。
		local sg=Duel.SelectMatchingCard(tp,s.psfilter,tp,LOCATION_DECK,0,1,1,nil)
		if sg:GetCount()>0 then
			-- 插入效果中断，使之后卡组的放置视为不同时处理。
			Duel.BreakEffect()
			-- 将从卡组选择的「狱神」灵摆怪兽表侧表示放置到灵摆区域。
			Duel.MoveToField(sg:GetFirst(),tp,tp,LOCATION_PZONE,POS_FACEUP,true)
		end
	end
end
-- 过滤条件：场上表侧表示的「狱神」卡。
function s.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1ce)
end
-- 定义②效果的发动条件函数：检查自己怪兽区是否存在表侧表示的「狱神」怪兽。
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否有至少1只表侧表示的「狱神」怪兽。
	return Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义②效果的目标选择函数：以场上1只表侧表示怪兽为对象。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动检测：检查场上是否存在表侧表示的怪兽可供取对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择表侧表示的怪兽作为对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选择场上1只表侧表示的怪兽作为效果对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 定义②效果的处理函数：使对象怪兽攻击力上升1500，且这个回合不能攻击。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取②效果所指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsFaceup() then
		-- 对象怪兽的攻击力上升1500。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(1500)
		tc:RegisterEffect(e1)
		-- 这个回合，对象怪兽不能攻击。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_CANNOT_ATTACK)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
