--アヌビスの裁き
-- 效果：
-- 丢弃1张手卡。对方控制的持有「把场上的魔法·陷阱卡破坏」效果的魔法卡的发动和效果无效并破坏。那之后，可以把对方场上1只表侧表示的怪兽破坏，给与对方玩家那只怪兽的攻击力数值的伤害。
function c55256016.initial_effect(c)
	-- 丢弃1张手卡。对方控制的持有「把场上的魔法·陷阱卡破坏」效果的魔法卡的发动和效果无效并破坏。那之后，可以把对方场上1只表侧表示的怪兽破坏，给与对方玩家那只怪兽的攻击力数值的伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCondition(c55256016.condition)
	e1:SetCost(c55256016.cost)
	e1:SetTarget(c55256016.target)
	e1:SetOperation(c55256016.operation)
	c:RegisterEffect(e1)
end
-- 用于检查对方魔法卡操作信息的过滤函数：判定目标是否为场上的魔法·陷阱卡。
function c55256016.cfilter(c)
	return c:IsOnField() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 发动条件函数：对方发动的魔法卡（卡本身发动）连锁可被无效，且其破坏操作信息包含场上魔法·陷阱卡。
function c55256016.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 排除自己发动的连锁，并检查该连锁的发动能否被无效。
	if tp==ep or not Duel.IsChainNegatable(ev) then return false end
	if not (re:IsActiveType(TYPE_SPELL) and re:IsHasType(EFFECT_TYPE_ACTIVATE)) then return false end
	-- 获取对方发动连锁的 CATEGORY_DESTROY 操作信息，用于判定其是否会破坏场上的魔法·陷阱卡。
	local ex,tg,tc=Duel.GetOperationInfo(ev,CATEGORY_DESTROY)
	return ex and tg~=nil and tc+tg:FilterCount(c55256016.cfilter,nil)-tg:GetCount()>0
end
-- 发动代价函数：若不受免丢弃效果影响，检查并从手卡丢弃1张可丢弃的卡作为发动代价。
function c55256016.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 兼容「解放之阿里阿德涅」等免除反击陷阱丢弃代价的效果（EFFECT_DISCARD_COST_CHANGE）。
	if Duel.IsPlayerAffectedByEffect(tp,EFFECT_DISCARD_COST_CHANGE) then return true end
	-- 检查自己手卡（排除自身）是否存在至少1张可丢弃的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 作为发动代价，从手卡选择并丢弃1张可丢弃的卡。
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- 发动时的操作信息设置：设置无效对象为对方发动的魔法卡，若其可被破坏且与原连锁有关联则同时设置破坏信息。
function c55256016.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计无效对方发动的那张魔法卡的发动。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 设置操作信息：预计破坏对方发动的那张魔法卡。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 后续破坏过滤函数：筛选表侧表示的怪兽。
function c55256016.desfilter(c)
	return c:IsFaceup()
end
-- 效果处理函数：先无效对方魔法卡的发动并尝试破坏；那之后可选择破坏对方场上1只表侧表示怪兽，破坏成功则给予其攻击力数值的效果伤害（注意 e1 的 SetCategory 漏含 CATEGORY_DAMAGE，见第51行诊断）。
function c55256016.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 无效对方魔法卡（ev）的发动，若成功且该卡仍与原连锁有联系则进入破坏处理。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 以效果破坏对方发动的那张魔法卡。
		Duel.Destroy(eg,REASON_EFFECT)
	end
	-- 获取对方场上全部表侧表示怪兽。
	local dg=Duel.GetMatchingGroup(c55256016.desfilter,tp,0,LOCATION_MZONE,nil)
	-- 若对方场上有表侧表示怪兽，询问自己是否继续破坏其中1只并造成伤害。
	if dg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(55256016,0)) then  --"是否要选对方场上1只表侧表示的怪兽破坏？"
		-- 向自己发送选择要破坏的对方表侧表示怪兽的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local des=dg:Select(tp,1,1,nil)
		-- 向双方展示玩家选定要破坏的那只怪兽。
		Duel.HintSelection(des)
		local atk=des:GetFirst():GetAttack()
		-- 插入断点（Duel.BreakEffect），使后续的怪兽破坏与伤害视为与前面的无效破坏不同时处理。
		Duel.BreakEffect()
		-- 以效果破坏选中的对方表侧表示怪兽，并判断是否破坏成功。
		if Duel.Destroy(des,REASON_EFFECT)>0 then
			-- 【诊断确认·分类遗漏（Warning/YGO402）】Operation 中实际调用了 Duel.Damage 给予对方效果伤害，但 e1:SetCategory 仅写了 CATEGORY_NEGATE+CATEGORY_DESTROY，遗漏了 CATEGORY_DAMAGE（即使该段为可选后续效果，按 ygopro 规范也应声明为 CATEGORY_NEGATE+CATEGORY_DESTROY+CATEGORY_DAMAGE），导致依赖 SetCategory 识别伤害效果的逻辑无法检出。
			Duel.Damage(1-tp,atk,REASON_EFFECT)
		end
	end
end
