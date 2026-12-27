--暗黒界の雷
-- 效果：
-- ①：以场上盖放的1张卡为对象才能发动。那张盖放的卡破坏。那之后，选自己1张手卡丢弃。
function c93554166.initial_effect(c)
	-- ①：以场上盖放的1张卡为对象才能发动。那张盖放的卡破坏。那之后，选自己1张手卡丢弃。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c93554166.target)
	e1:SetOperation(c93554166.activate)
	c:RegisterEffect(e1)
end
-- 可选对象卡片过滤函数：判定卡片是否为里侧表示（盖放）。
function c93554166.filter(c)
	return c:IsFacedown()
end
-- 效果①的目标处理函数：校验并选择场上除自身外的1张盖放卡作为对象，同时确认手卡数量满足丢弃要求并设置操作信息。
function c93554166.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [诊断确认/YGO304-真缺陷] 对象转移校验分支 `if chkc then` 仅检查了 chkc:IsOnField() and c93554166.filter(chkc)，缺少排除自身条件 `chkc~=e:GetHandler()`，与同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除自身不一致；影响：暗迁士等转移对象效果在理论/规则校验一致性上可能试图将对象转移到本卡自身，正确思路：补全为 `if chkc then return chkc:IsOnField() and chkc~=e:GetHandler() and c93554166.filter(chkc) end`。
	if chkc then return chkc:IsOnField() and c93554166.filter(chkc) end
	-- 发动校验之一：检查双方场上除本卡自身外是否存在至少1张可成为对象的里侧盖放卡。
	if chk==0 then return Duel.IsExistingTarget(c93554166.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler())
		-- 发动校验之二：检查自己手卡中除正在发动的本卡外是否至少有1张手卡。
		and Duel.GetMatchingGroupCount(aux.TRUE,tp,LOCATION_HAND,0,e:GetHandler())>0 end
	-- 向控制者 tp 发送选择要破坏的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让控制者 tp 从双方场上除本卡自身外选择1张盖放的卡作为破坏对象。
	local g=Duel.SelectTarget(tp,c93554166.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 设置当前连锁的破坏操作信息：预计破坏所选对象 g 中的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	-- 设置当前连锁的自己丢弃手卡操作信息：预计让 tp 丢弃1张手卡。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- 效果①的效果处理函数：若对象卡仍为里侧且与效果关联则破坏之，随后若自己有手卡则中断效果并丢弃1张手卡。
function c93554166.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象卡 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() and tc:IsRelateToEffect(e) then
		-- 以效果原因破坏对象卡 tc。
		Duel.Destroy(tc,REASON_EFFECT)
		-- 检查破坏后控制者 tp 的手卡数量是否大于0。
		if Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)>0 then
			-- 中断当前效果，使之后的丢弃手卡与前面的破坏视为不同时处理（对应卡文「那之后」）。
			Duel.BreakEffect()
			-- 让控制者 tp 以效果丢弃原因选择并丢弃自己1张手卡。
			Duel.DiscardHand(tp,aux.TRUE,1,1,REASON_EFFECT+REASON_DISCARD)
		end
	end
end
