--Kumenyo, the Nine-Hued Deer
local s,id,o=GetID()
-- 初始化卡牌效果：设置超量召唤手续与苏生限制，并注册主要阶段更换超量素材效果(e1)以及按超量素材种族数量分别获得的抗效果破坏(e2)和抽卡阶段抽2张卡(e3)的永续效果
function s.initial_effect(c)
	-- 添加超量召唤手续：使用2只以上（最多99只）4星光属性或暗属性怪兽作为超量素材
	aux.AddXyzProcedure(c,s.matfilter,4,2,nil,nil,99)
	c:EnableReviveLimit()
	-- ①：自己·对方的主要阶段，把这张卡1个超量素材取除才能发动。从自己的手卡·墓地·除外状态把1张其他的卡在这张卡下面重叠作为超量素材。（这个卡名的①效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e1:SetCondition(s.ovcon)
	e1:SetCost(s.ovcost)
	e1:SetTarget(s.ovtg)
	e1:SetOperation(s.ovop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡有2种类以上种族的怪兽在作为超量素材中，这张卡不会被效果破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(1)
	e2:SetCondition(s.racecon(2))
	c:RegisterEffect(e2)
	-- ③：只要这张卡有3种类以上种族的怪兽在作为超量素材中，自己抽卡阶段的通常抽卡变成2张。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EFFECT_DRAW_COUNT)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTargetRange(1,0)
	e3:SetValue(2)
	e3:SetCondition(s.racecon(3))
	c:RegisterEffect(e3)
end
-- 超量素材过滤函数：检查怪兽的属性是否为光属性或暗属性
function s.matfilter(c)
	return c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK)
end
-- 效果①的发动条件：检查当前是否处于自己或对方的主要阶段
function s.ovcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前决斗阶段是否为主要阶段1或主要阶段2
	return Duel.IsMainPhase()
end
-- 效果①的代价函数：取除这张卡的1个超量素材，并记录被取除的卡以便后续排除选择
function s.ovcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
	-- 获取刚取除的1张超量素材卡对象
	local ct=Duel.GetOperatedGroup():GetFirst()
	e:SetLabelObject(ct)
	ct:CreateEffectRelation(e)
end
-- 过滤可作为超量素材的卡：检查卡片是否可以叠放为超量素材
function s.ovfilter(c)
	return c:IsCanOverlay()
end
-- 效果①的发动检测：确认己方手卡·墓地·除外区存在可作为超量素材的卡
function s.ovtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查阶段确认己方手卡·墓地·除外区至少有1张可叠放的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.ovfilter,tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
end
-- 效果①的处理函数：从己方手卡·墓地·除外区选择1张（排除本次代价取除的卡）叠放为这张卡的超量素材
function s.ovop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() then return end
	local ct=e:GetLabelObject()
	if not ct:IsRelateToChain() then ct=nil end
	-- 发送选择提示，要求玩家选择要作为超量素材的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
	-- 从己方手卡·墓地·除外区选择1张不受王家长眠之谷影响且不为本次代价卡的超量素材候选卡
	local mg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.ovfilter),tp,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,ct)
	if #mg==0 then return end
	-- 将选中的卡叠放到这张卡下面作为超量素材
	Duel.Overlay(c,mg)
end
-- 构造种族数量检查条件函数：判断这张卡的超量素材中怪兽卡的不同种族种类数是否不少于ct
function s.racecon(ct)
	return function(e)
		return e:GetHandler():GetOverlayGroup():Filter(Card.IsType,nil,TYPE_MONSTER):GetClassCount(Card.GetRace)>=ct
	end
end
