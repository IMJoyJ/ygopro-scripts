--魔人 ダーク・バルター
-- 效果：
-- 「凭依的血魂」＋「边境的大贤者」
-- 融合召唤这只怪兽，必须用上面所写的卡融合召唤。通常魔法发动时支付1000分，那个通常魔法的效果无效化。这张卡战斗破坏的效果怪兽的效果无效化。
function c80071763.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册本卡的融合召唤手续：必须使用「凭依的血魂」(52860176)和「边境的大贤者」(38742075)各1只进行融合召唤，且不允许使用融合替代素材。
	aux.AddFusionProcCode2(c,52860176,38742075,false,false)
	-- 通常魔法发动时支付1000分，那个通常魔法的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(80071763,0))  --"效果无效化"
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c80071763.discon)
	e1:SetCost(c80071763.discost)
	e1:SetTarget(c80071763.distg)
	e1:SetOperation(c80071763.disop)
	c:RegisterEffect(e1)
	-- 这张卡战斗破坏的效果怪兽的效果无效化。（注：e2上的SetRange为无效冗余代码，详见第22行说明）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLED)
	-- 【冗余代码/YGO332】单卡连续事件效果e2（EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS）未设置EFFECT_FLAG_SINGLE_RANGE标志。经核实ocgcore/effect.cpp（第64、148、341、345行），引擎对EFFECT_TYPE_SINGLE仅在存在EFFECT_FLAG_SINGLE_RANGE时才检查in_range(phandler)，因此本行SetRange(LOCATION_MZONE)会被引擎完全忽略。因EVENT_BATTLED仅在战斗时触发且disop2已校验not c:IsStatus(STATUS_BATTLE_DESTROYED)，实践中不影响正常裁定，建议删除该无效SetRange（若确有范围限制需求则应补上EFFECT_FLAG_SINGLE_RANGE）。
	e2:SetRange(LOCATION_MZONE)
	e2:SetOperation(c80071763.disop2)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：确认本卡未被战斗破坏确定，且正在连锁发动的是通常魔法卡的效果发动（EFFECT_TYPE_ACTIVATE且ActiveType为纯TYPE_SPELL），同时该连锁可被无效。
function c80071763.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsStatus(STATUS_BATTLE_DESTROYED) then return false end
	-- 检查当前连锁是否为通常魔法卡的发动（排除速攻、永续、装备、场地、仪式等子类型）且可以被无效化。
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetActiveType()==TYPE_SPELL and Duel.IsChainDisablable(ev)
end
-- ①效果的Cost函数：检查玩家生命值是否足够支付1000点，并在发动时支付1000点LP。
function c80071763.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动代价检查：确认自己是否可以支付1000点生命值。
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 让发动玩家支付1000点生命值作为代价。
	Duel.PayLPCost(tp,1000)
end
-- ①效果的Target函数：无额外发动前置条件，直接设置使目标连锁效果无效化的操作信息。
function c80071763.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：记录本次效果将使触发连锁的该张魔法卡效果无效化。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- ①效果的Operation处理：使触发本效果的那个通常魔法的连锁效果无效化。
function c80071763.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 调用Duel.NegateEffect无效化编号为ev的连锁效果（即该通常魔法的效果）。
	Duel.NegateEffect(ev)
end
-- ②效果的处理函数（不入连锁）：伤害计算后，若与本卡战斗的怪兽已被确定战斗破坏且本卡未被战斗破坏，则对其施加效果无效状态（EFFECT_DISABLE与EFFECT_DISABLE_EFFECT）。
function c80071763.disop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if bc and bc:IsStatus(STATUS_BATTLE_DESTROYED) and not c:IsStatus(STATUS_BATTLE_DESTROYED) then
		-- 给被战斗破坏的怪兽注册EFFECT_DISABLE效果，使其在场上期间的效果无效化（RESET_EVENT+0x17a0000在常规离场/里侧/送墓阶段按对应规则重置）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e1)
		-- 给被战斗破坏的怪兽注册EFFECT_DISABLE_EFFECT效果，使其已发动/离场后仍维持效果无效状态（RESET_EVENT+0x17a0000）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+0x17a0000)
		bc:RegisterEffect(e2)
	end
end
