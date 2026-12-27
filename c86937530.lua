--妖精伝姫－カグヤ
-- 效果：
-- ①：这张卡召唤时才能发动。从卡组把1只攻击力1850的魔法师族怪兽加入手卡。
-- ②：自己·对方回合1次，以对方场上1只表侧表示怪兽为对象才能发动。对方可以把1张那只怪兽的同名卡从自身的卡组·额外卡组送去墓地让这个效果无效。没送去墓地的场合，这张卡和作为对象的怪兽回到手卡。
function c86937530.initial_effect(c)
	-- ①：这张卡召唤时才能发动。从卡组把1只攻击力1850的魔法师族怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(86937530,0))  --"卡组检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c86937530.target)
	e1:SetOperation(c86937530.operation)
	c:RegisterEffect(e1)
	-- ②：自己·对方回合1次，以对方场上1只表侧表示怪兽为对象才能发动。对方可以把1张那只怪兽的同名卡从自身的卡组·额外卡组送去墓地让这个效果无效。没送去墓地的场合，这张卡和作为对象的怪兽回到手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(86937530,1))  --"回到手卡"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_DECKDES)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetTarget(c86937530.thtg)
	e2:SetOperation(c86937530.thop)
	c:RegisterEffect(e2)
end
-- ①效果检索过滤函数：筛选攻击力1850、魔法师族且能加入手卡的怪兽。
function c86937530.filter(c)
	return c:IsAttack(1850) and c:IsRace(RACE_SPELLCASTER) and c:IsAbleToHand()
end
-- ①效果发动检测与信息设置：检查卡组是否存在可检索怪兽，并设置加入手卡的操作信息。
function c86937530.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足filter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c86937530.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置从自己卡组把1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：从自己卡组选择1只攻击力1850的魔法师族怪兽加入手卡并向对方展示确认。
function c86937530.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家tp选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1只满足filter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c86937530.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的怪兽加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示加入手卡的怪兽进行确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果对象过滤函数：筛选表侧表示且能返回手卡的怪兽。
function c86937530.thfilter(c)
	return c:IsFaceup() and c:IsAbleToHand()
end
-- ②效果对象选择与信息设置：选择对方场上1只表侧表示怪兽作为对象，并将其与这张卡自身一并设为预计返回手卡的操作信息。
function c86937530.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsAbleToHand() end
	-- 检查对方怪兽区是否存在可成为对象且满足thfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c86937530.thfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家tp选择要返回手卡的对象怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 取对方怪兽区1只满足thfilter条件的怪兽作为本次连锁的对象。
	local g=Duel.SelectTarget(tp,c86937530.thfilter,tp,0,LOCATION_MZONE,1,1,nil)
	g:AddCard(e:GetHandler())
	-- 设置将这张卡和对象怪兽共2张卡返回手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,2,0,0)
end
-- ②效果同名卡送墓过滤函数：筛选与对象怪兽同名且可送去墓地的卡。【缺陷/YGO352】误用了代价专用谓词IsAbleToGraveAsCost()，但thop第72行是以REASON_EFFECT效果送墓而非代价；在ocgcore/card.cpp:3854中is_capable_cost_to_grave会额外检查EFFECT_CANNOT_USE_AS_COST及REASON_COST重定向（如大宇宙/次元裂缝），可能导致本可被效果处理的卡被误判不可选，应改用c:IsAbleToGrave()。
function c86937530.cfilter(c,code)
	-- 判定卡片是否与对象怪兽同名且满足送墓条件。【缺陷/YGO352】此处误用代价专用谓词c:IsAbleToGraveAsCost()！该处理在thop中实际调用Duel.SendtoGrave(sg,REASON_EFFECT)（属效果处理而非cost），而ocgcore中IsAbleToGraveAsCost()额外检查EFFECT_CANNOT_USE_AS_COST、灵摆去额外限制以及destination_redirect(REASON_COST)（如宏观宇宙/次元裂缝在场时会返回false导致对方无法选择送墓无效），应改为c:IsAbleToGrave()。
	return c:IsCode(code) and c:IsAbleToGraveAsCost()
end
-- ②效果处理：若自身与对象怪兽仍与效果关联，在可被无效且对象表侧表示时，询问对方是否从其卡组·额外卡组将1张同名卡送去墓地以无效本次效果；否则将这张卡和对象怪兽一并返回手卡。
function c86937530.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or not tc:IsRelateToEffect(e) then return end
	-- 检查当前连锁（0）是否能被效果无效，以及对象怪兽处理时是否仍为表侧表示。
	if Duel.IsChainDisablable(0) and tc:IsFaceup() then
		-- 从对方卡组和额外卡组获取与对象怪兽同名且符合cfilter条件的卡片组。
		local g=Duel.GetMatchingGroup(c86937530.cfilter,tp,0,LOCATION_DECK+LOCATION_EXTRA,nil,tc:GetCode())
		local sel=1
		-- 提示对方玩家是否把同名卡送去墓地以无效该效果。
		Duel.Hint(HINT_SELECTMSG,1-tp,aux.Stringid(86937530,2))  --"是否把同名卡送去墓地让这个效果无效？"
		if g:GetCount()>0 then
			-- 存在符合条件的同名卡时，让对方选择「是」(1213)或「否」(1214)。
			sel=Duel.SelectOption(1-tp,1213,1214)
		else
			-- 不存在符合条件的同名卡时，对方只能选择「否」(1214)并将返回值偏移为1。
			sel=Duel.SelectOption(1-tp,1214)+1
		end
		if sel==0 then
			-- 提示对方玩家选择要送去墓地的同名卡。
			Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			local sg=g:Select(1-tp,1,1,nil)
			-- 对方选择是时，以效果原因将选中的1张同名卡送去墓地。
			Duel.SendtoGrave(sg,REASON_EFFECT)
			-- 使当前处理的连锁（0，即本次②效果）无效。
			Duel.NegateEffect(0)
			return
		end
	end
	local rg=Group.FromCards(c,tc)
	-- 对方未将同名卡送去墓地的场合，以效果原因将这张卡和对象怪兽一并返回持有者手卡。
	Duel.SendtoHand(rg,nil,REASON_EFFECT)
end
