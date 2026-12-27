--セキュリティ・ブロック
-- 效果：
-- ①：以场上1只电子界族怪兽为对象才能发动。这个回合，那只怪兽不会被战斗破坏，双方受到的全部战斗伤害变成0。
function c91665064.initial_effect(c)
	-- ①：以场上1只电子界族怪兽为对象才能发动。这个回合，那只怪兽不会被战斗破坏，双方受到的全部战斗伤害变成0。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c91665064.target)
	e1:SetOperation(c91665064.activate)
	-- 【真实缺陷 / YGO400】官方FAQ(cid=13269)明确裁定先攻第1回合、无法进入战斗阶段的回合以及主要阶段2/结束阶段不可发动本卡；脚本e1未设置SetCondition(aux.bpcon)，导致在上述禁止时点仍可非法空发，应补充e1:SetCondition(aux.bpcon)
	c:RegisterEffect(e1)
end
-- 定义取对象过滤函数：须为表侧表示且种族为电子界族的怪兽
function c91665064.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_CYBERSE)
end
-- 定义效果e1的取对象与合法性校验函数：检查发动时与连锁复核时目标是否为场上表侧表示电子界族怪兽
function c91665064.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c91665064.filter(chkc) end
	-- 检查发动条件chk==0时，判断双方怪兽区域是否存在至少1只可作为对象的表侧表示电子界族怪兽
	if chk==0 then return Duel.IsExistingTarget(c91665064.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家tp发送选择提示信息：“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家tp选择双方怪兽区域的1只表侧表示电子界族怪兽作为本次连锁的对象
	Duel.SelectTarget(tp,c91665064.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 定义效果e1的效果处理函数：先施加双方本回合战斗伤害变0的效果，再在目标仍关联连锁时赋予其本回合战破抗性（符合FAQ“目标离场时免伤仍适用”裁定）
function c91665064.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 双方受到的全部战斗伤害变成0。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合双方战斗伤害全部变为0的场地玩家效果e1注册给玩家tp
	Duel.RegisterEffect(e1,tp)
	-- 获取发动时指定的电子界族怪兽对象tc
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 这个回合，那只怪兽不会被战斗破坏，
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e2:SetValue(1)
	tc:RegisterEffect(e2)
end
