--ファーニマル・ウィング
-- 效果：
-- 「毛绒动物之翼」的效果1回合只能使用1次。
-- ①：自己场上有「玩具罐」存在的场合，把墓地的这张卡除外，以自己墓地1只「毛绒动物」怪兽为对象才能发动。那只怪兽除外，自己从卡组抽1张。那之后，以下效果可以适用。
-- ●选自己场上1张「玩具罐」送去墓地，自己从卡组抽1张。
function c72413000.initial_effect(c)
	-- ①：自己场上有「玩具罐」存在的场合，把墓地的这张卡除外，以自己墓地1只「毛绒动物」怪兽为对象才能发动。那只怪兽除外，自己从卡组抽1张。那之后，以下效果可以适用。●选自己场上1张「玩具罐」送去墓地，自己从卡组抽1张。（【真实脚本缺陷/YGO402】SetCategory未包含CATEGORY_TOGRAVE，见id=21）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,72413000)
	e1:SetCondition(c72413000.condition)
	-- 发动代价：将墓地的这张卡自身除外（aux.bfgcost）
	e1:SetCost(aux.bfgcost)
	e1:SetTarget(c72413000.target)
	e1:SetOperation(c72413000.operation)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选场上表侧表示的「玩具罐」(70245411)
function c72413000.cfilter(c)
	return c:IsFaceup() and c:IsCode(70245411)
end
-- 发动条件函数：检查自己场上是否存在表侧表示的「玩具罐」
function c72413000.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己tp场上是否存在至少1张满足cfilter的表侧表示「玩具罐」
	return Duel.IsExistingMatchingCard(c72413000.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- 过滤函数：筛选墓地中可被除外的「毛绒动物」(0xa9)怪兽
function c72413000.filter(c)
	return c:IsSetCard(0xa9) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- Target函数：检查己方能否抽1张卡及墓地是否存在除自身外可作为对象的「毛绒动物」怪兽，选择1只为对象并设置除外操作信息
function c72413000.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c72413000.filter(chkc) end
	-- 发动前检查己方能否效果抽1张卡，且墓地中存在至少1只除自身外满足filter的「毛绒动物」怪兽
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingTarget(c72413000.filter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 向己方发送提示消息：请选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只符合filter的「毛绒动物」怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c72413000.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置当前连锁的除外操作信息：预计除外墓地中选定的对象卡g
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,tp,LOCATION_GRAVE)
end
-- 过滤函数：筛选场上表侧表示且可被送去墓地的「玩具罐」(70245411)
function c72413000.tgfilter(c)
	return c:IsFaceup() and c:IsCode(70245411) and c:IsAbleToGrave()
end
-- Operation函数：先除外对象怪兽并抽1张卡；若均成功且场上仍有可送墓的「玩具罐」且己方仍可抽卡，则可选择将1张「玩具罐」送去墓地并再抽1张卡
function c72413000.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的墓地对象怪兽tc
	local tc=Duel.GetFirstTarget()
	-- 若tc仍与效果相关联，则以效果原因将其表侧表示除外并确认除外成功
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0
		-- 从卡组效果抽1张卡成功，且自己场上仍存在至少1张可送去墓地的表侧表示「玩具罐」
		and Duel.Draw(tp,1,REASON_EFFECT)~=0 and Duel.IsExistingMatchingCard(c72413000.tgfilter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 检查己方仍可效果抽1张卡，并弹窗询问是否将「玩具罐」送入墓地再抽1张卡
		and Duel.IsPlayerCanDraw(tp,1) and Duel.SelectYesNo(tp,aux.Stringid(72413000,0)) then  --"是否将「玩具罐」送入墓地，抽1张牌？"
		-- 中断当前效果处理，使后续送墓抽卡与前述除外抽卡视为不同时处理（会影响时点判定）
		Duel.BreakEffect()
		-- 向己方发送提示消息：请选择要送去墓地的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 让己方从自己场上选择1张满足tgfilter的表侧表示「玩具罐」
		local g=Duel.SelectMatchingCard(tp,c72413000.tgfilter,tp,LOCATION_ONFIELD,0,1,1,nil)
		-- 将选中的「玩具罐」以效果原因送去墓地并确认进入墓地。【真实脚本缺陷/YGO402】发动型效果e1的Operation在此实际调用了Duel.SendtoGrave，但第8行e1:SetCategory仅写了CATEGORY_REMOVE+CATEGORY_DRAW，漏写了CATEGORY_TOGRAVE；这会导致依赖CATEGORY_TOGRAVE的连锁/效果检测及AI判断不完整。修复思路：在SetCategory中补上CATEGORY_TOGRAVE（改为CATEGORY_REMOVE+CATEGORY_DRAW+CATEGORY_TOGRAVE）。
		if Duel.SendtoGrave(g,REASON_EFFECT)~=0 and g:GetFirst():IsLocation(LOCATION_GRAVE) then
			-- 「玩具罐」成功送入墓地后，己方再以效果原因从卡组抽1张卡
			Duel.Draw(tp,1,REASON_EFFECT)
		end
	end
end
