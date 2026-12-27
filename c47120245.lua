--聖騎士ボールス
-- 效果：
-- ①：这张卡只要在怪兽区域存在，当作通常怪兽使用。
-- ②：只要这张卡有「圣剑」装备魔法卡装备，这张卡变成当作效果怪兽使用并得到以下效果。
-- ●这张卡等级上升1星并变成暗属性。
-- ●自己主要阶段才能发动。从卡组把3张「圣剑」卡给对方观看，对方从那之中随机选1张。那1张卡加入自己手卡，剩余送去墓地。这个卡名的这个效果1回合只能使用1次。
function c47120245.initial_effect(c)
	-- ①：这张卡只要在怪兽区域存在，当作通常怪兽使用。（配合e2移除效果怪兽属性，未装备「圣剑」装备卡时生效）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_ADD_TYPE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c47120245.eqcon1)
	e1:SetValue(TYPE_NORMAL)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_REMOVE_TYPE)
	e2:SetValue(TYPE_EFFECT)
	c:RegisterEffect(e2)
	-- ②：只要这张卡有「圣剑」装备魔法卡装备，这张卡变成当作效果怪兽使用并得到以下效果。●这张卡等级上升1星并变成暗属性。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c47120245.eqcon2)
	e3:SetValue(ATTRIBUTE_DARK)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_LEVEL)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- ●自己主要阶段才能发动。从卡组把3张「圣剑」卡给对方观看，对方从那之中随机选1张。那1张卡加入自己手卡，剩余送去墓地。这个卡名的这个效果1回合只能使用1次。（【真缺陷/YGO402】e5的SetCategory缺少CATEGORY_TOGRAVE，见id=19说明）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(47120245,0))  --"检索"
	e5:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1,47120245)
	e5:SetCondition(c47120245.thcon)
	e5:SetTarget(c47120245.thtg)
	e5:SetOperation(c47120245.thop)
	c:RegisterEffect(e5)
end
-- 条件函数eqcon1：判定这张卡当前没有装备「圣剑」卡（0x207a）
function c47120245.eqcon1(e)
	return not e:GetHandler():GetEquipGroup():IsExists(Card.IsSetCard,1,nil,0x207a)
end
-- 条件函数eqcon2：判定这张卡当前装备有「圣剑」卡（0x207a）
function c47120245.eqcon2(e)
	return e:GetHandler():GetEquipGroup():IsExists(Card.IsSetCard,1,nil,0x207a)
end
-- ②中起动效果的发动条件：复用eqcon2，要求这张卡装备有「圣剑」卡
function c47120245.thcon(e,tp,eg,ep,ev,re,r,rp)
	return c47120245.eqcon2(e)
end
-- 检索过滤函数：判定卡片是否为「圣剑」卡（0x207a）且能够加入手卡
function c47120245.thfilter(c)
	return c:IsSetCard(0x207a) and c:IsAbleToHand()
end
-- ②中起动效果的发动判定：空选时检查自己能否从卡组送墓以及卡组是否存在至少3张可加入手卡的「圣剑」卡（另注：未调用SetOperationInfo登记CATEGORY_TOGRAVE）
function c47120245.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp是否可以把卡组顶端1张卡送去墓地（用于确认当前不存在禁止卡组送墓的效果限制）
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1)
		-- 并检查自己卡组中是否存在至少3张满足thfilter条件（是「圣剑」卡且能加入手卡）的卡
		and Duel.IsExistingMatchingCard(c47120245.thfilter,tp,LOCATION_DECK,0,3,nil) end
	-- 登记连锁操作信息：预计从卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_DECK)
end
-- ②中起动效果的处理函数：从卡组选3张「圣剑」卡展示给对方，洗切卡组后由对方随机选1张加入自己手卡，其余送去墓地
function c47120245.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己是否可以将卡组卡片送去墓地，若不能则中止处理
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 获取自己卡组中全部「圣剑」卡（0x207a）
	local g=Duel.GetMatchingGroup(Card.IsSetCard,tp,LOCATION_DECK,0,nil,0x207a)
	if g:GetCount()>=3 then
		-- 向玩家发送选择提示，提示选择要展示的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local sg=g:Select(tp,3,3,nil)
		-- 将选出的3张「圣剑」卡展示给对方确认
		Duel.ConfirmCards(1-tp,sg)
		-- 洗切玩家tp的卡组
		Duel.ShuffleDeck(tp)
		local tg=sg:RandomSelect(1-tp,1)
		local tc=tg:GetFirst()
		if tc:IsAbleToHand() then
			tc:SetStatus(STATUS_TO_HAND_WITHOUT_CONFIRM,true)
			-- 将对方随机选中的那张卡以效果原因加入持有者（自己）手卡
			Duel.SendtoHand(tc,nil,REASON_EFFECT)
			sg:RemoveCard(tc)
		end
		-- 将剩余的「圣剑」卡以效果原因送去墓地（【真缺陷/YGO402】e5的SetCategory仅写了CATEGORY_TOHAND+CATEGORY_SEARCH，漏掉了CATEGORY_TOGRAVE，且thtg也未调用Duel.SetOperationInfo登记CATEGORY_TOGRAVE，可能导致依赖CATEGORY_TOGRAVE检测的连锁/响应效果无法正确识别；应补全CATEGORY_TOGRAVE并登记相应操作信息。）
		Duel.SendtoGrave(sg,REASON_EFFECT)
	end
end
