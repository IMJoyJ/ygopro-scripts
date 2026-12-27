--ハンドレス・フェイク
-- 效果：
-- 自己场上有名字带有「永火」的怪兽表侧表示存在的场合，1回合只有1次，可以直到下次的自己的准备阶段时把自己手卡全部里侧表示从游戏中除外。
function c40555959.initial_effect(c)
	-- 卡的发动效果（永续陷阱）：发动时若有表侧表示「永火」怪兽与可除外手卡，可一并适用「把自己的手卡全部里侧表示除外」的效果。（注意：e1 调用 remop 执行 Duel.Remove，却未调用 SetCategory(CATEGORY_REMOVE)，存在真实缺陷 YGO402）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetOperation(c40555959.activate)
	c:RegisterEffect(e1)
	-- 自己场上有名字带有「永火」的怪兽表侧表示存在的场合，1回合只有1次，可以直到下次的自己的准备阶段时把自己手卡全部里侧表示从游戏中除外。（补充提示：e2 同样漏写了 SetCategory(CATEGORY_REMOVE)）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetDescription(aux.Stringid(40555959,0))  --"手卡除外"
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetCondition(c40555959.remcon)
	e2:SetTarget(c40555959.remtg)
	e2:SetOperation(c40555959.remop)
	c:RegisterEffect(e2)
end
-- 卡的发动结算处理：满足手卡可里侧除外且自己场上有表侧表示「永火」怪兽时，询问玩家是否同时适用除外效果，并打上本回合已使用标记。
function c40555959.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己手卡中是否存在至少1张可被里侧表示除外的卡。
	if Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,nil,tp,POS_FACEDOWN)
		-- 检查自己怪兽区是否存在表侧表示的「永火」怪兽。
		and Duel.IsExistingMatchingCard(c40555959.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 询问玩家是否在卡片发动的同时直接适用手卡除外效果。
		and Duel.SelectYesNo(tp,aux.Stringid(40555959,1)) then  --"是否要除外手卡？"
		c40555959.remop(e,tp,eg,ep,ev,re,r,rp)
		e:GetHandler():RegisterFlagEffect(40555959,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
		e:GetHandler():RegisterFlagEffect(0,RESET_CHAIN,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(40555959,2))  --"发动同时使用效果"
	end
end
-- 定义自己场上「永火」怪兽的筛选条件：表侧表示且字段为「永火」（0xb）。
function c40555959.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xb)
end
-- e2 效果的发动条件：自己场上存在表侧表示的「永火」怪兽。
function c40555959.remcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定自己怪兽区是否存在表侧表示的「永火」怪兽。
	return Duel.IsExistingMatchingCard(c40555959.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- e2 效果的发动检查：本卡本回合尚未使用过除外效果（FlagEffect==0）且手卡有可里侧除外的卡。
function c40555959.remtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(40555959)==0
		-- 发动前确认自己手卡中至少存在1张可被里侧表示除外的卡。
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,LOCATION_HAND,0,1,nil,tp,POS_FACEDOWN) end
	-- 登记除外效果的操作信息，预计除外自己手卡中的卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_HAND)
	e:GetHandler():RegisterFlagEffect(40555959,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- 手卡除外效果的实际处理：将自己手卡全部里侧表示除外，并注册延迟效果在下次自己准备阶段将仍带标记的卡回到手卡。
function c40555959.remop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己手卡中所有可被里侧表示除外的卡片组。
	local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_HAND,0,nil,tp,POS_FACEDOWN)
	if g:GetCount()>0 then
		-- 【真实缺陷 / YGO402】以效果原因将手卡全部里侧表示除外。但调用本函数的发动型效果 e1（卡的发动）未设置 SetCategory(CATEGORY_REMOVE)（e2 亦漏写 SetCategory(CATEGORY_REMOVE)）。这会导致依赖 e:GetCategory() 的引擎/静态/AI 分类检查无法识别本效果包含除外操作。正确做法是在 e1 和 e2 上都补充 SetCategory(CATEGORY_REMOVE)。
		Duel.Remove(g,POS_FACEDOWN,REASON_EFFECT)
		-- 注册在下次自己准备阶段执行的延迟处理：保留除外卡片组引用并给每张被除外的卡打上标记，待下次自己准备阶段筛选出仍带标记的卡返回手卡。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_STANDBY)
		e1:SetReset(RESET_PHASE+PHASE_STANDBY+RESET_SELF_TURN,1)
		e1:SetCountLimit(1)
		e1:SetCondition(c40555959.retcon)
		e1:SetOperation(c40555959.retop)
		e1:SetLabelObject(g)
		-- 向自己玩家注册在下次自己准备阶段将除外手卡返回手卡的全局延迟效果。
		Duel.RegisterEffect(e1,tp)
		g:KeepAlive()
		local tc=g:GetFirst()
		while tc do
			tc:RegisterFlagEffect(40555959,RESET_EVENT+RESETS_STANDARD,0,1)
			tc=g:GetNext()
		end
	end
end
-- 定义返回手卡的筛选条件：卡片上仍带有本卡（40555959）的标识效果（未被移走或重新洗牌重置）。
function c40555959.retfilter(c)
	return c:GetFlagEffect(40555959)~=0
end
-- 延迟返回效果的触发条件：当前回合玩家为自己（tp）。
function c40555959.retcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是否为自己的准备阶段。
	return Duel.GetTurnPlayer()==tp
end
-- 延迟返回效果的处理：从持续保存的卡片组中筛出仍带有标记的卡，释放卡片组引用，并将符合条件的卡回到手卡。
function c40555959.retop(e,tp,eg,ep,ev,re,r,rp)
	local g=e:GetLabelObject()
	local sg=g:Filter(c40555959.retfilter,nil)
	g:DeleteGroup()
	if sg:GetCount()>0 then
		-- 以效果原因将符合条件的被除外卡片返回各自持有者手卡。
		Duel.SendtoHand(sg,nil,REASON_EFFECT)
	end
end
