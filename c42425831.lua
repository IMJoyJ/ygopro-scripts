--雷遁封印式
-- 效果：
-- 1回合1次，可以让自己场上表侧表示存在的1只风属性怪兽回到卡组最下面，选择对方墓地最多2张卡从游戏中除外。
function c42425831.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- 1回合1次，可以让自己场上表侧表示存在的1只风属性怪兽回到卡组最下面，选择对方墓地最多2张卡从游戏中除外。【脚本缺陷/YGO402】效果e2漏写e2:SetCategory(CATEGORY_REMOVE)，虽在target中设置了SetOperationInfo，但未在效果对象上声明CATEGORY_REMOVE，依赖Effect.IsHasCategory的引擎/AI/提示判断将无法识别该效果为除外效果，应补写e2:SetCategory(CATEGORY_REMOVE)。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(42425831,0))  --"除外"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1)
	e2:SetCost(c42425831.cost)
	e2:SetTarget(c42425831.target)
	e2:SetOperation(c42425831.operation)
	c:RegisterEffect(e2)
end
-- 定义解放/回收代价的筛选函数cfilter：检查卡片是否为表侧表示、风属性且可作为代价返回卡组。
function c42425831.cfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WIND) and c:IsAbleToDeckAsCost()
end
-- 效果e2的代价函数cost：检查并要求自己场上1只表侧表示风属性怪兽作为代价返回卡组最下面。
function c42425831.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：确认自己怪兽区至少存在1只满足cfilter（表侧表示、风属性、可作为代价返回卡组）的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c42425831.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家tp发送选择提示消息HINTMSG_TODECK（请选择要返回卡组的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让tp从自己怪兽区选择1只满足cfilter的怪兽。
	local cg=Duel.SelectMatchingCard(tp,c42425831.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 以代价原因（REASON_COST）将选中的风属性怪兽返回持有者卡组最底端（SEQ_DECKBOTTOM）。
	Duel.SendtoDeck(cg,nil,SEQ_DECKBOTTOM,REASON_COST)
end
-- 效果e2的对象选择与操作信息函数target：校验转对象合法性，检查并选取对方墓地1～2张可除外的卡为对象，并设置除外操作信息。
function c42425831.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and chkc:IsAbleToRemove() end
	-- 发动前检查（chk==0）：确认对方墓地至少存在1张可被除外的卡作为效果对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向发动玩家tp发送选择提示消息HINTMSG_REMOVE（请选择要除外的卡）。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让tp从对方墓地选择1～2张可除外的卡作为本效果的连锁对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToRemove,tp,0,LOCATION_GRAVE,1,2,nil)
	-- 设置当前连锁的除外操作信息（CATEGORY_REMOVE），预计处理对方墓地中已选定对象g（数量为g:GetCount()）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,g:GetCount(),1-tp,LOCATION_GRAVE)
end
-- 效果e2的处理函数operation：获取连锁对象卡，过滤出仍与本效果有联系的卡后将其表侧除外。
function c42425831.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁在target阶段选定的全部对象卡组g。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not g or g:GetCount()==0 then return end
	local rg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 将仍与效果e关联的对方墓地对象卡rg以效果原因表侧表示除外。【脚本缺陷/YGO402】本行对应效果e2未调用e2:SetCategory(CATEGORY_REMOVE)，导致效果本体缺失CATEGORY_REMOVE分类标记，影响Effect.IsHasCategory等分类检测，应在e2注册前补上e2:SetCategory(CATEGORY_REMOVE)。
	Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
end
