--CNo.106 溶岩掌ジャイアント・ハンド・レッド
-- 效果：
-- 5星怪兽×3
-- ①：这张卡有「No.」怪兽在作为超量素材的场合，得到以下效果。
-- ●1回合1次，魔法·陷阱·怪兽的效果在场上发动时发动。这张卡1个超量素材取除，这张卡以外的场上的全部表侧表示的卡的效果直到回合结束时无效化。
function c55888045.initial_effect(c)
	-- 为这张超量怪兽添加超量召唤手续：使用3只没有额外条件限制的5星怪兽作为超量素材
	aux.AddXyzProcedure(c,nil,5,3)
	c:EnableReviveLimit()
	-- ①：这张卡有「No.」怪兽在作为超量素材的场合，得到以下效果。●1回合1次，魔法·陷阱·怪兽的效果在场上发动时发动。这张卡1个超量素材取除，这张卡以外的场上的全部表侧表示的卡的效果直到回合结束时无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(55888045,0))  --"效果无效"
	e1:SetCategory(CATEGORY_NEGATE)
	e1:SetType(EFFECT_TYPE_QUICK_F)
	e1:SetCode(EVENT_CHAINING)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c55888045.negcon)
	e1:SetOperation(c55888045.negop)
	c:RegisterEffect(e1)
end
-- 在全局表 aux.xyz_number 中登记本卡的「No.」编号为 106
aux.xyz_number[55888045]=106
-- 效果发动条件：被连锁的效果是在场上（LOCATION_ONFIELD）发动，且这张卡的超量素材中存在「No.」（0x48）怪兽
function c55888045.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 取得所连锁的编号为 ev 的效果其发动位置（CHAININFO_TRIGGERING_LOCATION）
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return bit.band(loc,LOCATION_ONFIELD)~=0
		and e:GetHandler():GetOverlayGroup():IsExists(Card.IsSetCard,1,nil,0x48)
end
-- 筛选可被本效果无效的卡：表侧表示，且位于魔法与陷阱区域（含场地区）或属于效果怪兽
function c55888045.filter(c)
	return c:IsFaceup() and (c:IsLocation(LOCATION_SZONE) or c:IsType(TYPE_EFFECT))
end
-- 效果处理函数：先确认自身与效果有联系、处于直接连锁位置并取除1个超量素材，再无效自身以外场上全部表侧表示的卡直到回合结束时（存在缺陷：第32行 RemoveOverlayCard 返回整数却直接用 not 判断；第43行 EFFECT_DISABLE_EFFECT 缺少 SetValue(RESET_TURN_SET)）
function c55888045.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真缺陷/LUA108】此处检查自身与效果有联系、是否直接连锁 ev 并试图取除1个超量素材；但据 ocgcore libcard.cpp:1601-1618，Card.RemoveOverlayCard 返回整数（失败返回 0），Lua 中 0 为真值故 not 0 为 false，即使未能取除素材也不会 return 而会错误继续无效全场其他表侧卡的效果；应改为 c:RemoveOverlayCard(tp,1,1,REASON_EFFECT)==0
	if not c:IsRelateToEffect(e) or Duel.GetCurrentChain()~=ev+1 or not c:RemoveOverlayCard(tp,1,1,REASON_EFFECT) then return end
	-- 取得自身以外双方场上满足 filter 条件（表侧表示的魔陷或效果怪兽）的全部卡片组
	local g=Duel.GetMatchingGroup(c55888045.filter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
	local tc=g:GetFirst()
	while tc do
		-- 这张卡以外的场上的全部表侧表示的卡的效果直到回合结束时无效化（施加 EFFECT_DISABLE，离开/翻里侧或回合结束重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 这张卡以外的场上的全部表侧表示的卡的效果直到回合结束时无效化（施加 EFFECT_DISABLE_EFFECT，但缺少 SetValue(RESET_TURN_SET)，见第43行诊断）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真缺陷/YGO307】单卡无效化效果 e2（EFFECT_DISABLE_EFFECT）未调用 e2:SetValue(RESET_TURN_SET)；据 ocgcore processor.cpp:2060-2068 与 4109-4116，被 e2 影响的卡发动效果时生成的 EFFECT_DISABLE_CHAIN 其 reset_flag 为 RESET_EVENT | deffect->get_value()，缺失 RESET_TURN_SET 会导致已挂载的连锁无效效果在怪兽变为里侧表示时无法正确重置，应补充 e2:SetValue(RESET_TURN_SET)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
