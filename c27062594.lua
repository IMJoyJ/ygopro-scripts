--運命の扉
-- 效果：
-- ①：对方怪兽的直接攻击宣言时才能把这张卡发动。那次攻击无效。那之后，这张卡变成效果怪兽（恶魔族·光·1星·攻/守0）在怪兽区域特殊召唤。这张卡也当作陷阱卡使用。
-- ②：这张卡的效果让这张卡已特殊召唤的场合，自己准备阶段从自己墓地把「希望皇 霍普」怪兽任意数量除外才能发动（同名卡最多1张）。给与对方除外数量×500伤害，这张卡的攻击力上升那次伤害的数值。
function c27062594.initial_effect(c)
	-- ①：对方怪兽的直接攻击宣言时才能把这张卡发动。那次攻击无效。那之后，这张卡变成效果怪兽（恶魔族·光·1星·攻/守0）在怪兽区域特殊召唤。这张卡也当作陷阱卡使用。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c27062594.condition)
	e1:SetTarget(c27062594.target)
	e1:SetOperation(c27062594.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡的效果让这张卡已特殊召唤的场合，自己准备阶段从自己墓地把「希望皇 霍普」怪兽任意数量除外才能发动（同名卡最多1张）。给与对方除外数量×500伤害，这张卡的攻击力上升那次伤害的数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(27062594,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCondition(c27062594.damcon)
	e2:SetCost(c27062594.damcost)
	e2:SetTarget(c27062594.damtg)
	e2:SetOperation(c27062594.damop)
	c:RegisterEffect(e2)
end
-- 定义①效果发动条件函数：要求攻击怪兽由对方控制且无攻击对象（即对方直接攻击宣言时）
function c27062594.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查攻击者是否为对方控制的怪兽且攻击目标为空（直接攻击）
	return Duel.GetAttacker():IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- 定义①效果目标函数：检查代价校验通过、自己主要怪兽区有空位且可将本卡作为陷阱怪兽（恶魔族·光·1星·攻守0）特殊召唤
function c27062594.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 检查自己主要怪兽区域是否至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查玩家能否将本卡作为效果陷阱怪兽（恶魔族·光·1星·攻守0）特殊召唤
		and Duel.IsPlayerCanSpecialSummonMonster(tp,27062594,0,TYPES_EFFECT_TRAP_MONSTER,0,0,1,RACE_FIEND,ATTRIBUTE_LIGHT) end
	-- 设置操作信息：声明本次连锁处理将特殊召唤本卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果处理函数：先使对方直接攻击无效，随后中断效果并确认本卡仍在连锁中且可作为陷阱怪兽特殊召唤
function c27062594.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效此次直接攻击，若无效失败则终止后续特殊召唤处理
	if not Duel.NegateAttack() then return end
	-- 中断效果处理，使之后的特殊召唤与前面的攻击无效视为不同时处理
	Duel.BreakEffect()
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e)
		-- 检查本卡是否与效果仍有关联且仍满足陷阱怪兽特殊召唤条件，不满足则终止处理
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,27062594,0,TYPES_EFFECT_TRAP_MONSTER,0,0,1,RACE_FIEND,ATTRIBUTE_LIGHT) then return end
	c:AddMonsterAttribute(TYPE_EFFECT+TYPE_TRAP)
	-- 以自身效果特殊召唤方式(SUMMON_VALUE_SELF)将本卡表侧表示特殊召唤到自己怪兽区域
	Duel.SpecialSummon(c,SUMMON_VALUE_SELF,tp,tp,true,false,POS_FACEUP)
end
-- 定义②效果发动条件函数：要求本卡是以自身效果特殊召唤而来且当前为自己回合
function c27062594.damcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查本卡召唤类型是否为自身效果特殊召唤(SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF)且当前回合玩家为自己
	return e:GetHandler():GetSummonType()==SUMMON_TYPE_SPECIAL+SUMMON_VALUE_SELF and Duel.GetTurnPlayer()==tp
end
-- 定义②效果墓地除外代价过滤函数：筛选「希望皇 霍普」(0x107f)字段且可作为代价除外的卡（缺少怪兽类型判定，详见第49行说明）
function c27062594.cfilter(c)
	-- 判断卡片是否属于「希望皇 霍普」(0x107f)字段且可作为代价除外；【真实潜在缺陷 YGO264】卡文明确限定除外「希望皇 霍普」怪兽，但此处缺少 c:IsType(TYPE_MONSTER) 判定。目前虽依赖字段内卡片构成，一旦该字段存在或后续扩充魔法·陷阱卡，墓地中的字段魔陷将被误检并允许作为 cost 除外，正确思路应补充 c:IsType(TYPE_MONSTER)
	return c:IsSetCard(0x107f) and c:IsAbleToRemoveAsCost()
end
-- 定义②效果代价函数：从自己墓地选择任意数量卡名各不相同的可除外卡除外，并将实际除外数量记录到 Label 中
function c27062594.damcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价确认阶段：检查自己墓地是否至少存在1张满足过滤条件的可除外卡
	if chk==0 then return Duel.IsExistingMatchingCard(c27062594.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 获取自己墓地中所有满足过滤条件的可除外卡片组 g
	local g=Duel.GetMatchingGroup(c27062594.cfilter,tp,LOCATION_GRAVE,0,nil)
	-- 设置玩家选择卡片的提示信息为“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从卡片组 g 中选择1张以上、卡名互不相同的卡片组合 rg
	local rg=g:SelectSubGroup(tp,aux.dncheck,false,1,g:GetCount())
	-- 将所选卡片组 rg 以表侧表示作为代价除外，并记录实际除外数量 ct
	local ct=Duel.Remove(rg,POS_FACEUP,REASON_COST)
	e:SetLabel(ct)
end
-- 定义②效果目标函数：设置伤害目标玩家为对方、参数为除外数量×500并声明伤害操作信息
function c27062594.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置当前连锁的对象玩家为对方
	Duel.SetTargetPlayer(1-tp)
	-- 设置当前连锁的对象参数为实际除外数量×500
	Duel.SetTargetParam(e:GetLabel()*500)
	-- 设置操作信息：声明将给与对方除外数量×500的伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,e:GetLabel()*500)
end
-- 定义②效果处理函数：对对方造成效果伤害，随后若本卡表侧在场则攻击力上升实际造成伤害的数值
function c27062594.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 读取当前连锁的目标玩家 p 与目标伤害参数 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果伤害原因对玩家 p 造成 d 点伤害，并记录对方实际受到的伤害值 val
	local val=Duel.Damage(p,d,REASON_EFFECT)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力上升那次伤害的数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(val)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
