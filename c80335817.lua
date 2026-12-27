--刻剣の魔術師
-- 效果：
-- ←2 【灵摆】 2→
-- ①：只要这张卡在灵摆区域存在，1回合1次，自己场上的灵摆怪兽不会被对方的效果破坏。
-- 【怪兽效果】
-- ①：只让手卡的这张卡灵摆召唤成功时才能发动。这张卡的攻击力变成原本攻击力的2倍。
-- ②：1回合1次，以场上1只怪兽为对象才能发动。那只怪兽和场上的这张卡直到下次的自己准备阶段除外。
local s,id,o=GetID()
-- 初始化卡片效果：添加灵摆属性，并注册灵摆效果①、怪兽效果①及怪兽效果②
function c80335817.initial_effect(c)
	-- 为这张卡添加灵摆怪兽属性及灵摆发动/灵摆召唤相关基础效果
	aux.EnablePendulumAttribute(c)
	-- ①：只要这张卡在灵摆区域存在，1回合1次，自己场上的灵摆怪兽不会被对方的效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e2:SetRange(LOCATION_PZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetCountLimit(1)
	e2:SetTarget(c80335817.indtg)
	e2:SetValue(c80335817.indval)
	c:RegisterEffect(e2)
	-- ①：只让手卡的这张卡灵摆召唤成功时才能发动。这张卡的攻击力变成原本攻击力的2倍。（真实缺陷：e3 误加了 EFFECT_FLAG_CARD_TARGET 属性，但该效果并不取对象且未定义 SetTarget/SelectTarget，会导致引擎将其错误视为取对象效果）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(c80335817.atkcon)
	e3:SetOperation(c80335817.atkop)
	c:RegisterEffect(e3)
	-- ②：1回合1次，以场上1只怪兽为对象才能发动。那只怪兽和场上的这张卡直到下次的自己准备阶段除外。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1)
	e4:SetTarget(c80335817.rmtg)
	e4:SetOperation(c80335817.rmop)
	c:RegisterEffect(e4)
end
-- 灵摆效果①的目标过滤：仅适用自己场上的灵摆怪兽
function c80335817.indtg(e,c)
	return c:IsType(TYPE_PENDULUM)
end
-- 灵摆效果①的免破判定：仅在破坏原因为效果破坏且由对方玩家造成时生效
function c80335817.indval(e,re,r,rp)
	return bit.band(r,REASON_EFFECT)~=0 and rp==1-e:GetHandlerPlayer()
end
-- 怪兽效果①的发动条件：当且仅当特殊召唤成功的怪兽只有从手卡灵摆召唤的这张卡自身1只时满足
function c80335817.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return eg:GetCount()==1 and eg:GetFirst()==c
		and c:IsSummonType(SUMMON_TYPE_PENDULUM) and c:IsPreviousLocation(LOCATION_HAND)
end
-- 怪兽效果①的处理：这张卡仍在场上表侧表示且与效果关联时，将其攻击力设为当前原本攻击力的2倍
function c80335817.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力变成原本攻击力的2倍。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(c:GetBaseAttack()*2)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- 怪兽效果②的发动检查与取对象：验证自己能除外且场上存在除自身外可除外的怪兽作为对象
function c80335817.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验（真实缺陷 YGO304）：if chkc 分支漏写 chkc~=e:GetHandler() 排除自身，与同函数 IsExistingTarget/SelectTarget 排除自身不一致；当对方发动暗迁士等转移对象的效果时，可能错误地将对象转移至「刻剑之魔术师」自身，应补充 and chkc~=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsAbleToRemove() end
	if chk==0 then return e:GetHandler():IsAbleToRemove()
		-- 检查场上是否存在至少1只除这张卡自身外可成为对象且可除外的怪兽
		and Duel.IsExistingTarget(Card.IsAbleToRemove,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 提示自己玩家选择要除外的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 选择场上除这张卡自身外的1只可除外怪兽作为对象
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
	g:AddCard(e:GetHandler())
	-- 登记操作信息：预计将对象怪兽和这张卡共2张卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,2,0,0)
end
-- 怪兽效果②的处理：将这张卡与对象怪兽暂时除外，并登记下次自己准备阶段返回场上的延迟效果
function c80335817.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
	local g=Group.FromCards(c,tc)
	-- 将这张卡和对象怪兽一起暂时除外（REASON_TEMPORARY）
	if Duel.Remove(g,0,REASON_EFFECT+REASON_TEMPORARY)~=0 then
		-- 获取实际被暂时除外的卡片组
		local og=Duel.GetOperatedGroup()
		if c:GetOriginalCode()~=id then
			og:RemoveCard(c)
		end
		local oc=og:GetFirst()
		while oc do
			oc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,0,1)
			oc=og:GetNext()
		end
		og:KeepAlive()
		-- 那只怪兽和场上的这张卡直到下次的自己准备阶段除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN)
		e1:SetCountLimit(1)
		e1:SetLabelObject(og)
		e1:SetCondition(c80335817.retcon)
		e1:SetOperation(c80335817.retop)
		-- 注册到决斗区域的持续延迟效果，用于在下次自己准备阶段将除外的怪兽返回场上
		Duel.RegisterEffect(e1,tp)
	end
end
-- 返场过滤函数：检查卡片是否仍带有本次暂时除外登记的标记
function c80335817.retfilter(c)
	return c:GetFlagEffect(80335817)~=0
end
-- 返场触发条件：仅在自己的回合触发
function c80335817.retcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为效果发动者 tp
	return Duel.GetTurnPlayer()==tp
end
-- 返场处理函数：找出仍带标记的被除外怪兽；若2只原本控制者相同且该玩家怪兽区仅剩1个空位，则由 tp 选择其中1只先返场，再尝试返回其余怪兽
function c80335817.retop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local sg=g:Filter(c80335817.retfilter,nil)
	if sg:GetCount()>1 and sg:GetClassCount(Card.GetPreviousControler)==1 then
		-- 获取该组怪兽原本控制者场上的可用怪兽区空位数
		local ft=Duel.GetLocationCount(sg:GetFirst():GetPreviousControler(),LOCATION_MZONE)
		if ft==1 then
			-- 提示自己玩家选择要回到场上的卡
			Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(80335817,0))  --"请选择要回到场上的卡"
			local tc=sg:Select(tp,1,1,nil):GetFirst()
			-- 将玩家选中的怪兽返回到原本的场上
			Duel.ReturnToField(tc)
			sg:RemoveCard(tc)
		end
	end
	local tc=sg:GetFirst()
	while tc do
		-- 将其余仍带标记的怪兽依次返回到原本的场上
		Duel.ReturnToField(tc)
		tc=sg:GetNext()
	end
end
