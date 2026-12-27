--冥帝エレボス
-- 效果：
-- 这张卡可以把1只上级召唤的怪兽解放作上级召唤。
-- ①：这张卡上级召唤的场合才能发动。从手卡·卡组把「帝王」魔法·陷阱卡2种类各1张送去墓地，从对方的手卡·场上·墓地让1张卡回到卡组（从手卡是随机选）。
-- ②：这张卡在墓地存在的场合，1回合1次，自己·对方的主要阶段，从手卡丢弃1张「帝王」魔法·陷阱卡，以自己墓地1只攻击力2400以上而守备力1000的怪兽为对象才能发动。那只怪兽加入手卡。
function c23064604.initial_effect(c)
	-- 这张卡可以把1只上级召唤的怪兽解放作上级召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(23064604,0))  --"把1只上级召唤的怪兽解放作上级召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SUMMON_PROC)
	e1:SetCondition(c23064604.otcon)
	e1:SetOperation(c23064604.otop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_SET_PROC)
	c:RegisterEffect(e2)
	-- ①：这张卡上级召唤的场合才能发动。从手卡·卡组把「帝王」魔法·陷阱卡2种类各1张送去墓地，从对方的手卡·场上·墓地让1张卡回到卡组（从手卡是随机选）。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(23064604,1))  --"从手卡·卡组把「帝王」魔法·陷阱卡2种类送去墓地，从对方的手卡·场上·墓地之中选1张卡回到卡组"
	e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TODECK)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCondition(c23064604.tdcon)
	e3:SetTarget(c23064604.tdtg)
	e3:SetOperation(c23064604.tdop)
	c:RegisterEffect(e3)
	-- ②：这张卡在墓地存在的场合，1回合1次，自己·对方的主要阶段，从手卡丢弃1张「帝王」魔法·陷阱卡，以自己墓地1只攻击力2400以上而守备力1000的怪兽为对象才能发动。那只怪兽加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(23064604,2))  --"以自己墓地1只攻击力2400以上而守备力1000的怪兽为对象才能发动。那只怪兽加入手卡"
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetCountLimit(1)
	e4:SetCondition(c23064604.thcon)
	e4:SetCost(c23064604.thcost)
	e4:SetTarget(c23064604.thtg)
	e4:SetOperation(c23064604.thop)
	c:RegisterEffect(e4)
end
-- 过滤函数：筛选以「上级召唤」方式出场的怪兽。
function c23064604.otfilter(c)
	return c:IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 检查是否满足使用1只上级召唤怪兽作祭品进行通常召唤的条件（召唤手续检查回调）。
function c23064604.otcon(e,c,minc)
	if c==nil then return true end
	-- 获取双方场上所有通过上级召唤出场的怪兽组。
	local mg=Duel.GetMatchingGroup(c23064604.otfilter,0,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 判断自身等级是否在7星以上、所需最少祭品数不超过1且场上存在可从mg中选出的1只有效祭品。
	return c:IsLevelAbove(7) and minc<=1 and Duel.CheckTribute(c,1,1,mg)
end
-- 执行释放1只上级召唤怪兽进行上级召唤的召唤手续操作。
function c23064604.otop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 获取双方场上所有通过上级召唤出场的怪兽组。
	local mg=Duel.GetMatchingGroup(c23064604.otfilter,0,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 让玩家从mg中选择1只用于上级召唤自身的祭品怪兽。
	local sg=Duel.SelectTribute(tp,c,1,1,mg)
	c:SetMaterial(sg)
	-- 将选中的祭品怪兽以召唤素材原因解放。
	Duel.Release(sg,REASON_SUMMON+REASON_MATERIAL)
end
-- ①效果发动条件：确认这张卡是通过上级召唤方式出场的。
function c23064604.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- 过滤函数：筛选卡名包含「帝王」(0xbe)且能送去墓地的魔法或陷阱卡。
function c23064604.tgfilter(c)
	return c:IsSetCard(0xbe) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGrave()
end
-- ①效果的发动检查与目标设置：确认手卡·卡组有至少2种不同卡名的「帝王」魔陷，且对方手卡·场上·墓地至少有1张可回卡组的卡，并设置操作信息。
function c23064604.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己手卡·卡组中满足送墓条件的「帝王」魔法·陷阱卡组。
		local g=Duel.GetMatchingGroup(c23064604.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
		return g:GetClassCount(Card.GetCode)>1
			-- 检查对方的手卡·场上·墓地中是否存在至少1张可以返回卡组的卡。
			and Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE,1,nil)
	end
	-- 设置送去墓地的操作信息（预计从卡组送去墓地2张；注：此处位置仅写了LOCATION_DECK而未包含手卡LOCATION_HAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,2,tp,LOCATION_DECK)
	-- 设置返回卡组的操作信息（预计让对方手卡·场上·墓地中的1张卡回到卡组）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,1-tp,LOCATION_HAND+LOCATION_ONFIELD+LOCATION_GRAVE)
