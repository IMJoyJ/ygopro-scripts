--ニュート
-- 效果：
-- ①：这张卡反转的场合发动。这张卡的攻击力·守备力上升500。
-- ②：这张卡被战斗破坏的场合发动。让把这张卡破坏的怪兽的攻击力·守备力下降500。
function c78636495.initial_effect(c)
	-- 对应效果原文：“①：这张卡反转的场合发动。这张卡的攻击力·守备力上升500。”（注：第25-26行自身攻防变更效果误设了 EFFECT_FLAG_CANNOT_DISABLE 且漏掉 RESET_DISABLE，违背官方 FAQ 18191，详见第26行诊断。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(78636495,0))  --"攻守上升500"
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e1:SetOperation(c78636495.operation)
	c:RegisterEffect(e1)
	-- 对应效果原文：“②：这张卡被战斗破坏的场合发动。让把这张卡破坏的怪兽的攻击力·守备力下降500。”（注：该效果施加在破坏这张卡的另一只怪兽 tc 上，并非仅适用 tc 自身的效果，因此 desop 中保留 EFFECT_FLAG_CANNOT_DISABLE 且不加 RESET_DISABLE 是正确的。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(78636495,1))  --"攻守下降500"
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetOperation(c78636495.desop)
	c:RegisterEffect(e2)
end
-- 效果①的处理函数：为这张卡自身注册攻击力和守备力各上升500的效果（另注：缺少 c:IsRelateToEffect(e) and c:IsFaceup() 的常规校验，且存在 YGO401 缺陷，详见第26行诊断）。
function c78636495.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 对应效果原文：“这张卡的攻击力·守备力上升500。”（创建仅作用于自身的 EFFECT_UPDATE_ATTACK +500 效果并克隆给守备力；存在 YGO401 缺陷，见第26行诊断。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	-- 【真实缺陷 / YGO401】这是怪兽反转效果赋予自身的攻防上升效果（仅适用自身），但第25行设置了 EFFECT_FLAG_CANNOT_DISABLE，第26行仅设置了 RESET_EVENT+RESETS_STANDARD 而漏掉 RESET_DISABLE。按官方 OCG FAQ 18191，仅作用于自身的怪兽攻防增减效果在该怪兽效果被无效时（如无限泡影、效果遮蒙者、技能抽取）必须失效，且无效结束后也不再恢复；当前写法会导致效果被无效后+500/+500依然保留。正确思路：删除第25行 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)，并将第26行改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)（克隆出的 e2 会自动继承）。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(500)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e2)
end
-- 效果②的处理函数：找出战斗破坏这张卡的另一只怪兽，若其仍与本次战斗关联，则使其攻击力·守备力各下降500。
function c78636495.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 先取本次战斗的攻击怪兽作为战斗对象候选。
	local tc=Duel.GetAttacker()
	-- 若攻击怪兽就是这张卡自身，则改取攻击对象怪兽，从而得到把这张卡战斗破坏的对方怪兽。
	if c==tc then tc=Duel.GetAttackTarget() end
	if not tc:IsRelateToBattle() then return end
	-- 对应效果原文：“让把这张卡破坏的怪兽的攻击力·守备力下降500。”（创建施加在破坏者 tc 上的 EFFECT_UPDATE_ATTACK -500 效果并克隆给守备力；因施加于其他怪兽，保留 EFFECT_FLAG_CANNOT_DISABLE 且不加 RESET_DISABLE 符合裁定。）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(-500)
	tc:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	tc:RegisterEffect(e2)
end
