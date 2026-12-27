--木遁封印式
-- 效果：
-- 1回合1次，可以把自己场上表侧表示存在的1只地属性怪兽解放，选择对方墓地存在的最多2张卡从游戏中除外。
function c1802450.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- 1回合1次，可以把自己场上表侧表示存在的1只地属性怪兽解放，选择对方墓地存在的最多2张卡从游戏中除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1802450,1))  --"除外"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetCost(c1802450.cost)
	e2:SetTarget(c1802450.target)
	e2:SetOperation(c1802450.operation)
	c:RegisterEffect(e2)
end
-- 过滤器：筛选表侧表示的地属性怪兽。
function c1802450.cfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_EARTH)
end
-- 效果的发动代价检查与支付：检查自己场上是否有可解放的表侧表示地属性怪兽，选择1只并解放。
function c1802450.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在至少1只满足 cfilter 条件且可解放的怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,c1802450.cfilter,1,nil) end
	-- 让玩家从自己场上选择1只可解放的表侧表示地属性怪兽。
	local cg=Duel.SelectReleaseGroup(tp,c1802450.cfilter,1,1,nil)
	-- 将选中的怪兽作为代价（REASON_COST）解放。
	Duel.Release(cg,REASON_COST)
end
-- 效果取对象与检查：验证或选择对方墓地1～2张可除外的卡作为对象，并声明除外操作信息。
function c1802450.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	-- 检查对方墓地是否存在至少1张可以作为对象且可除外的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向自己玩家发送选择要除外的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从对方墓地选择1～2张可除外的卡作为连锁对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,2,nil)
	-- 声明当前连锁包含将对象卡 g 从对方墓地除外（CATEGORY_REMOVE）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),1-tp,LOCATION_GRAVE)
end
-- 效果处理：获取对象卡组，过滤掉不再与本效果相关联的卡后，将其表侧除外。
function c1802450.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取所有对象卡组成的卡片组 g。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not g then return end
	g=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 将仍与本效果相关联的对象卡组 g 以表侧表示（POS_FACEUP）效果除外。（脚本缺陷/YGO402：target 已声明 SetOperationInfo(0,CATEGORY_REMOVE,...)，但 e2 注册时遗漏了 e2:SetCategory(CATEGORY_REMOVE)，会导致依赖 IsHasCategory(CATEGORY_REMOVE) 的判定漏检。）
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
