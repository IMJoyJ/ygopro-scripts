--霊魂鳥－伝鳩
-- 效果：
-- 这张卡不能特殊召唤。
-- ①：1回合1次，以这张卡以外的场上1只灵魂怪兽为对象才能发动。那只怪兽回到持有者手卡。
-- ②：这张卡召唤·反转的回合的结束阶段发动。这张卡回到持有者手卡。
function c92200612.initial_effect(c)
	-- ②：这张卡召唤·反转的回合的结束阶段发动。这张卡回到持有者手卡。
	aux.EnableSpiritReturn(c,EVENT_SUMMON_SUCCESS,EVENT_FLIP)
	-- 这张卡不能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为 aux.FALSE，完全禁止特殊召唤
	e1:SetValue(aux.FALSE)
	c:RegisterEffect(e1)
	-- ①：1回合1次，以这张卡以外的场上1只灵魂怪兽为对象才能发动。那只怪兽回到持有者手卡。（缺陷：chkc 校验漏排自身，见第29行诊断）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92200612,0))
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1)
	e2:SetTarget(c92200612.thtg)
	e2:SetOperation(c92200612.thop)
	c:RegisterEffect(e2)
end
-- 过滤条件：检查卡片是否是灵魂怪兽且可以返回手卡
function c92200612.cfilter(c)
	return c:IsType(TYPE_SPIRIT) and c:IsAbleToHand()
end
-- ①效果发动时处理：校验对象转移条件、检查场上是否存在除自身外可回手卡的灵魂怪兽，选取 1 只为对象并声明回手卡操作信息
function c92200612.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 YGO304】对象转移校验 `if chkc then` 缺少自身排除条件 `chkc~=e:GetHandler()`，与卡文「以这张卡以外的场上1只灵魂怪兽为对象」以及同函数下方 IsExistingTarget/SelectTarget 排除自身不一致；若受到「暗迁士」等转移对象效果影响，对象可能被非法转移至本卡自身。正确写法：if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc~=e:GetHandler() and c92200612.cfilter(chkc) end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c92200612.cfilter(chkc) end
	-- 发动合法性检查（chk==0）：确认双方怪兽区存在至少 1 只除本卡以外的满足 cfilter 的灵魂怪兽可成为对象
	if chk==0 then return Duel.IsExistingTarget(c92200612.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler()) end
	-- 向玩家发送提示消息：请选择要返回手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从双方怪兽区选择 1 只除本卡以外的灵魂怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c92200612.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,e:GetHandler())
	-- 设置操作信息：预计将目标怪兽返回持有者手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ①效果处理：若对象怪兽仍与当前效果关联，则将其返回持有者手卡
function c92200612.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽 tc 以效果原因返回持有者手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
