--創世竜
-- 效果：
-- 1回合1次，可以从手卡把1只龙族怪兽送去墓地，把自己墓地存在的1只龙族怪兽加入手卡。这张卡从场上送去墓地时，可以让自己墓地存在的龙族怪兽全部回到卡组。
function c31038159.initial_effect(c)
	-- ①：1回合1次，从手卡把1只龙族怪兽送去墓地，以自己墓地1只龙族怪兽为对象才能发动。那只龙族怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(31038159,0))  --"加入手卡"
	e1:SetCategory(CATEGORY_TOHAND)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c31038159.thcost)
	e1:SetTarget(c31038159.thtg)
	e1:SetOperation(c31038159.thop)
	c:RegisterEffect(e1)
	-- ②：这张卡从场上送去墓地时才能发动。自己墓地的龙族怪兽全部回到卡组。【缺陷提示(YGO384)：②效果tdtg的SetOperationInfo未规范声明全部数量与LOCATION_GRAVE且tdop缺少王家长眠之谷校验/过滤，详见第63行】
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(31038159,1))  --"返回卡组"
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c31038159.tdcon)
	e2:SetTarget(c31038159.tdtg)
	e2:SetOperation(c31038159.tdop)
	c:RegisterEffect(e2)
end
-- 定义①效果代价的过滤条件：可作为代价送去墓地的龙族怪兽
function c31038159.cfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsAbleToGraveAsCost()
end
-- ①效果的代价函数：检查手卡有可送墓的龙族怪兽，并将1只送去墓地
function c31038159.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1只可作为代价送去墓地的龙族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c31038159.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 从自己手卡选择1只符合条件的龙族怪兽作为代价丢弃（送去墓地）
	Duel.DiscardHand(tp,c31038159.cfilter,1,1,REASON_COST)
end
-- 定义①效果回收对象的过滤条件：可加入手卡的龙族怪兽
function c31038159.thfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsAbleToHand()
end
-- ①效果的目标函数：检查并选择自己墓地1只龙族怪兽作为对象，登记加入手卡信息
function c31038159.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c31038159.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1只可成为对象并加入手卡的龙族怪兽
	if chk==0 then return Duel.IsExistingTarget(c31038159.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己弹出提示信息：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1只龙族怪兽设为本连锁的对象
	local g=Duel.SelectTarget(tp,c31038159.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记回收操作信息：预计将选中的1张对象卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ①效果的处理函数：若对象卡仍与效果有联系，则将其加入手卡并给对方确认
function c31038159.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁的第一个对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 把对象怪兽以效果原因加入持有者的手卡
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 将加入手卡的这张卡给对方确认
		Duel.ConfirmCards(1-tp,tc)
	end
end
-- ②效果的发动条件：这张卡是从场上送去墓地的
function c31038159.tdcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 定义②效果的过滤条件：可以回到卡组的龙族怪兽
function c31038159.tdfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsAbleToDeck()
end
-- ②效果的目标函数：确认自己墓地存在可回卡组的龙族怪兽并登记返回卡组信息
function c31038159.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少1只可回到卡组的龙族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c31038159.tdfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 获取发动时自己墓地所有可回到卡组的龙族怪兽
	local g=Duel.GetMatchingGroup(c31038159.tdfilter,tp,LOCATION_GRAVE,0,nil)
	-- 登记返回卡组操作信息（注：此处数量硬编码为1且未填tp与LOCATION_GRAVE，详见第63行缺陷说明）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- ②效果的处理函数：重新获取自己墓地所有可回到卡组的龙族怪兽并全部洗回卡组
function c31038159.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实脚本缺陷/YGO384】纯墓地非取对象结算将卡离墓，但对应tdtg第60行SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)将数量硬编码为1（实际为全部）且缺少tp与LOCATION_GRAVE参数，同时本行重新取卡组时也未配合aux.NecroValleyFilter或aux.NecroValleyNegateCheck做王家长眠之谷校验。建议在tdtg中规范声明SetOperationInfo(0,CATEGORY_TODECK,g,g:GetCount(),tp,LOCATION_GRAVE)，并在tdop中使用aux.NecroValleyFilter过滤或NecroValleyNegateCheck校验。
	local g=Duel.GetMatchingGroup(c31038159.tdfilter,tp,LOCATION_GRAVE,0,nil)
	-- 将选出的龙族怪兽全部以效果原因返回卡组并洗牌
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
