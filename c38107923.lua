--ダーク・ネフティス
-- 效果：
-- 自己的主要阶段时自己墓地的暗属性怪兽是3只以上的场合，可以通过把那之内2只从游戏中除外，这张卡从手卡送去墓地。下次的自己的准备阶段时，这个效果送去墓地的这张卡从墓地特殊召唤。此外，这张卡特殊召唤成功时，选择场上1张魔法·陷阱卡破坏。
function c38107923.initial_effect(c)
	-- 自己的主要阶段时自己墓地的暗属性怪兽是3只以上的场合，可以通过把那之内2只从游戏中除外，这张卡从手卡送去墓地。（【脚本缺陷/YGO402】效果e1未设置e1:SetCategory(CATEGORY_TOGRAVE)，虽在tgtg中设置了SetOperationInfo，但直接检查Effect.IsHasCategory等判定会漏判）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(38107923,0))  --"送去墓地"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c38107923.tgcon)
	e1:SetCost(c38107923.tgcost)
	e1:SetTarget(c38107923.tgtg)
	e1:SetOperation(c38107923.tgop)
	c:RegisterEffect(e1)
	-- 下次的自己的准备阶段时，这个效果送去墓地的这张卡从墓地特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(38107923,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCondition(c38107923.spcon)
	e2:SetTarget(c38107923.sptg)
	e2:SetOperation(c38107923.spop)
	c:RegisterEffect(e2)
	-- 此外，这张卡特殊召唤成功时，选择场上1张魔法·陷阱卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(38107923,2))  --"魔法·陷阱卡破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetTarget(c38107923.destg)
	e3:SetOperation(c38107923.desop)
	c:RegisterEffect(e3)
end
-- e1的发动条件：检测自己墓地暗属性怪兽数量是否达到3只以上。
function c38107923.tgcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地是否存在至少3只暗属性怪兽。
	return Duel.IsExistingMatchingCard(Card.IsAttribute,tp,LOCATION_GRAVE,0,3,nil,ATTRIBUTE_DARK)
end
-- 代价过滤函数：筛选可以作为代价除外的暗属性怪兽。
function c38107923.costfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToRemoveAsCost()
end
-- e1的发动代价：确认并从自己墓地选择2只暗属性怪兽除外。
function c38107923.tgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少2只可作为代价除外的暗属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c38107923.costfilter,tp,LOCATION_GRAVE,0,2,nil) end
	-- 向自己发送选择除外卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己从自己墓地选择2只符合条件的暗属性怪兽。
	local g=Duel.SelectMatchingCard(tp,c38107923.costfilter,tp,LOCATION_GRAVE,0,2,2,nil)
	-- 将选中的2只暗属性怪兽表侧表示除外作为代价。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- e1的目标函数：确认这张卡可以送去墓地并设置操作信息。
function c38107923.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGrave() end
	-- 登记当前连锁将要把这张卡送去墓地的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,e:GetHandler(),1,0,0)
end
-- e1的处理函数：若这张卡仍与效果关联则送去墓地，并登记用于下个自己准备阶段苏生的标记。
function c38107923.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 以效果原因将这张卡从手卡送去墓地。【脚本缺陷/YGO402】效果e1的初始化缺少e1:SetCategory(CATEGORY_TOGRAVE)，虽然tgtg已调用Duel.SetOperationInfo，但依赖e:GetCategory()/IsHasCategory的判定无法识别该效果含送去墓地分类，应补上e1:SetCategory(CATEGORY_TOGRAVE)。
		Duel.SendtoGrave(c,REASON_EFFECT)
		c:RegisterFlagEffect(38107923,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,0,1)
	end
end
-- e2的发动条件：确认不在送去墓地的同一回合、处于自己回合且持有e1登记的标记。
function c38107923.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判定当前回合数不同于这张卡送墓的回合数、当前是自己回合，且这张卡仍持有38107923标记。
	return c:GetTurnID()~=Duel.GetTurnCount() and tp==Duel.GetTurnPlayer() and c:GetFlagEffect(38107923)>0
end
-- e2的目标函数：必发效果，登记特殊召唤这张卡的操作信息并重置标记。
function c38107923.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 登记当前连锁将要特殊召唤这张卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	c:ResetFlagEffect(38107923)
end
-- e2的处理函数：若这张卡仍与效果关联则表侧表示特殊召唤。
function c38107923.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- e3的破坏对象过滤函数：判定卡片是否为魔法卡或陷阱卡。
function c38107923.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- e3的目标函数：取场上1张魔法·陷阱卡为对象并登记破坏操作信息。
function c38107923.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and c38107923.desfilter(chkc) end
	if chk==0 then return true end
	-- 向自己发送选择破坏卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从双方场上选择1张魔法·陷阱卡作为效果对象。
	local g=Duel.SelectTarget(tp,c38107923.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 登记当前连锁将要破坏所选卡片的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- e3的处理函数：若对象卡仍与效果关联则将其破坏。
function c38107923.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的破坏对象卡片。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果原因破坏该对象卡片。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
