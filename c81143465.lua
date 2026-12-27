--あないみじや玉の緒ふたつ
-- 效果：
-- 从额外卡组特殊召唤的自己场上的怪兽才能装备。
-- ①：比装备怪兽攻击力高的怪兽由对方从额外卡组特殊召唤的场合，以那之内的1只为对象才能发动。那只怪兽以及装备怪兽破坏，自己受到破坏的怪兽的原本攻击力合计数值的伤害。那之后，给与对方为和自己受到的伤害相同数值的伤害。
local s,id,o=GetID()
-- 初始化卡片效果：注册装备魔法发动效果（e1）、装备对象限制（e2）、合并延迟特殊召唤事件监听（custom_code）以及诱发破坏并造成伤害的效果（e3）。
function s.initial_effect(c)
	-- 从额外卡组特殊召唤的自己场上的怪兽才能装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.target)
	e1:SetOperation(s.operation)
	c:RegisterEffect(e1)
	-- 从额外卡组特殊召唤的自己场上的怪兽才能装备。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(s.eqlimit)
	c:RegisterEffect(e2)
	-- 为这张卡自身注册合并延迟事件监听，把同一连锁内多次发生的EVENT_SPSUMMON_SUCCESS合并为自定义事件custom_code，防止①效果在单次连锁中重复触发。
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,EVENT_SPSUMMON_SUCCESS)
	-- ①：比装备怪兽攻击力高的怪兽由对方从额外卡组特殊召唤的场合，以那之内的1只为对象才能发动。那只怪兽以及装备怪兽破坏，自己受到破坏的怪兽的原本攻击力合计数值的伤害。那之后，给与对方为和自己受到的伤害相同数值的伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"破坏效果"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(custom_code)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- 定义装备限制函数：仅允许装备到从额外卡组特殊召唤且控制者为自己（装备魔法持有操作者）的怪兽上。
function s.eqlimit(e,c)
	return c:IsSummonLocation(LOCATION_EXTRA) and c:IsControler(e:GetHandlerPlayer())
end
-- 定义装备对象过滤函数：表侧表示、从额外卡组特殊召唤且由自己控制的怪兽。
function s.eqfilter(c,tp)
	return c:IsFaceup() and c:IsSummonLocation(LOCATION_EXTRA)
		and c:IsControler(tp)
end
-- 定义发动时的取对象与信息设置函数：检查并选择自己场上1只符合条件的怪兽作为装备对象，并登记装备操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.eqfilter(chkc,tp) end
	-- 发动前校验：场上是否存在可作为装备对象的满足条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp) end
	-- 向自己发送选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在场上选择1只符合条件的怪兽作为本次发动的取对象目标。
	Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
	-- 登记本效果将把这张装备魔法卡自身装备的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 定义发动处理函数：确认装备卡与目标怪兽均与当前连锁相关、目标仍为自己控制的表侧怪兽后执行装备。
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToChain() and tc:IsRelateToChain() and tc:IsControler(tp) and tc:IsFaceup() then
		-- 将这张卡作为装备卡装备给目标怪兽。
		Duel.Equip(tp,c,tc)
	end
end
-- 定义①效果的破坏对象过滤函数：由对方从额外卡组特殊召唤至怪兽区、表侧表示、可成为效果对象且攻击力严格高于装备怪兽当前攻击力。
function s.desfilter(c,tp,e,ec)
	return c:IsSummonLocation(LOCATION_EXTRA) and c:IsLocation(LOCATION_MZONE) and c:IsSummonPlayer(1-tp) and c:IsCanBeEffectTarget(e) and c:IsFaceup()
		and c:IsAttackAbove(ec:GetAttack()+1)
