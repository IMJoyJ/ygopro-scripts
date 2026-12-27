--捕食植物プテロペンテス
-- 效果：
-- ①：这张卡给与对方战斗伤害时，以对方场上1只表侧表示怪兽为对象才能发动。给那只怪兽放置1个捕食指示物。有捕食指示物放置的2星以上的怪兽的等级变成1星。
-- ②：1回合1次，以持有这张卡的等级以下的等级的对方场上1只怪兽为对象才能发动。那只怪兽的控制权直到结束阶段得到。
function c26308721.initial_effect(c)
	-- ①：这张卡给与对方战斗伤害时，以对方场上1只表侧表示怪兽为对象才能发动。给那只怪兽放置1个捕食指示物。有捕食指示物放置的2星以上的怪兽的等级变成1星。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(26308721,0))
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_BATTLE_DAMAGE)
	e1:SetCondition(c26308721.ctcon1)
	e1:SetTarget(c26308721.cttg1)
	e1:SetOperation(c26308721.ctop1)
	c:RegisterEffect(e1)
	-- ②：1回合1次，以持有这张卡的等级以下的等级的对方场上1只怪兽为对象才能发动。那只怪兽的控制权直到结束阶段得到。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(26308721,1))
	e2:SetCategory(CATEGORY_CONTROL)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c26308721.cttg2)
	e2:SetOperation(c26308721.ctop2)
	c:RegisterEffect(e2)
end
c26308721.mentioned_counter={
	[0x1041]=true,
}
-- 检查承受战斗伤害的玩家 ep 不是自己 tp（即确认是这张卡给与对方战斗伤害）。
function c26308721.ctcon1(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- ①效果的对象检查与选择函数：验证并选取对方场上1只可放置捕食指示物的表侧表示怪兽作为对象。
function c26308721.cttg1(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真实缺陷/YGO304] chkc 校验缺少 chkc:IsLocation(LOCATION_MZONE)，与同函数 Duel.IsExistingTarget 限定的对方怪兽区不一致；ocgcore 中 IsCanAddCounter 未传 location 时仅检查 LOCATION_ONFIELD 且为表侧，而捕食指示物(0x1041)带 COUNTER_WITHOUT_PERMIT 位，可被放在任意表侧魔陷卡上，导致暗迁士等转移对象效果可能非法转至对方魔陷区表侧卡。正确写法应补充 chkc:IsLocation(LOCATION_MZONE)。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1041,1) end
	-- 检查对方怪兽区是否存在至少1只可放置1个捕食指示物(0x1041)的表侧表示怪兽作为对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1041,1) end
	-- 向自己发送提示信息，要求选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让自己在对方怪兽区选择1只可放置1个捕食指示物的表侧表示怪兽并设为连锁对象。
	Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x1041,1)
end
-- ①效果的处理函数：若对象仍与效果有关联，则放置1个捕食指示物；若其当前等级大于1，则附加在指示物存在期间将其等级变为1的效果。
function c26308721.ctop1(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果发动时所选的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:AddCounter(0x1041,1) and tc:GetLevel()>1 then
		-- 有捕食指示物放置的2星以上的怪兽的等级变成1星。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetCondition(c26308721.lvcon)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
	end
end
-- 等级变化效果的适用条件：仅当该怪兽身上仍存在捕食指示物(0x1041)时生效。
function c26308721.lvcon(e)
	return e:GetHandler():GetCounter(0x1041)>0
end
-- ②效果的对象筛选函数：筛选表侧表示、等级在自身等级以下且控制权可以改变的怪兽。
function c26308721.ctfilter2(c,mc)
	return c:IsFaceup() and c:IsLevelBelow(mc:GetLevel()) and c:IsControlerCanBeChanged()
end
-- ②效果的对象检查与选择函数：校验并选取对方场上1只满足等级与控制权变更条件的表侧表示怪兽作为对象，并登记操作信息。
function c26308721.cttg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c26308721.ctfilter2(chkc,c) end
	-- 检查对方怪兽区是否存在至少1只满足 ctfilter2 条件的对象怪兽。
	if chk==0 then return Duel.IsExistingTarget(c26308721.ctfilter2,tp,0,LOCATION_MZONE,1,nil,c) end
	-- 向自己发送提示信息，要求选择要改变控制权的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 让自己在对方怪兽区选择1只满足条件的对象怪兽并设为连锁对象。
	local g=Duel.SelectTarget(tp,c26308721.ctfilter2,tp,0,LOCATION_MZONE,1,1,nil,c)
	-- 设置②效果的操作信息：将所选的1只怪兽作为改变控制权(CATEGORY_CONTROL)的预计对象。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,1,0,0)
end
-- ②效果的处理函数：若对象怪兽仍与效果有关联，则将其控制权暂时转移给自己直至结束阶段。
function c26308721.ctop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时所选的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽的控制权转移给自己(tp)，直到1次结束阶段(PHASE_END)时归还。
		Duel.GetControl(tc,tp,PHASE_END,1)
	end
end
