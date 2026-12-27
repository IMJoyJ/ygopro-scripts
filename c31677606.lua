--黒白の波動
-- 效果：
-- 有同调怪兽在作为超量素材中的超量怪兽在场上存在的场合才能发动。选择场上1张卡从游戏中除外，从自己卡组抽1张卡。
function c31677606.initial_effect(c)
	-- 有同调怪兽在作为超量素材中的超量怪兽在场上存在的场合才能发动。选择场上1张卡从游戏中除外，从自己卡组抽1张卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCondition(c31677606.condition)
	e1:SetTarget(c31677606.target)
	e1:SetOperation(c31677606.activate)
	c:RegisterEffect(e1)
end
-- 过滤条件：筛选当前拥有超量素材（GetOverlayCount()>0）且素材中至少包含1只同调怪兽（TYPE_SYNCHRO）的超量怪兽
function c31677606.cfilter(c)
	return c:GetOverlayCount()>0 and c:GetOverlayGroup():IsExists(Card.IsType,1,nil,TYPE_SYNCHRO)
end
-- 发动条件：检查双方场上怪兽区是否存在满足cfilter条件的超量怪兽
function c31677606.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 在双方怪兽区（LOCATION_MZONE, LOCATION_MZONE）中检索至少1只满足cfilter条件的卡
	return Duel.IsExistingMatchingCard(c31677606.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- 目标过滤函数：检查该卡是否可以被除外（IsAbleToRemove）
function c31677606.filter(c)
	return c:IsAbleToRemove()
end
-- 效果对象检查与选择：支持对象转移校验chkc，并在chk==0时校验己方能否抽1张卡及场上是否存在这张卡以外可除外的卡
function c31677606.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验chkc时缺少排除自身条件（and chkc~=e:GetHandler()），与同函数chk==0及SelectTarget中排除e:GetHandler()不一致；在暗迁士等转移效果对象的场合可能错误放行将对象转移至发动中的本卡自身。建议补全为 chkc:IsOnField() and c31677606.filter(chkc) and chkc~=e:GetHandler()。
	if chkc then return chkc:IsOnField() and c31677606.filter(chkc) end
	-- 发动前检查：确认发动玩家tp当前可以效果抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1)
		-- 并且双方场上存在至少1张除这张卡自身（e:GetHandler()）以外的可除外卡片作为对象
		and Duel.IsExistingTarget(c31677606.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向发动玩家tp提示“请选择要除外的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让tp从双方场上选择1张除这张卡自身以外的可除外卡片作为效果对象
	local g=Duel.SelectTarget(tp,c31677606.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 设置连锁操作信息：声明将选中的卡片组g除外，数量为1
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
	-- 设置连锁操作信息：声明tp将从卡组抽1张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理：获取效果对象，若仍与效果有联系则将其表侧除外，成功除外后自己抽1张卡
function c31677606.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的唯一对象卡tc
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡tc存在、仍与当前效果有联系，并执行将其表侧表示（POS_FACEUP）以效果原因（REASON_EFFECT）除外，判断实际除外数量是否大于0
	if tc and tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 then
		-- 成功除外对象卡后，让发动玩家tp以效果原因（REASON_EFFECT）从卡组抽1张卡
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
