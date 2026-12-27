--捕食植物フライ・ヘル
-- 效果：
-- ①：1回合1次，以对方场上1只表侧表示怪兽为对象才能发动。给那只怪兽放置1个捕食指示物。有捕食指示物放置的2星以上的怪兽的等级变成1星。
-- ②：这张卡和持有这张卡的等级以下的等级的怪兽进行战斗的伤害步骤开始时才能发动。那只怪兽破坏。那之后，这张卡的等级上升破坏的那只怪兽的原本等级数值。
function c96622984.initial_effect(c)
	-- ①：1回合1次，以对方场上1只表侧表示怪兽为对象才能发动。给那只怪兽放置1个捕食指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(96622984,0))
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c96622984.target)
	e1:SetOperation(c96622984.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡和持有这张卡的等级以下的等级的怪兽进行战斗的伤害步骤开始时才能发动。那只怪兽破坏。那之后，这张卡的等级上升破坏的那只怪兽的原本等级数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(96622984,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetTarget(c96622984.destg)
	e2:SetOperation(c96622984.desop)
	c:RegisterEffect(e2)
end
c96622984.mentioned_counter={
	[0x1041]=true,
}
-- 效果①的目标函数：校验并选择对方怪兽区1只可放置捕食指示物（0x1041）的表侧表示怪兽作为对象（注意第29行 chkc 校验缺少位置限定）
function c96622984.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷 YGO304】对象转移校验缺少位置限定：此处仅校验 chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1041,1)，未与同函数 Duel.IsExistingTarget/SelectTarget 的 LOCATION_MZONE 保持一致。当暗迁士等转移对象效果触发时，可能将对象非法转移到对方魔法与陷阱区域等非怪兽区中能放置指示物的卡片上。正确写法应补充 chkc:IsLocation(LOCATION_MZONE)（即 return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1041,1)）。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1041,1) end
	-- 发动校验：检查对方怪兽区域是否存在至少1只可以成为对象且能放置1个捕食指示物（0x1041）的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1041,1) end
	-- 向控制者发送选择提示：“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选择对方怪兽区域1只能放置1个捕食指示物（0x1041）的怪兽作为效果对象
	Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x1041,1)
end
-- 效果①的处理函数：若对象仍与效果关联则放置1个捕食指示物，若其等级在2星以上则附加有指示物期间等级变为1星的效果
function c96622984.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果①发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:AddCounter(0x1041,1) and tc:IsLevelAbove(2) then
		-- 有捕食指示物放置的2星以上的怪兽的等级变成1星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCondition(c96622984.lvcon)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
	end
end
-- 等级变化效果的适用条件：检查受影响怪兽上是否仍有捕食指示物（0x1041）
function c96622984.lvcon(e)
	return e:GetHandler():GetCounter(0x1041)>0
end
-- 效果②的目标函数：检查战斗对象是否为表侧表示且等级不高于这张卡当前等级，并登记破坏操作信息
function c96622984.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	if chk==0 then return tc and tc:IsFaceup() and tc:IsLevelBelow(c:GetLevel()) end
	-- 登记将战斗对象怪兽破坏的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,tc,1,0,0)
end
-- 效果②的处理函数：若战斗对象仍与战斗关联则将其效果破坏，破坏成功后中断时点并使这张卡等级上升其原本等级数值
function c96622984.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	-- 检查战斗对象仍与本次战斗关联，并将其作为效果破坏且确认破坏数量大于0
	if tc:IsRelateToBattle() and Duel.Destroy(tc,REASON_EFFECT)>0 then
		-- 中断当前效果处理，使之后的等级上升视为与破坏不同时处理
		Duel.BreakEffect()
		-- 那之后，这张卡的等级上升破坏的那只怪兽的原本等级数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_LEVEL)
		e1:SetValue(tc:GetOriginalLevel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
