--心鎮壷
-- 效果：
-- 选择场上盖放的2张魔法·陷阱卡才能发动。只要这张卡在场上存在，选择的魔法·陷阱卡不能发动。
function c76515293.initial_effect(c)
	-- 以场上2张里侧表示的魔法·陷阱卡为对象才能把这张卡发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c76515293.target)
	e1:SetOperation(c76515293.operation)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，作为对象的魔法·陷阱卡不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_TARGET)
	e2:SetCode(EFFECT_CANNOT_TRIGGER)
	e2:SetRange(LOCATION_SZONE)
	c:RegisterEffect(e2)
end
-- 卡片发动时的对象函数：检查并选择场上（魔陷区）除自身外2张里侧表示的卡作为对象
function c76515293.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷（低风险边界）/YGO304】对象转移校验if chkc then缺少自身排除（chkc~=e:GetHandler()），与同函数下方IsExistingTarget和SelectTarget排除e:GetHandler()的参数不一致；常规情况下发动中的本卡为表侧表示已被IsFacedown()排除，但从严谨防暗迁士等转对象效果及规则一致性角度，应补上and chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsFacedown() end
	-- 发动前检查（chk==0）双方魔陷区是否存在除本卡自身外至少2张可成为对象的里侧表示卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsFacedown,tp,LOCATION_SZONE,LOCATION_SZONE,2,e:GetHandler()) end
	-- 向玩家tp发送提示消息：请选择里侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEDOWN)  --"请选择里侧表示的卡"
	-- 让玩家tp从双方魔陷区选择除本卡自身外2张里侧表示的卡作为对象
	Duel.SelectTarget(tp,Card.IsFacedown,tp,LOCATION_SZONE,LOCATION_SZONE,2,2,e:GetHandler())
end
-- 卡片发动时的处理函数：遍历目标卡组，为仍与效果有联系且仍为里侧表示的卡建立永续取对象关联
function c76515293.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁发动时指定的全部对象卡片组g
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local tc=g:GetFirst()
	while tc do
		if c:IsRelateToEffect(e) and tc:IsFacedown() and tc:IsRelateToEffect(e) then
			c:SetCardTarget(tc)
		end
		tc=g:GetNext()
	end
end