end
-- ①效果的处理函数：从手卡·卡组选2张不同卡名的「帝王」魔陷送墓，若2张都进入墓地，则再选择对方手卡(随机)、场上或墓地的1张卡洗回卡组。
function c23064604.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取自己手卡·卡组中满足送墓条件的「帝王」魔法·陷阱卡组。
	local g=Duel.GetMatchingGroup(c23064604.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,nil)
	if g:GetClassCount(Card.GetCode)<2 then return end
	-- 提示玩家选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从满足条件的卡组中选择2张卡名互不相同的卡。
	local tg1=g:SelectSubGroup(tp,aux.dncheck,false,2,2)
	-- 将选中的2张卡以效果送去墓地，并确认这2张卡都已实际进入墓地。
	if Duel.SendtoGrave(tg1,REASON_EFFECT)~=0 and tg1:IsExists(Card.IsLocation,2,nil,LOCATION_GRAVE) then
		local sg=nil
		-- 获取对方手卡中可以返回卡组的卡组。
		local hg=Duel.GetMatchingGroup(Card.IsAbleToDeck,tp,0,LOCATION_HAND,nil)
		-- 检查对方手卡中是否存在至少1张可以返回卡组的卡。
		local b1=Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_HAND,1,nil)
		-- 检查对方场上是否存在至少1张可以返回卡组的卡。
		local b2=Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,nil)
		-- 检查对方墓地中是否存在至少1张可以返回卡组的卡。
		local b3=Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,0,LOCATION_GRAVE,1,nil)
		local op=0
		if not b1 and not b2 and not b3 then return end
		if b1 then
			if b2 and b3 then
				-- 对方手卡、场上、墓地均存在可回卡组的卡时，让玩家从三个选项中选择一项。
				op=Duel.SelectOption(tp,aux.Stringid(23064604,3),aux.Stringid(23064604,4),aux.Stringid(23064604,5))  --"选对方的1张手卡回到卡组/选对方场上的1张卡回到卡组/选对方墓地的1张卡回到卡组"
			elseif b2 and not b3 then
				-- 对方仅手卡和场上存在可回卡组的卡时，让玩家在两者中选择一项。
				op=Duel.SelectOption(tp,aux.Stringid(23064604,3),aux.Stringid(23064604,4))  --"选对方的1张手卡回到卡组/选对方场上的1张卡回到卡组"
			elseif not b2 and b3 then
				-- 对方仅手卡和墓地存在可回卡组的卡时，让玩家在两者中选择一项（选墓地时将op修正为2）。
				op=Duel.SelectOption(tp,aux.Stringid(23064604,3),aux.Stringid(23064604,5))  --"选对方的1张手卡回到卡组/选对方墓地的1张卡回到卡组"
				if op==1 then op=2 end
			else
				op=0
			end
		else
			if b2 and b3 then
				-- 对方仅场上和墓地存在可回卡组的卡时，让玩家在两者中选择一项（+1映射为op=1或2）。
				op=Duel.SelectOption(tp,aux.Stringid(23064604,4),aux.Stringid(23064604,5))+1  --"选对方场上的1张卡回到卡组/选对方墓地的1张卡回到卡组"
			elseif b2 and not b3 then
				op=1
			else
				op=2
			end
		end
		if op==0 then
			sg=hg:RandomSelect(tp,1)
		elseif op==1 then
			-- 提示玩家选择要返回卡组的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
			-- 让玩家从对方场上选择1张可以返回卡组的卡。
			sg=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_ONFIELD,1,1,nil)
			-- 显示选中的场上卡片被选为处理对象的提示动画。
			Duel.HintSelection(sg)
		else
			-- 提示玩家选择要返回卡组的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
			-- 【部分缺陷】让玩家从对方墓地选择1张可以返回卡组的卡；注：因本效果涉及手卡·场上·墓地三区域，并非纯墓地效果，SetOperationInfo 包含三区域正确（王谷 disop 不会自动无效整个效果），但此处结算漏用 aux.NecroValleyFilter 过滤，导致「王家长眠之谷」生效时仍可能选到受保护的墓地卡并将其洗回卡组。
			sg=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,0,LOCATION_GRAVE,1,1,nil)
			-- 显示选中的墓地卡片被选为处理对象的提示动画。
			Duel.HintSelection(sg)
		end
		-- 将选中的对方卡片以效果返回原持有者卡组并洗切。
		Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ②效果发动条件：判断当前是否处于自己或对方的主要阶段1或主要阶段2。
function c23064604.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的回合阶段。
	local ph=Duel.GetCurrentPhase()
	return ph==PHASE_MAIN1 or ph==PHASE_MAIN2
end
-- 过滤函数：筛选卡名包含「帝王」(0xbe)且可被丢弃的魔法或陷阱卡。
function c23064604.cfilter(c)
	return c:IsSetCard(0xbe) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsDiscardable()
end
-- ②效果的发动代价：确认手卡有满足条件的「帝王」魔陷，并丢弃1张作为COST。
function c23064604.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1张可丢弃的「帝王」魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c23064604.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家从手卡选择1张「帝王」魔法·陷阱卡以代价原因丢弃。
	Duel.DiscardHand(tp,c23064604.cfilter,1,1,REASON_COST+REASON_DISCARD)
end
-- 过滤函数：筛选攻击力2400以上、守备力1000且可以加入手卡的卡（怪兽）。
function c23064604.thfilter(c)
	return c:IsAttackAbove(2400) and c:IsDefense(1000) and c:IsAbleToHand()
end
-- ②效果的目标选择函数：以自己墓地1只攻击力2400以上且守备力1000的怪兽为对象并设置回手操作信息。
function c23064604.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c23064604.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1只满足条件且可成为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c23064604.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1只满足条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c23064604.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置加入手卡的操作信息（目标为选中的对象卡g，数量1）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果的处理函数：若对象卡仍与本效果保持联系，则将其加入手卡。
function c23064604.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果连锁指定的唯一对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以效果加入其原持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
