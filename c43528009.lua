--星の金貨
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：选自己2张手卡加入对方手卡。那之后，自己从卡组抽2张。
function c43528009.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：选自己2张手卡加入对方手卡。那之后，自己从卡组抽2张。【注意 / YGO402：SetCategory仅设置CATEGORY_DRAW，未包含CATEGORY_TOHAND】
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,43528009+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c43528009.target)
	e1:SetOperation(c43528009.activate)
	c:RegisterEffect(e1)
end
-- 卡片发动的目标与条件检查：确认自己除这张卡外至少有2张手卡且能从卡组抽2张卡
function c43528009.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断自己手卡中除自身外是否有至少2张卡，以及自己能否效果抽2张卡
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_HAND,0,2,e:GetHandler()) and Duel.IsPlayerCanDraw(tp,2) end
	-- 登记本次连锁的抽2张卡操作信息（注：未为移交对方手卡登记CATEGORY_TOHAND操作信息）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- 卡片发动的效果处理：选自己2张手卡加入对方手卡，确认并洗切双方手卡，那之后自己抽2张卡
function c43528009.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家提示选择要加入对方手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(43528009,0))  --"请选择要加入对方手卡的卡"
	-- 让发动玩家从自己手卡中选择2张卡作为加入对方手卡的卡片组ag
	local ag=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_HAND,0,2,2,nil)
	if ag:GetCount()==2 then
		-- 【分类缺失提示 / YGO402】将选中的2张手卡以效果原因加入对方(1-tp)手卡；但e1的SetCategory只设置了CATEGORY_DRAW，未包含CATEGORY_TOHAND，会导致依赖CATEGORY_TOHAND检测效果分类的卡片或静态逻辑无法识别此操作
		Duel.SendtoHand(ag,1-tp,REASON_EFFECT)
		-- 向发动玩家确认移交出去的卡片组ag
		Duel.ConfirmCards(tp,ag)
		-- 手动洗切发动玩家自己的手卡
		Duel.ShuffleHand(tp)
		-- 手动洗切对方玩家的手卡
		Duel.ShuffleHand(1-tp)
		-- 中断当前效果处理，使移交手卡与之后的抽卡视为不同时处理（会影响时点判定）
		Duel.BreakEffect()
		-- 让发动玩家以效果原因从卡组抽2张卡
		Duel.Draw(tp,2,REASON_EFFECT)
	end
end