end
-- 定义①效果的发动条件函数：这张卡处于装备状态，且本次合并事件组eg中至少存在1只满足过滤条件的对方怪兽。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	return ec and eg:IsExists(s.desfilter,1,nil,tp,e,ec)
end
-- 定义①效果的取对象与信息设置函数：筛选符合条件的特殊召唤怪兽，仅1只时直接设为对象，多只时由玩家选1只设为对象，并设置破坏及伤害操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	local g=eg:Filter(s.desfilter,nil,tp,e,ec)
	if chkc then return g:IsContains(chkc) end
	if chk==0 then return #g>0 end
	local sg
	if g:GetCount()==1 then
		sg=g:Clone()
		-- 当本次符合条件的对方怪兽仅有1只时，直接将其设为当前连锁的对象。
		Duel.SetTargetCard(sg)
	else
		-- 【真实缺陷/YGO101】Duel.Hint第1参数错用了HintMsg域常量HINTMSG_DESTROY(502)而非Hint域常量HINT_SELECTMSG(3)。核对ocgcore/libduel.cpp(3763-3779)与gframe/single_duel.cpp(600-625)：引擎仅在htype==HINT_SELECTMSG时更新last_select_hint，且服务端MSG_HINT分支只转发合法HINT_*类型，传入HINTMSG_DESTROY(截断为uint8_t=246)会导致消息被静默丢弃、玩家在多只候选怪兽时看不到「请选择要破坏的卡」提示。应改为Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)。
		Duel.Hint(HINTMSG_DESTROY,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 当本次符合条件的对方怪兽有多只时，让玩家从候选组g中选择1只作为效果对象。
		sg=Duel.SelectTarget(tp,aux.IsInGroup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,g)
	end
	local dg=sg:Clone()
	dg:AddCard(ec)
	-- 登记本次效果预计破坏dg（所选对方怪兽与装备怪兽共2只）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,2,0,0)
	if sg:GetFirst():IsFaceup() and math.max(0,sg:GetFirst():GetTextAttack())>0 then
		-- 登记可能对双方玩家造成伤害的操作信息（注：此处仅判断对方怪兽原本攻击力大于0，未兼顾对方怪兽原本攻击力为0或?而装备怪兽原本攻击力大于0的情况，属轻微遗漏）。
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,PLAYER_ALL,0)
	end
end
-- 定义①效果的处理函数：破坏目标怪兽与装备怪兽，按实际被破坏怪兽的原本攻击力合计对自己造成伤害，若自己实际受到伤害且LP大于0，则另行给予对方相同数值的伤害。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetEquipTarget()
	-- 获取发动时选定的对方怪兽对象。
	local tc=Duel.GetFirstTarget()
	local g=Group.FromCards(ec,tc)
	-- 确认目标怪兽仍与当前连锁相关且为怪兽，并尝试同时破坏装备怪兽与目标怪兽，若至少破坏1只则继续结算伤害。
	if tc:IsRelateToChain() and tc:IsType(TYPE_MONSTER) and Duel.Destroy(g,REASON_EFFECT)~=0 then
		-- 获取Duel.Destroy实际成功破坏的卡片组。
		local sg=Duel.GetOperatedGroup()
		local atk=0
		-- 遍历实际被破坏的每张怪兽卡，累加其不小于0的原本攻击力（GetTextAttack）。
		for dc in aux.Next(sg) do
			atk=atk+math.max(0,dc:GetTextAttack())
		end
		if atk>0 then
			-- 对效果发动者自己造成等于破坏怪兽原本攻击力合计值的效果伤害，并记录实际受到的伤害值val。
			local val=Duel.Damage(tp,atk,REASON_EFFECT)
			-- 仅当自己实际受到伤害（val大于0）且当前LP仍大于0时，继续执行对对方的伤害处理。
			if val>0 and Duel.GetLP(tp)>0 then
				-- 调用BreakEffect将后续对对方的伤害处理与自身受伤视为非同时处理（严格对应「那之后」）。
				Duel.BreakEffect()
				-- 给与对方与自己实际受到的伤害相同数值（val）的效果伤害。
				Duel.Damage(1-tp,val,REASON_EFFECT)
			end
		end
	end
end
