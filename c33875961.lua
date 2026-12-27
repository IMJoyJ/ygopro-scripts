--ダーク・カタパルター
-- 效果：
-- 自己的准备阶段时这张卡守备表示的场合，这张卡放置1个指示物。可以从自己墓地除外和指示物同数量的卡，破坏场上和除外的卡片数同数量的魔法·陷阱卡。之后这张卡的指示物全部取除。
function c33875961.initial_effect(c)
	c:EnableCounterPermit(0x28)
	-- 自己的准备阶段时这张卡守备表示的场合，这张卡放置1个指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(33875961,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c33875961.addccon)
	e1:SetTarget(c33875961.addct)
	e1:SetOperation(c33875961.addc)
	c:RegisterEffect(e1)
	-- 可以从自己墓地除外和指示物同数量的卡，破坏场上和除外的卡片数同数量的魔法·陷阱卡。之后这张卡的指示物全部取除。【脚本缺陷 YGO352】descost中第42行和第44行使用Card.IsAbleToRemove校验和选择代价卡，但第45行以REASON_COST执行Duel.Remove；大宇宙/灵摆/衍生物或代价除外限制下两者判定不同，应改用Card.IsAbleToRemoveAsCost。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(33875961,1))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCost(c33875961.descost)
	e2:SetTarget(c33875961.destg)
	e2:SetOperation(c33875961.desop)
	c:RegisterEffect(e2)
end
-- 放置指示物效果的发动条件addccon：当前为自己回合且自身处于守备表示。
function c33875961.addccon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家为自己且这张卡是守备表示。
	return Duel.GetTurnPlayer()==tp and e:GetHandler():IsDefensePos()
end
-- 放置指示物效果的目标函数addct：必发效果始终可发动，并登记放置1个0x28指示物的操作信息。
function c33875961.addct(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：将放置1个0x28类型的指示物。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x28)
end
-- 放置指示物效果的处理函数addc：若自身仍与该效果保持关联，则为自身放置1个0x28指示物。
function c33875961.addc(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		e:GetHandler():AddCounter(0x28,1)
	end
end
-- 破坏效果的代价函数descost：获取自身0x28指示物数量，从自己墓地选择并除外同等数量的卡。【脚本缺陷 YGO352】以REASON_COST除外时校验与选择函数应使用Card.IsAbleToRemoveAsCost而非Card.IsAbleToRemove。
function c33875961.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=e:GetHandler():GetCounter(0x28)
	-- 代价检查：确认指示物数量大于0，且自己墓地至少有同等数量可除外的卡。【脚本缺陷 YGO352】此处使用Card.IsAbleToRemove判定，但第45行以REASON_COST调用Duel.Remove；在存在不能作为代价除外的限制（或灵摆/衍生物/大宇宙等场景）下判定可能与实际代价支付不一致，应改为Card.IsAbleToRemoveAsCost。
	if chk==0 then return ct>0 and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,ct,nil) end
	-- 向自己发送选择提示信息：“请选择要除外的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让自己在墓地中选择与指示物数量相等的可除外卡。【脚本缺陷 YGO352】此处同样应配合REASON_COST改用Card.IsAbleToRemoveAsCost。
	local g=Duel.SelectMatchingCard(tp,Card.IsAbleToRemove,tp,LOCATION_GRAVE,0,ct,ct,nil)
	-- 将选中的墓地卡以表侧表示作为代价(REASON_COST)除外。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 过滤函数filter：判断卡片是否为魔法卡或陷阱卡。
function c33875961.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 破坏效果的目标函数destg：获取自身指示物数量，选择场上同等数量的魔法·陷阱卡作为对象并登记破坏操作信息。
function c33875961.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and c33875961.filter(chkc) end
	local ct=e:GetHandler():GetCounter(0x28)
	-- 发动检查：确认场上至少存在与当前指示物数量相等的可作为对象的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingTarget(c33875961.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,ct,nil) end
	-- 向自己发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在双方场上选择与指示物数量相等的魔法·陷阱卡作为效果对象。
	local g=Duel.SelectTarget(tp,c33875961.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,ct,ct,nil)
	-- 登记操作信息：破坏所选中的魔法·陷阱卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,ct,0,0)
end
-- 破坏效果的处理函数desop：若对象卡全部仍与该效果保持关联则将其破坏，随后取除自身全部0x28指示物。
function c33875961.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的全部对象卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if g:FilterCount(Card.IsRelateToEffect,nil,e)==g:GetCount() then
		-- 以效果原因破坏选中的全部魔法·陷阱卡对象。
		Duel.Destroy(g,REASON_EFFECT)
	end
	local ct=e:GetHandler():GetCounter(0x28)
	e:GetHandler():RemoveCounter(tp,0x28,ct,REASON_EFFECT)
end
