--魔鍵銃－バトスバスター
-- 效果：
-- 「魔键-马夫提亚」降临。这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡仪式召唤成功的场合才能发动。从卡组把1张「魔键」卡加入手卡。
-- ②：1回合1次，持有和自己墓地的通常怪兽或者「魔键」怪兽的其中任意种相同属性的对方怪兽在和这张卡进行战斗的攻击宣言时才能发动。自己手卡任意数量回到卡组最下面，那只对方怪兽的效果直到回合结束时无效。那之后，自己抽出回到卡组的数量。
function c19489718.initial_effect(c)
	c:EnableReviveLimit()
	-- ①：这张卡仪式召唤成功的场合才能发动。从卡组把1张「魔键」卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(19489718,0))
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,19489718)
	e1:SetCondition(c19489718.srcon)
	e1:SetTarget(c19489718.srtg)
	e1:SetOperation(c19489718.srop)
	c:RegisterEffect(e1)
	-- ②：1回合1次，持有和自己墓地的通常怪兽或者「魔键」怪兽的其中任意种相同属性的对方怪兽在和这张卡进行战斗的攻击宣言时才能发动。自己手卡任意数量回到卡组最下面，那只对方怪兽的效果直到回合结束时无效。那之后，自己抽出回到卡组的数量。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(19489718,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DISABLE+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c19489718.discon)
	e2:SetTarget(c19489718.distg)
	e2:SetOperation(c19489718.disop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：确认这张卡是以仪式召唤方式特殊召唤成功的。
function c19489718.srcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 过滤函数：筛选卡名带有「魔键」字段（0x165）且可以加入手卡的卡片。
function c19489718.srfilter(c)
	return c:IsSetCard(0x165) and c:IsAbleToHand()
end
-- ①效果的目标函数：检查卡组中是否存在可检索的「魔键」卡，并登记回手卡操作信息。
function c19489718.srtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己卡组中至少有1张可加入手卡的「魔键」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c19489718.srfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁从自己卡组把1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选择1张「魔键」卡加入手卡并给对方确认。
function c19489718.srop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送选择提示：“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在卡组选择1张符合条件的「魔键」卡。
	local g=Duel.SelectMatchingCard(tp,c19489718.srfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入自己手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的卡片。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 过滤函数：筛选与指定属性相同的通常怪兽或「魔键」字段怪兽。
function c19489718.cfilter(c,attr)
	return (c:IsType(TYPE_NORMAL) or c:IsSetCard(0x165)) and c:IsAttribute(attr)
end
-- ②效果的发动条件：确认与这张卡进行战斗的是对方表侧且未被无效的效果怪兽，且自己墓地存在与其属性相同的通常怪兽或「魔键」怪兽，同时缓存该对方怪兽。
function c19489718.discon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=c:GetBattleTarget()
	e:SetLabelObject(tc)
	-- 检查战斗对象存在、属于对方控制、是怪兽且属于可被无效化的表侧效果怪兽。
	return tc and tc:IsControler(1-tp) and tc:IsType(TYPE_MONSTER) and aux.NegateMonsterFilter(tc)
		-- 检查自己墓地是否存在属性与该对方怪兽相同的通常怪兽或「魔键」怪兽。
		and Duel.IsExistingMatchingCard(c19489718.cfilter,tp,LOCATION_GRAVE,0,1,nil,tc:GetAttribute())
end
-- ②效果的目标函数：检查自己能否抽卡且手卡有可回卡组的卡，并登记相关操作信息。
function c19489718.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetLabelObject()
	-- 检查自己玩家是否被允许抽卡。
	if chk==0 then return Duel.IsPlayerCanDraw(tp)
		-- 检查自己手卡是否至少有1张可以返回卡组的卡。
		and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,nil) end
	-- 将当前连锁的对象玩家设置为自己（tp）。
	Duel.SetTargetPlayer(tp)
	-- 登记从自己手卡把卡片返回卡组的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND)
	-- 登记将缓存的对方战斗怪兽效果无效化的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,tc,1,0,0)
	-- 登记自己抽卡的操作信息（预计至少抽1张）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的处理函数：将手卡任意数量按自选顺序放回卡组最下面，然后无效那只对方怪兽的效果直到回合结束，再抽出放回卡组的数量。
function c19489718.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	-- 从连锁信息中获取对象玩家。
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	-- 向对象玩家发送选择提示：“请选择要返回卡组的卡”。
	Duel.Hint(HINT_SELECTMSG,p,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让对象玩家从手卡选择1张至全部（上限63张）可返回卡组的卡。
	local g=Duel.SelectMatchingCard(p,Card.IsAbleToDeck,p,LOCATION_HAND,0,1,63,nil)
	if g:GetCount()==0 then return end
	-- 先将选中的手卡以效果原因放回卡组最顶端，并记录实际回卡组数量 ct。
	local ct=Duel.SendtoDeck(g,nil,SEQ_DECKTOP,REASON_EFFECT)
	if ct==0 then return end
	-- 让对象玩家对刚放回卡组顶端的 ct 张卡排序。
	Duel.SortDecktop(p,p,ct)
	for i=1,ct do
		-- 获取卡组最顶端1张卡组成的临时卡片组。
		local mg=Duel.GetDecktopGroup(p,1)
		-- 将卡组最顶端的卡依次移动至卡组最底端，完成按所选顺序放回卡组最下面的操作。
		Duel.MoveSequence(mg:GetFirst(),SEQ_DECKBOTTOM)
	end
	if tc and tc:IsRelateToBattle() and tc:IsControler(1-tp)
		and tc:IsCanBeDisabledByEffect(e) then
		-- 那只对方怪兽的效果直到回合结束时无效。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		-- [真实脚本缺陷/YGO307] 克隆自 e1 的 EFFECT_DISABLE_EFFECT 未设置 SetValue(RESET_TURN_SET)；ocgcore 在发动连锁时派生 EFFECT_DISABLE_CHAIN 会直接使用 `RESET_EVENT | deffect->get_value()`（processor.cpp:2067/4115），缺失该值会导致怪兽变为里侧表示时衍生的连锁无效状态无法正确重置，应补上 `e2:SetValue(RESET_TURN_SET)`。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		tc:RegisterEffect(e2)
		-- 中断当前效果处理，使“无效对方怪兽效果”与随后的“抽卡”视为不同时处理。
		Duel.BreakEffect()
		-- 让对象玩家以效果原因抽出与回到卡组数量相同的卡（ct张）。
		Duel.Draw(p,ct,REASON_EFFECT)
	end
end
