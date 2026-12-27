--エクスチェンジ
-- 效果：
-- 双方玩家把手卡公开，各自选1张对方的卡加入自己手卡。
function c5556668.initial_effect(c)
	-- 双方玩家把手卡公开，各自选1张对方的卡加入自己手卡。（注意：e1漏写了e1:SetCategory(CATEGORY_TOHAND)及对应SetOperationInfo）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c5556668.target)
	e1:SetOperation(c5556668.activate)
	c:RegisterEffect(e1)
end
-- 卡片发动检查函数：检查对方至少有1张手卡，且自己手卡中除本卡外至少还有1张卡。
function c5556668.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方手卡数量是否大于0。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0
		-- 检查自己手卡中除正在发动的这张卡以外是否至少有1张卡。
		and Duel.IsExistingMatchingCard(nil,tp,LOCATION_HAND,0,1,e:GetHandler()) end
end
-- 效果处理函数：获取双方手卡并相互公开，然后各自从对方手卡中选择1张加入自己手卡。
function c5556668.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己玩家当前的手卡组。
	local g1=Duel.GetFieldGroup(tp,LOCATION_HAND,0)
	-- 获取对方玩家当前的手卡组。
	local g2=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g1:GetCount()==0 or g2:GetCount()==0 then return end
	-- 将对方的手卡公开给发动方玩家确认。
	Duel.ConfirmCards(tp,g2)
	-- 将发动方的手卡公开给对方玩家确认。
	Duel.ConfirmCards(1-tp,g1)
	-- 提示发动方玩家选择要加入自己手卡的对方手卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	local ag1=g2:Select(tp,1,1,nil)
	-- 提示对方玩家选择要加入自己手卡的发动方手卡。
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	local ag2=g1:Select(1-tp,1,1,nil)
	-- 将发动方选中的对方手卡以效果原因加入发动方手卡。【缺陷 YGO402】效果e1明确包含将卡加入手卡的操作，但完全未调用e1:SetCategory(CATEGORY_TOHAND)（也未设置SetOperationInfo），属于真实漏写，会导致依赖CATEGORY_TOHAND的效果检测或AI漏判。
	Duel.SendtoHand(ag1,tp,REASON_EFFECT)
	-- 将对方选中的发动方手卡以效果原因加入对方手卡。
	Duel.SendtoHand(ag2,1-tp,REASON_EFFECT)
end
