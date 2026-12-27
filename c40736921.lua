--心鎮壷のレプリカ
-- 效果：
-- 选择场上盖放的1张魔法·陷阱卡发动。只要这张卡在场上存在，选择的卡不能发动。不能对应这张卡的发动把魔法·陷阱·效果怪兽的效果发动。
function c40736921.initial_effect(c)
	-- 选择场上盖放的1张魔法·陷阱卡发动。不能对应这张卡的发动把魔法·陷阱·效果怪兽的效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c40736921.target)
	e1:SetOperation(c40736921.operation)
	c:RegisterEffect(e1)
	-- 只要这张卡在场上存在，选择的卡不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_TARGET)
	e2:SetCode(EFFECT_CANNOT_TRIGGER)
	e2:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e2)
end
-- 效果的目标处理函数：检查转对象校验与发动条件，选择场上除这张卡以外的1张里侧表示魔法·陷阱卡作为对象，并限制双方不能对应本卡发动进行连锁。
function c40736921.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验缺少自身排除（chkc~=e:GetHandler()），与同函数 chk==0 及 SelectTarget 中排除 e:GetHandler() 不一致；若存在转对象效果（如暗迁士）可能会尝试将对象转移至本卡自身。应补写为：if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsFacedown() and chkc~=e:GetHandler() end。
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsFacedown() end
	-- 检查双方魔法·陷阱区除这张卡以外是否存在至少1张里侧表示且可成为对象的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFacedown,tp,LOCATION_SZONE,LOCATION_SZONE,1,e:GetHandler()) end
	-- 向自己玩家发送选择提示：“请选择一张盖放的魔法·陷阱卡”。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(40736921,0))  --"请选择一张盖放的魔法·陷阱卡"
	-- 让自己玩家选择双方魔法·陷阱区除这张卡以外的1张里侧表示卡作为效果对象。
	local g=Duel.SelectTarget(tp,Card.IsFacedown,tp,LOCATION_SZONE,LOCATION_SZONE,1,1,e:GetHandler())
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 在发动魔法·陷阱卡时设置连锁限制，禁止双方对应这张卡的发动把魔法·陷阱·效果怪兽的效果发动。
		Duel.SetChainLimit(aux.FALSE)
	end
end
-- 效果的结算处理函数：若此卡与对象卡均仍与效果关联且对象卡仍为里侧表示，则将对象卡设为本卡的持续对象。
function c40736921.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁取对象的那张盖放魔法·陷阱卡。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFacedown() and tc:IsRelateToEffect(e) then
		c:SetCardTarget(tc)
	end
end
