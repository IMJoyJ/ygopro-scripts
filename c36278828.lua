--ヴェノム・サーペント
-- 效果：
-- 1回合只有1次，可以给对方场上1只怪兽放置1个毒指示物。
function c36278828.initial_effect(c)
	-- 1回合只有1次，可以给对方场上1只怪兽放置1个毒指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(36278828,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c36278828.target)
	e1:SetOperation(c36278828.operation)
	c:RegisterEffect(e1)
end
c36278828.mentioned_counter={
	[0x1009]=true,
}
-- ①效果的target函数：检查并选择对方怪兽区域1只可放置毒指示物的怪兽作为对象
function c36278828.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- [真缺陷/YGO304] 对象转移校验缺少位置限定 chkc:IsLocation(LOCATION_MZONE)，与下方 Duel.IsExistingTarget/SelectTarget 限定的对方怪兽区域不一致；若对方魔陷区存在可放置毒指示物的表侧卡片，「暗迁士」等转对象效果可能非法将对象转移至对方魔陷区（应补上 chkc:IsLocation(LOCATION_MZONE)）
	if chkc then return chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1009,1) end
	-- 发动检测：对方怪兽区域是否存在至少1只可成为对象且可放置1个毒指示物的怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1009,1) end
	-- 向自己玩家发送提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从对方怪兽区域选择1只可放置1个毒指示物的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x1009,1)
	-- 登记操作信息：将放置1个指示物
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
-- ①效果的operation函数：为对象怪兽放置1个毒指示物，若其攻击力因此从大于0变为0则触发自定义事件（蛇毒沼泽等）
function c36278828.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的目标怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsCanAddCounter(0x1009,1) then
		local atk=tc:GetAttack()
		tc:AddCounter(0x1009,1)
		if atk>0 and tc:IsAttack(0) then
			-- 触发自定义事件 EVENT_CUSTOM+54306223，用于通知「蛇毒沼泽」等卡片因毒指示物使怪兽攻击力变为0
			Duel.RaiseEvent(tc,EVENT_CUSTOM+54306223,e,0,0,0,0)
		end
	end
end
