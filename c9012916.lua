--ブラックフェザー・ドラゴン
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- ①：自己受到效果伤害的场合，作为代替给这张卡放置1个黑羽指示物。
-- ②：这张卡的攻击力下降这张卡的黑羽指示物数量×700。
-- ③：1回合1次，把这张卡的黑羽指示物全部取除，以对方场上1只表侧表示怪兽为对象才能发动。那只对方怪兽的攻击力下降取除的黑羽指示物数量×700，给与对方下降数值的伤害。
function c9012916.initial_effect(c)
	c:EnableCounterPermit(0x10)
	-- 同调召唤手续：调整＋调整以外的怪兽1只以上
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：自己受到效果伤害的场合，作为代替给这张卡放置1个黑羽指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_REPLACE_DAMAGE)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(1,0)
	e1:SetValue(c9012916.damval)
	c:RegisterEffect(e1)
	local e4=e1:Clone()
	e4:SetCode(EFFECT_NO_EFFECT_DAMAGE)
	c:RegisterEffect(e4)
	-- ②：这张卡的攻击力下降这张卡的黑羽指示物数量×700。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(c9012916.atkval)
	c:RegisterEffect(e2)
	-- ③：1回合1次，把这张卡的黑羽指示物全部取除，以对方场上1只表侧表示怪兽为对象才能发动。那只对方怪兽的攻击力下降取除的黑羽指示物数量×700，给与对方下降数值的伤害。【脚本缺陷 YGO402】本效果 e3 的 Operation 调用了 Duel.Damage，但未调用 e3:SetCategory(CATEGORY_DAMAGE)（亦缺少 CATEGORY_ATKCHANGE 与 SetOperationInfo），导致依赖效果分类判定的卡片无法正确识别本效果会造成效果伤害。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(9012916,0))  --"攻击下降"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCost(c9012916.cost)
	e3:SetTarget(c9012916.target)
	e3:SetOperation(c9012916.operation)
	c:RegisterEffect(e3)
end
c9012916.mentioned_counter={
	[0x10]=true,
}
-- 效果伤害代替处理函数：当受到的伤害包含效果伤害（REASON_EFFECT）时，给这张卡放置1个黑羽指示物并返回伤害值0，否则返回原伤害值。
function c9012916.damval(e,re,val,r,rp,rc)
	if bit.band(r,REASON_EFFECT)~=0 then
		e:GetHandler():AddCounter(0x10,1)
		return 0
	end
	return val
end
-- 攻击力修正数值计算函数：这张卡每有1个黑羽指示物，攻击力下降700。
function c9012916.atkval(e,c)
	return c:GetCounter(0x10)*-700
end
-- ③效果的发动代价函数：检查并取除这张卡上的全部黑羽指示物，同时将取除数量×700记录到效果标签中供效果处理阶段使用。
function c9012916.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetCounter(0x10)>0 end
	local ct=e:GetHandler():GetCounter(0x10)
	e:SetLabel(ct*700)
	e:GetHandler():RemoveCounter(tp,0x10,ct,REASON_COST)
end
-- ③效果的目标检查与取对象函数：校验或选择对方场上1只表侧表示且攻击力大于0的怪兽作为对象（注：chkc 转移校验仅判表侧表示未判攻击力大于0，与 chk==0 使用 aux.nzatk 略有差异）。
function c9012916.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	-- 发动条件检查：确认对方怪兽区存在至少1只表侧表示且攻击力大于0的怪兽（aux.nzatk）。
	if chk==0 then return Duel.IsExistingTarget(aux.nzatk,tp,0,LOCATION_MZONE,1,nil) end
	-- 向发动玩家提示选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家选择对方场上1只攻击力大于0的表侧表示怪兽作为效果对象。
	Duel.SelectTarget(tp,aux.nzatk,tp,0,LOCATION_MZONE,1,1,nil)
end
-- ③效果的处理函数：确认对象仍表侧存在且不受本效果免疫后，使其攻击力下降代价记录的数值，若未因天邪鬼等效果倒置增减，则给与对方实际下降数值（不超过原攻击力）的效果伤害。
function c9012916.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and not tc:IsImmuneToEffect(e) then
		local val=e:GetLabel()
		local atk=tc:GetAttack()
		-- 那只对方怪兽的攻击力下降取除的黑羽指示物数量×700。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-val)
		tc:RegisterEffect(e1)
		if tc:IsHasEffect(EFFECT_REVERSE_UPDATE) then return end
		-- 若代价计算的下降值 val 大于对象原攻击力 atk，则给与对方原攻击力数值 atk 的效果伤害。【脚本缺陷 YGO402】所属发动型效果 e3 未设置 SetCategory(CATEGORY_DAMAGE)（也未在 target 中调用 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,...)），导致检出伤害分类的卡片（如部分反击陷阱、免伤诱发等）无法正确识别本效果含有造成伤害的处理；应在 e3 初始化时补充 e3:SetCategory(CATEGORY_DAMAGE)（及建议的 CATEGORY_ATKCHANGE）并在 target 中设置对应 OperationInfo。
		if val>atk then Duel.Damage(1-tp,atk,REASON_EFFECT)
		-- 否则（下降值不超过原攻击力），给与对方 val 数值的效果伤害（同样受所属效果 e3 缺少 CATEGORY_DAMAGE 的 YGO402 缺陷影响）。
		else Duel.Damage(1-tp,val,REASON_EFFECT) end
	end
end
