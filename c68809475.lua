--コアキメイル・スピード
-- 效果：
-- 这张卡的控制者在每次自己的结束阶段从手卡把1张「核成兽的钢核」送去墓地或把手卡1只机械族怪兽给对方观看。或者都不进行让这张卡破坏。只要这张卡在场上表侧表示存在，自己的抽卡阶段时抽到的卡是「核成兽的钢核」的场合，可以把那张卡给对方观看让自己再抽1张卡。
function c68809475.initial_effect(c)
	-- 记录该卡卡文记载了「核成兽的钢核」（36623431）
	aux.AddCodeList(c,36623431)
	-- 这张卡的控制者在每次自己的结束阶段从手卡把1张「核成兽的钢核」送去墓地或把手卡1只机械族怪兽给对方观看。或者都不进行让这张卡破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c68809475.mtcon)
	e1:SetOperation(c68809475.mtop)
	c:RegisterEffect(e1)
	-- 只要这张卡在场上表侧表示存在，自己的抽卡阶段时抽到的卡是「核成兽的钢核」的场合，可以把那张卡给对方观看让自己再抽1张卡。（【真实脚本缺陷 / YGO316】e2 完全省略了 e2:SetCategory(CATEGORY_DRAW)。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(68809475,3))  --"抽卡"
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DRAW)
	e2:SetCondition(c68809475.drcon)
	e2:SetCost(c68809475.drcost)
	e2:SetTarget(c68809475.drtg)
	e2:SetOperation(c68809475.drop)
	c:RegisterEffect(e2)
end
-- 维持代价条件函数：仅在自己的回合结束阶段触发
function c68809475.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为控制者本人
	return Duel.GetTurnPlayer()==tp
end
-- 维持选项过滤函数1：筛选手卡中可作为代价送去墓地的「核成兽的钢核」（36623431）
function c68809475.cfilter1(c)
	return c:IsCode(36623431) and c:IsAbleToGraveAsCost()
end
-- 维持选项过滤函数2：筛选手卡中处于未公开状态的机械族怪兽
function c68809475.cfilter2(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_MACHINE) and not c:IsPublic()
end
-- 维持代价处理函数：按手卡情况弹出选项，让控制者选择送墓钢核、展示机械族怪兽或破坏这张卡
function c68809475.mtop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 显示选中提示动画以标示正在处理维持代价的这张卡
	Duel.HintSelection(Group.FromCards(c))
	-- 获取手卡中所有可作为代价送去墓地的「核成兽的钢核」
	local g1=Duel.GetMatchingGroup(c68809475.cfilter1,tp,LOCATION_HAND,0,nil)
	-- 获取手卡中所有未公开的机械族怪兽
	local g2=Duel.GetMatchingGroup(c68809475.cfilter2,tp,LOCATION_HAND,0,nil)
	local select=2
	if g1:GetCount()>0 and g2:GetCount()>0 then
		-- 当钢核与机械族怪兽同时满足条件时，让控制者在三项（送墓钢核/展示机械族/自毁）中选择
		select=Duel.SelectOption(tp,aux.Stringid(68809475,0),aux.Stringid(68809475,1),aux.Stringid(68809475,2))  --"选择一张「核成兽的钢核」送去墓地/选择一张机械族怪兽给对方观看/破坏「核成高速鸟」"
	elseif g1:GetCount()>0 then
		-- 当仅满足钢核条件时，让控制者在两项（送墓钢核/自毁）中选择
		select=Duel.SelectOption(tp,aux.Stringid(68809475,0),aux.Stringid(68809475,2))  --"选择一张「核成兽的钢核」送去墓地/破坏「核成高速鸟」"
		if select==1 then select=2 end
	elseif g2:GetCount()>0 then
		-- 当仅满足机械族怪兽条件时，让控制者在两项（展示机械族/自毁）中选择
		select=Duel.SelectOption(tp,aux.Stringid(68809475,1),aux.Stringid(68809475,2))+1  --"选择一张机械族怪兽给对方观看/破坏「核成高速鸟」"
	else
		-- 当两者均不满足时，仅显示破坏「核成高速鸟」选项
		select=Duel.SelectOption(tp,aux.Stringid(68809475,2))  --"破坏「核成高速鸟」"
		select=2
	end
	if select==0 then
		-- 向控制者发送提示信息：请选择要送去墓地的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		local g=g1:Select(tp,1,1,nil)
		-- 以代价原因（REASON_COST）将所选的「核成兽的钢核」送去墓地
		Duel.SendtoGrave(g,REASON_COST)
	elseif select==1 then
		-- 向控制者发送提示信息：请选择给对方确认的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		local g=g2:Select(tp,1,1,nil)
		-- 将所选的机械族怪兽向对方展示确认
		Duel.ConfirmCards(1-tp,g)
		-- 手动洗切控制者的手卡
		Duel.ShuffleHand(tp)
	else
		-- 以代价原因（REASON_COST）破坏这张卡自身
		Duel.Destroy(c,REASON_COST)
	end
end
-- 抽卡效果代价过滤函数：筛选处于未公开状态的「核成兽的钢核」（36623431）
function c68809475.filter(c)
	return c:IsCode(36623431) and not c:IsPublic()
end
-- 抽卡效果条件函数：确认是自己抽卡阶段由自己进行的抽卡
function c68809475.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断抽卡玩家为控制者、当前为控制者回合且处于抽卡阶段
	return ep==tp and Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_DRAW
end
-- 抽卡效果代价函数：确认抽到的卡中包含未公开的「核成兽的钢核」，将其向对方展示并洗切手卡
function c68809475.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c68809475.filter,1,nil) end
	local g=eg:Filter(c68809475.filter,nil)
	if g:GetCount()==1 then
		-- 将抽到的唯一1张符合条件的「核成兽的钢核」展示给对方确认
		Duel.ConfirmCards(1-tp,g)
		-- 手动洗切控制者的手卡
		Duel.ShuffleHand(tp)
	else
		-- 向控制者发送提示信息：请选择给对方确认的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 将所选的「核成兽的钢核」展示给对方确认
		Duel.ConfirmCards(1-tp,sg)
		-- 手动洗切控制者的手卡
		Duel.ShuffleHand(tp)
	end
end
-- 抽卡效果校验函数：确认控制者可以效果抽1张卡，设置对象玩家与抽卡数量并声明抽卡操作信息（注意：e2 遗漏了 SetCategory(CATEGORY_DRAW)）
function c68809475.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认控制者当前可以再抽1张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	-- 设置当前连锁的对象玩家为控制者本人（tp）
	Duel.SetTargetPlayer(tp)
	-- 设置当前连锁的对象参数（抽卡数量）为1
	Duel.SetTargetParam(1)
	-- 【真实脚本缺陷 / YGO316】顶层无条件声明了 Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)，但效果 e2 注册时完全省略了 SetCategory(CATEGORY_DRAW)。影响：依赖 Effect.IsHasCategory(CATEGORY_DRAW) 的效果/AI/静态检测无法识别 e2 为抽卡效果。正确做法：在 e2 初始化时补充 e2:SetCategory(CATEGORY_DRAW)。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- 抽卡效果处理函数：确认这张卡仍在场上表侧表示且与效果有联系后，让控制者再抽1张卡
function c68809475.drop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsFacedown() or not e:GetHandler():IsRelateToEffect(e) then return end
	-- 获取当前连锁保存的对象玩家与抽卡数量
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果原因（REASON_EFFECT）让指定玩家抽取指定数量的卡
	Duel.Draw(p,d,REASON_EFFECT)
end
