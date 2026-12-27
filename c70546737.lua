--アンブラル・ウィル・オ・ザ・ウィスプ
-- 效果：
-- 这张卡召唤·特殊召唤成功时，选择这张卡以外的自己的场上·墓地1只名字带有「阴影」的怪兽才能发动。这张卡的等级变成和选择的怪兽的等级相同。此外，场上表侧攻击表示存在的这张卡被战斗破坏送去墓地时，把让这张卡破坏的怪兽破坏。
function c70546737.initial_effect(c)
	-- 这张卡召唤·特殊召唤成功时，选择这张卡以外的自己的场上·墓地1只名字带有「阴影」的怪兽才能发动。这张卡的等级变成和选择的怪兽的等级相同。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(70546737,0))  --"等级变化"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c70546737.lvtg)
	e1:SetOperation(c70546737.lvop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 此外，场上表侧攻击表示存在的这张卡被战斗破坏送去墓地时，把让这张卡破坏的怪兽破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(70546737,1))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetCondition(c70546737.descon)
	e3:SetTarget(c70546737.destg)
	e3:SetOperation(c70546737.desop)
	c:RegisterEffect(e3)
end
-- 定义等级复制效果的对象过滤函数filter：筛选字段为「阴影」、等级1以上且与本卡当前等级不同，位于场上表侧表示或墓地的怪兽。
function c70546737.filter(c,clv)
	return c:IsSetCard(0x87) and c:IsLevelAbove(1) and not c:IsLevel(clv)
		and ((c:IsLocation(LOCATION_MZONE) and c:IsFaceup()) or c:IsLocation(LOCATION_GRAVE))
end
-- 定义①②效果的目标检查函数lvtg：校验对象合法性（chkc缺少显式自身排除见id 5诊断），确认除本卡外自己场上或墓地存在符合filter条件的怪兽并选择1只作为对象。
function c70546737.lvtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【轻微不一致 / YGO304】对象转移校验chkc缺少显式的自身排除chkc~=e:GetHandler()，与同函数Duel.IsExistingTarget/Duel.SelectTarget排除e:GetHandler()的写法不完全一致。实际影响：因filter中检查了c:IsLevelAbove(1) and not c:IsLevel(clv)（clv为本卡当前等级），只要本卡等级>=1，转移对象至本卡自身在运行时仍会被拦截；但仍建议补上chkc~=e:GetHandler()以保持逻辑严谨一致。
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE+LOCATION_GRAVE) and c70546737.filter(chkc,e:GetHandler():GetLevel()) end
	-- 发动合法性检查：确认自己场上或墓地存在至少1只除本卡以外、可成为对象且符合filter条件的「阴影」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c70546737.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,e:GetHandler(),e:GetHandler():GetLevel()) end
	-- 向自己发送选择提示：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己场上或墓地选择1只除本卡以外的符合filter条件的「阴影」怪兽作为效果对象。
	Duel.SelectTarget(tp,c70546737.filter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,1,e:GetHandler(),e:GetHandler():GetLevel())
end
-- 定义①②效果的处理函数lvop：若本卡表侧表示在场且对象仍与效果关联（在怪兽区须保持表侧表示），将本卡等级变为与对象怪兽当前等级相同。
function c70546737.lvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本效果指定的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and c:IsFaceup() and tc:IsRelateToEffect(e)
		and (not tc:IsLocation(LOCATION_MZONE) or tc:IsFaceup()) then
		-- 这张卡的等级变成和选择的怪兽的等级相同。（向本卡注册单卡等级变化永续效果，重置条件包含离场/里侧/效果无效）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(tc:GetLevel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- 定义③效果的发动条件descon：确认本卡战斗破坏前的表示形式为表侧攻击表示，且因战斗破坏而位于墓地。
function c70546737.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:GetBattlePosition()==POS_FACEUP_ATTACK and c:IsLocation(LOCATION_GRAVE) and c:IsReason(REASON_BATTLE)
end
-- 定义③效果的目标检查函数destg：必发效果（chk==0恒为true），获取破坏本卡的怪兽并登记为广义对象及破坏操作信息。
function c70546737.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local rc=e:GetHandler():GetReasonCard()
	-- 将导致本卡战斗破坏的怪兽rc设置为本次连锁的关联对象（不取对象效果的广义对象记录）。
	Duel.SetTargetCard(rc)
	-- 设置连锁操作信息：声明本次效果将破坏怪兽rc。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,rc,1,0,0)
end
-- 定义③效果的处理函数desop：获取导致本卡战破的怪兽rc，若仍与本效果有联系则将其以效果破坏。
function c70546737.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁关联的战斗破坏者怪兽rc。
	local rc=Duel.GetFirstTarget()
	if rc:IsRelateToEffect(e) then
		-- 将怪兽rc以效果破坏。
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
