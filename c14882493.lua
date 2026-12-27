--極夜の騎士ガイア
-- 效果：
-- 「极夜之骑士 盖亚」的以下效果1回合各能使用1次。
-- ●把这张卡以外的自己场上1只暗属性怪兽解放才能发动。从卡组把1只战士族·光属性·4星怪兽加入手卡，那之后1张手卡送去墓地。
-- ●把自己墓地1只光属性怪兽除外，选择自己场上1只怪兽才能发动。选择的怪兽的攻击力直到对方的结束阶段时上升500。
function c14882493.initial_effect(c)
	-- ●把这张卡以外的自己场上1只暗属性怪兽解放才能发动。从卡组把1只战士族·光属性·4星怪兽加入手卡，那之后1张手卡送去墓地。（缺陷：e1 的 SetCategory 漏写了 CATEGORY_TOGRAVE，详见 id 20）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(14882493,0))  --"卡组检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,14882493)
	e1:SetCost(c14882493.thcost)
	e1:SetTarget(c14882493.thtg)
	e1:SetOperation(c14882493.thop)
	c:RegisterEffect(e1)
	-- ●把自己墓地1只光属性怪兽除外，选择自己场上1只怪兽才能发动。选择的怪兽的攻击力直到对方的结束阶段时上升500。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(14882493,1))  --"攻击力上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,14882494)
	e2:SetCost(c14882493.atkcost)
	e2:SetTarget(c14882493.atktg)
	e2:SetOperation(c14882493.atkop)
	c:RegisterEffect(e2)
end
-- e1 的发动代价：将这张卡以外的自己场上 1 只暗属性怪兽解放
function c14882493.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己场上是否存在这张卡以外的可解放暗属性怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsAttribute,1,e:GetHandler(),ATTRIBUTE_DARK) end
	-- 让玩家选择自己场上 1 只这张卡以外的可解放暗属性怪兽
	local g=Duel.SelectReleaseGroup(tp,Card.IsAttribute,1,1,e:GetHandler(),ATTRIBUTE_DARK)
	-- 以代价原因解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- 检索过滤条件：4 星、战士族、光属性且可以加入手卡的怪兽
function c14882493.filter(c)
	return c:IsLevel(4) and c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsAbleToHand()
end
-- e1 的发动目标：检查卡组中是否存在符合条件的怪兽并声明从卡组加入手卡的操作信息（漏设 CATEGORY_TOGRAVE 的 OperationInfo）
function c14882493.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己卡组是否存在可检索的目标怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c14882493.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 声明当前连锁将从自己卡组把 1 张卡加入手卡的操作信息（未同时声明手卡送墓的操作信息）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- e1 的效果处理：检索目标怪兽加入手卡并给对方确认，随后洗切手卡并选 1 张手卡以效果原因送去墓地
function c14882493.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择 1 只符合条件的怪兽
	local g=Duel.SelectMatchingCard(tp,c14882493.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选怪兽以效果原因加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 给对方确认加入手卡的卡
		Duel.ConfirmCards(1-tp,g)
		-- 提示自己选择要送去墓地的手卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 从自己手卡选择 1 张任意卡片（注意：此处未检查能否送墓）
		local tg=Duel.SelectMatchingCard(tp,nil,tp,LOCATION_HAND,0,1,1,nil)
		-- 洗切自己的手卡（防止对方追踪刚加入手卡的卡）
		Duel.ShuffleHand(tp)
		-- 中断效果处理，使之后的送墓与之前的检索视为不同时处理
		Duel.BreakEffect()
		-- 以效果原因将所选的 1 张手卡送去墓地（真实缺陷 [YGO402]：e1 的 Operation 确定会执行 Duel.SendtoGrave，但 e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH) 漏写了 CATEGORY_TOGRAVE，且 thtg 也漏设了送墓的 OperationInfo，会导致依赖效果 Category 判定的效果无法识别 e1 含送墓处理。正确做法是补上 +CATEGORY_TOGRAVE 并声明对应 OperationInfo）
		Duel.SendtoGrave(tg,REASON_EFFECT)
	end
end
-- e2 代价过滤条件：光属性且可以作为代价除外的怪兽
function c14882493.cfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsAbleToRemoveAsCost()
end
-- e2 的发动代价：从自己墓地选择 1 只光属性怪兽除外
function c14882493.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己墓地是否存在可作为代价除外的光属性怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c14882493.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示自己选择要除外的墓地怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择 1 只符合条件的光属性怪兽
	local g=Duel.SelectMatchingCard(tp,c14882493.cfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 以代价原因表侧除外所选怪兽
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- e2 的发动目标：选取自己场上 1 只表侧表示怪兽作为对象
function c14882493.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	-- 发动时检查自己场上是否存在可成为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示自己选择表侧表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选取自己场上 1 只表侧表示怪兽作为效果对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
-- e2 的效果处理：若对象怪兽仍与效果关联且表侧表示，则使其攻击力直到对方结束阶段结束上升 500
function c14882493.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象怪兽 tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 选择的怪兽的攻击力直到对方的结束阶段时上升500。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		e1:SetValue(500)
		tc:RegisterEffect(e1)
	end
end
