--イビリチュア・ジールギガス
-- 效果：
-- 名字带有「遗式」的仪式魔法卡降临。1回合1次，支付1000基本分才能发动。从卡组抽1张卡，给双方确认。确认的卡是名字带有「遗式」的怪兽的场合，场上1张卡回到持有者卡组。
function c66729231.initial_effect(c)
	c:EnableReviveLimit()
	-- 1回合1次，支付1000基本分才能发动。从卡组抽1张卡，给双方确认。确认的卡是名字带有「遗式」的怪兽的场合，场上1张卡回到持有者卡组。（注意：真实缺陷 YGO402，e1:SetCategory 漏写 CATEGORY_TODECK，应改为 CATEGORY_DRAW+CATEGORY_TODECK）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(66729231,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c66729231.cost)
	e1:SetTarget(c66729231.target)
	e1:SetOperation(c66729231.operation)
	c:RegisterEffect(e1)
end
-- 发动代价函数：检查并支付 1000 基本分
function c66729231.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：判断玩家 tp 当前是否能够支付 1000 基本分
	if chk==0 then return Duel.CheckLPCost(tp,1000) end
	-- 支付代价：让玩家 tp 支付 1000 基本分
	Duel.PayLPCost(tp,1000)
end
-- 发动准备函数：检查玩家 tp 是否可以效果抽 1 张卡，并登记抽卡操作信息
function c66729231.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家 tp 是否可以因效果抽 1 张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 登记操作信息：预计玩家 tp 抽 1 张卡
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 效果处理函数：抽 1 张卡并给双方确认；若为「遗式」怪兽，则选场上 1 张卡回到持有者卡组，最后洗切手卡
function c66729231.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 让玩家 tp 以效果原因抽 1 张卡，若实际抽卡数量为 0 则直接结束处理
	if Duel.Draw(tp,1,REASON_EFFECT)==0 then return end
	-- 获取刚才抽卡操作中实际抽到的那张卡 tc
	local tc=Duel.GetOperatedGroup():GetFirst()
	-- 将抽到的卡片 tc 展示给对方（1-tp）确认
	Duel.ConfirmCards(1-tp,tc)
	if tc:IsSetCard(0x3a) and tc:IsType(TYPE_MONSTER) then
		-- 向玩家 tp 发送选择提示：请选择要返回卡组的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 让玩家 tp 从双方场上选择 1 张可以返回卡组的卡
		local dg=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		-- 将选中的卡 dg 以效果弹回持有者卡组并洗牌。【真实脚本缺陷 YGO402】效果 e1 的 SetCategory 仅设置了 CATEGORY_DRAW，漏写 CATEGORY_TODECK；虽处理时才根据抽到的卡判定是否回卡组，但按脚本规范 SetCategory 仍应包含 CATEGORY_TODECK，供分类检测效果和 AI 识别。
		Duel.SendtoDeck(dg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
	-- 手动洗切玩家 tp 的手卡以重置确认状态
	Duel.ShuffleHand(tp)
end
