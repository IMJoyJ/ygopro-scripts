--シャブティのお守り
-- 效果：
-- 从手卡丢弃这张卡。到本回合结束阶段为止，自己场上名称中带有「守墓」的怪兽卡所受战斗伤害为0。
function c50412166.initial_effect(c)
	-- 从手卡丢弃这张卡。到本回合结束阶段为止，自己场上名称中带有「守墓」的怪兽卡所受战斗伤害为0。（注：按官方裁定“结束阶段”读作“回合结束时”，旧文本“怪兽卡所受战斗伤害为0”实际等价于不会被战斗破坏；缺陷：condition的阶段判断不完整，见ID 2/3）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(50412166,0))  --"名称中带有「守墓」的怪兽卡所受战斗伤害为0"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c50412166.condition)
	e1:SetCost(c50412166.cost)
	e1:SetOperation(c50412166.operation)
	-- 【缺陷/YGO400】condition(第15-18行)仅写了ph~=PHASE_MAIN2 and ph~=PHASE_END，未校验先攻第1回合或无法进入战斗阶段（EFFECT_CANNOT_BP）。若按YGOPro惯例限制仅可在能进战阶时发动，应改用aux.bpcon；但需同时说明，官方FAQ(cid=5524)记载本卡为自由时点诱发即时效果，原文并无阶段限制（仅伤害步骤不可发动），若严格遵循OCG规则则不应限制MP2/EP/先攻第1回合。
	c:RegisterEffect(e1)
end
-- 发动条件函数：限制在非主要阶段2且非结束阶段时才能发动。（缺陷：对纯战阶防御而言漏检先攻第1回合及EFFECT_CANNOT_BP，应改用aux.bpcon；而按官方FAQ cid=5524卡文自身除伤害步骤外并无阶段限制）
function c50412166.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗阶段。
	local ph=Duel.GetCurrentPhase()
	return ph~=PHASE_MAIN2 and ph~=PHASE_END
end
-- 发动代价函数：检查此卡是否可丢弃，并将其从手卡丢弃送去墓地。
function c50412166.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 以代价与丢弃原因将这张卡自身从手卡送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 效果处理函数：给玩家注册一个持续到回合结束的场地效果，保护自己场上的「守墓」怪兽。
function c50412166.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 到本回合结束阶段为止，自己场上名称中带有「守墓」的怪兽卡所受战斗伤害为0（按旧OCG文本规则，等价于不会被战斗破坏，玩家仍正常承受战斗伤害）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 限定效果适用目标为卡名含有「守墓」(0x2e)的怪兽。
	e1:SetTarget(aux.TargetBoolFunction(Card.IsSetCard,0x2e))
	e1:SetValue(1)
	-- 将创建的场地效果注册给发动玩家tp，使其持续到本回合结束。
	Duel.RegisterEffect(e1,tp)
end
