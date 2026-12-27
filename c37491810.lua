--パラメタルフォーゼ・アゾートレス
-- 效果：
-- ←8 【灵摆】 8→
-- 这个卡名的灵摆效果1回合只能使用1次。
-- ①：自己场上的表侧表示的「炼装」卡被效果破坏的场合，以场上1张表侧表示的卡为对象才能发动。那张卡破坏。
-- 【怪兽效果】
-- 「炼装」怪兽＋融合怪兽
-- 这个卡名的①的怪兽效果1回合只能使用1次。
-- ①：这张卡从额外卡组的特殊召唤成功的场合，以对方场上1张卡为对象才能发动。从自己的额外卡组让2只表侧表示的灵摆怪兽回到卡组，作为对象的卡破坏。
-- ②：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c37491810.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张融合灵摆怪兽添加灵摆属性（因属于融合怪兽，active_effect传false，不注册从手卡作为魔法卡发动的效果）
	aux.EnablePendulumAttribute(c,false)
	-- 设定融合召唤条件：「炼装」怪兽＋融合怪兽
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0xe1),aux.FilterBoolFunction(Card.IsFusionType,TYPE_FUSION),true)
	-- 【灵摆效果】①：自己场上的表侧表示的「炼装」卡被效果破坏的场合，以场上1张表侧表示的卡为对象才能发动。那张卡破坏。（这个卡名的灵摆效果1回合只能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(37491810,0))
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_DESTROYED)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCountLimit(1,37491810)
	e1:SetCondition(c37491810.despcon)
	e1:SetTarget(c37491810.desptg)
	e1:SetOperation(c37491810.despop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】①：这张卡从额外卡组的特殊召唤成功的场合，以对方场上1张卡为对象才能发动。从自己的额外卡组让2只表侧表示的灵摆怪兽回到卡组，作为对象的卡破坏。（这个卡名的①的怪兽效果1回合只能使用1次）（注：YGO402真实缺陷——e2仅写了SetCategory(CATEGORY_DESTROY)，漏掉了CATEGORY_TODECK，详见id 29）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(37491810,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,37491811)
	e2:SetCondition(c37491810.desmcon)
	e2:SetTarget(c37491810.desmtg)
	e2:SetOperation(c37491810.desmop)
	c:RegisterEffect(e2)
	-- 【怪兽效果】②：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(98452268,2))
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_DESTROYED)
	e5:SetProperty(EFFECT_FLAG_DELAY)
	e5:SetCondition(c37491810.pencon)
	e5:SetTarget(c37491810.pentg)
	e5:SetOperation(c37491810.penop)
	c:RegisterEffect(e5)
end
-- 灵摆效果e1的事件筛选函数：检查卡片是否因效果破坏、原本为自己场上表侧表示的「炼装」卡
function c37491810.filter(c,tp)
	return c:IsReason(REASON_EFFECT) and c:IsPreviousSetCard(0xe1)
		and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
end
-- e1的发动条件：被破坏的卡组中存在符合条件（自己场上表侧表示且因效果破坏的「炼装」卡）的卡片
function c37491810.despcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c37491810.filter,1,nil,tp)
end
-- e1的目标处理函数：检查双方场上存在表侧表示的卡，选取1张作为对象并登记破坏操作信息
function c37491810.desptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsFaceup() end
	-- 检查双方场上是否存在至少1张表侧表示的卡
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 设置选择提示信息为“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 选取双方场上1张表侧表示的卡作为破坏对象
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 登记操作信息：破坏所选的那1张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- e1的效果处理函数：确认目标仍与效果保持联系后将其破坏
function c37491810.despop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果破坏对象卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- 怪兽效果①e2的发动条件：确认这张卡是从额外卡组特殊召唤成功的
function c37491810.desmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonLocation(LOCATION_EXTRA)
end
-- e2的回卡组筛选函数：自己额外卡组表侧表示且可回到卡组的灵摆怪兽
function c37491810.desmfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsAbleToDeck()
end
-- e2的目标处理函数：检查对方场上有卡且自己额外卡组有至少2只表侧灵摆怪兽，选取对方场上1张卡为对象并登记回卡组与破坏的操作信息
function c37491810.desmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() end
	-- 检查对方场上是否有至少1张卡，且自己额外卡组中是否有至少2只符合条件的表侧灵摆怪兽
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) and Duel.IsExistingMatchingCard(c37491810.desmfilter,tp,LOCATION_EXTRA,0,2,nil) end
	-- 设置选择提示信息为“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 选取对方场上1张卡作为破坏对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 登记操作信息：从自己额外卡组让2张卡回到卡组
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,2,tp,LOCATION_EXTRA)
	-- 登记操作信息：破坏作为对象的那1张卡
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- e2的效果处理函数：从自己额外卡组选2只表侧灵摆怪兽洗回卡组，成功回到卡组/额外卡组后破坏作为对象的对方场上的卡
function c37491810.desmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的对方场上的对象卡
	local tc=Duel.GetFirstTarget()
	-- 设置选择提示信息为“请选择要返回卡组的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己额外卡组选择2只表侧表示的灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,c37491810.desmfilter,tp,LOCATION_EXTRA,0,2,2,nil)
	-- 手动播放所选2只灵摆怪兽的选定高亮动画
	Duel.HintSelection(g)
	-- 将所选2只灵摆怪兽洗回卡组并检查是否成功回到卡组或额外卡组，且对象卡仍与效果保持联系（真实脚本缺陷/元数据遗漏，YGO402：让2只表侧灵摆怪兽回卡组是本效果必做处理，且desmtg第79行已明确设置CATEGORY_TODECK的OperationInfo，但e2定义处仅写了SetCategory(CATEGORY_DESTROY)而漏了CATEGORY_TODECK，会导致依赖effect:GetCategory()判定回卡组效果的交互无法正确识别。正确写法：改为e2:SetCategory(CATEGORY_DESTROY+CATEGORY_TODECK)）
	if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK+LOCATION_EXTRA) and tc:IsRelateToEffect(e) then
		-- 以效果破坏作为对象的对方场上的卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- 怪兽效果②e5的发动条件：确认这张卡被破坏前位于怪兽区域且当前为表侧表示（额外卡组表侧表示）
function c37491810.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- e5的目标处理函数：检查自己的左右灵摆区域是否至少有一个空位
function c37491810.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己左侧（seq=0）或右侧（seq=1）灵摆区域是否存在空位
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- e5的效果处理函数：确认这张卡仍与效果保持联系后将其表侧表示放置到自己的灵摆区域
function c37491810.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示移动并放置到自己的灵摆区域（并适用其灵摆效果）
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
