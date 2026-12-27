--メタモルポット
-- 效果：
-- ①：这张卡反转的场合发动。有手卡的玩家把那些手卡全部丢弃。双方从卡组抽5张。
function c33508719.initial_effect(c)
	-- ①：这张卡反转的场合发动。有手卡的玩家把那些手卡全部丢弃。双方从卡组抽5张。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_HANDES_SELF+CATEGORY_HANDES_OPPO+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP)
	e1:SetTarget(c33508719.target)
	e1:SetOperation(c33508719.operation)
	c:RegisterEffect(e1)
end
-- 设置效果的处理目标为双方手牌丢弃和双方抽卡
function c33508719.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,0)
	Duel.SetOperationInfo(0,CATEGORY_HANDES_OPPO,nil,0,1-tp,0)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,PLAYER_ALL,5)
end
-- 效果处理函数，执行手牌丢弃和抽卡效果
function c33508719.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前玩家手牌组
	local g=Duel.GetFieldGroup(tp,LOCATION_HAND,LOCATION_HAND)
	-- 如果手牌存在则将其送去墓地
	if g:GetCount()>0 then Duel.SendtoGrave(g,REASON_DISCARD+REASON_EFFECT) end
	-- 插入效果处理间断，使手牌送墓与后续双方抽卡视为「那之后」的不同时处理
	Duel.BreakEffect()
	-- 当前玩家从卡组抽5张卡
	Duel.Draw(tp,5,REASON_EFFECT)
	-- 对方玩家从卡组抽5张卡
	Duel.Draw(1-tp,5,REASON_EFFECT)
end
