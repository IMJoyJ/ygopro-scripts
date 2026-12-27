--魂の開封
-- 效果：
-- ①：对方场上有怪兽存在，自己场上有通常怪兽存在的场合才能发动。从卡组选5只通常怪兽。那之内的1只加入手卡，剩下的卡除外。
function c90506641.initial_effect(c)
	-- ①：对方场上有怪兽存在，自己场上有通常怪兽存在的场合才能发动。从卡组选5只通常怪兽。那之内的1只加入手卡，剩下的卡除外。【脚本缺陷 YGO349】从卡组按条件选出通常怪兽后执行 Duel.SendtoHand(sg,nil,REASON_EFFECT) 加入手卡，但漏写了 Duel.ConfirmCards(1-tp,sg) 向对方公开确认。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c90506641.condition)
	e1:SetTarget(c90506641.target)
	e1:SetOperation(c90506641.activate)
	c:RegisterEffect(e1)
end
-- 发动条件过滤函数：判定怪兽是否为表侧表示的通常怪兽。
function c90506641.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_NORMAL)
end
-- 发动条件检查函数：确认对方怪兽区有怪兽存在，且自己怪兽区存在表侧表示的通常怪兽。
function c90506641.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方怪兽区域（LOCATION_MZONE）是否存在至少1只怪兽。
	return Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)>0
		-- 检查自己怪兽区域是否存在至少1只表侧表示的通常怪兽。
		and Duel.IsExistingMatchingCard(c90506641.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 卡组选取过滤函数：判定卡片是否为可以加入手卡的通常怪兽。
function c90506641.filter(c)
	return c:IsType(TYPE_NORMAL) and c:IsAbleToHand()
end
-- 目标检查函数：确认玩家自己能够执行除外操作，且自己卡组存在至少5只可加入手卡的通常怪兽，并登记检索操作信息。
function c90506641.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查之一：确认发动玩家 tp 当前处于可以除外卡片的状态。
	if chk==0 then return Duel.IsPlayerCanRemove(tp)
		-- 发动条件检查之二：确认自己卡组存在至少5只满足 filter 条件的通常怪兽。
		and Duel.IsExistingMatchingCard(c90506641.filter,tp,LOCATION_DECK,0,5,nil) end
	-- 登记当前连锁从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果处理函数：复查能否除外后，从卡组选5只通常怪兽，其中1只加入手卡、其余4只表侧除外。【脚本缺陷 YGO349】第 36 行 Duel.SendtoHand(sg,nil,REASON_EFFECT) 后缺少 Duel.ConfirmCards(1-tp,sg)。
function c90506641.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时复查：若发动玩家此时无法除外卡片，则终止处理。
	if not Duel.IsPlayerCanRemove(tp) then return end
	-- 向发动玩家提示：请选择要加入手卡或除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(90506641,0))  --"请选择要加入手卡或除外的卡"
	-- 让发动玩家从自己卡组准确选择5只符合 filter 条件的通常怪兽构成卡片组 g。
	local g=Duel.SelectMatchingCard(tp,c90506641.filter,tp,LOCATION_DECK,0,5,5,nil)
	if g:GetCount()<5 then return end
	-- 向发动玩家提示选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	local sg=g:Select(tp,1,1,nil)
	-- 将选中的1只通常怪兽 sg 以效果原因加入持有者手卡。【脚本缺陷 YGO349】从非公开区域 LOCATION_DECK 按条件检索（通常怪兽）加入手卡后，未调用 Duel.ConfirmCards(1-tp,sg) 向对手公开确认所检索的卡是否符合条件，违反 OCG 规则与脚本规范；应在 Duel.SendtoHand(sg,nil,REASON_EFFECT) 之后补充 Duel.ConfirmCards(1-tp,sg)。
	Duel.SendtoHand(sg,nil,REASON_EFFECT)
	g:Sub(sg)
	-- 将剩余的4只怪兽 g 以表侧表示（POS_FACEUP）效果原因除外。
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
