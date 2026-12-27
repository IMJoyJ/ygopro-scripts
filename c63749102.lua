--イグザリオン・ユニバース
-- 效果：
-- ①：这张卡向守备表示怪兽攻击的战斗步骤才能发动。直到回合结束时，这张卡的攻击力下降400，这张卡向守备表示怪兽攻击的场合，给与攻击力超过那个守备力的数值的战斗伤害。
function c63749102.initial_effect(c)
	-- ①：这张卡向守备表示怪兽攻击的战斗步骤才能发动。直到回合结束时，这张卡的攻击力下降400，这张卡向守备表示怪兽攻击的场合，给与攻击力超过那个守备力的数值的战斗伤害。（注：脚本 SetCountLimit(1) 将本效果限制为1回合1次；官方 cid=5452 仅注明同一次战斗步骤内不能多次发动）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(63749102,0))  --"攻击下降"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetHintTiming(0,TIMING_BATTLE_PHASE)
	e1:SetCondition(c63749102.atkcon)
	e1:SetOperation(c63749102.atkop)
	c:RegisterEffect(e1)
end
-- 发动条件检查：当前无连锁处理中、攻击怪兽是这张卡自身，且存在守备表示的攻击对象怪兽
function c63749102.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认处于自由时点（连锁数为0）、自身为攻击宣言怪兽、攻击目标存在且为守备表示（EFFECT_TYPE_QUICK_O 未设伤害步骤标志，因此仅能在战斗步骤发动）
	return Duel.GetCurrentChain()==0 and e:GetHandler()==Duel.GetAttacker() and Duel.GetAttackTarget() and Duel.GetAttackTarget():IsDefensePos()
end
-- 效果处理：若自身仍表侧表示且与效果有联系，则给自己注册下降400攻击力（e1）与贯穿伤害（e2，克隆自 e1）两个持续至回合结束的单体效果【真实缺陷：e1 误设 EFFECT_FLAG_CANNOT_DISABLE 且缺失 RESET_DISABLE，克隆出的 e2 同样受影响，违背官方 FAQ 18191】
function c63749102.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 直到回合结束时，这张卡的攻击力下降400，【真实缺陷：第25行误设 EFFECT_FLAG_CANNOT_DISABLE 且第27行缺少 +RESET_DISABLE，且第29行 e2（EFFECT_PIERCE）由 e1:Clone() 复制（其继承的 Value=-400 在 ocgcore/processor.cpp:3408 中无害，但禁用标志与重置缺陷会一并遗传给贯穿效果）】
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(-400)
		-- [Info/YGO401 真实缺陷] 依据官方 OCG FAQ 18191，仅作用于自身的怪兽攻守变化效果在怪兽效果被无效（如「技能抽取」「无限泡影」「效果遮蒙者」）时应失去适用且不再恢复。脚本第25行给 e1（EFFECT_UPDATE_ATTACK -400）设置了 EFFECT_FLAG_CANNOT_DISABLE，本行 SetReset 又缺少 +RESET_DISABLE，在 ocgcore/effect.cpp:76 与 card.cpp:1767 下既不会被 STATUS_DISABLED 无效，也不会被 RESET_DISABLE 移除；更严重的是第29行 e2（EFFECT_PIERCE）通过 e1:Clone() 复制了同一标志与重置参数，导致效果被无效后「降400攻」与「贯穿伤害」均错误保留。正确做法是移除第25行的 EFFECT_FLAG_CANNOT_DISABLE，并将本行改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)（最好与 e2 解耦或确认二者均随效果无效而重置）。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_PIERCE)
		c:RegisterEffect(e2)
	end
end
