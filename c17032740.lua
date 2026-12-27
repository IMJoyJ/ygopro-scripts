--E・HERO カオス・ネオス
-- 效果：
-- 「元素英雄 新宇侠」＋「新空间侠·黑暗豹」＋「新空间侠·光辉青苔」
-- 把自己场上存在的上记的卡回到卡组的场合才能从融合卡组特殊召唤（不需要「融合」魔法卡）。结束阶段时这张卡回到融合卡组，场上存在的全部表侧表示怪兽变成盖放的状态。进行3次投掷硬币，进行表出现次数的以下处理。这个效果1回合只有1次在自己的主要阶段1才能使用。
-- ●3次：对方场上存在的全部怪兽破坏。
-- ●2次：这个回合对方场上表侧表示存在的效果怪兽全部效果无效化。
-- ●1次：自己场上存在的全部怪兽回到持有者手卡。
-- 【静态诊断核查：误报】YGO259 提示卡文提及「融合」(0x46) 但未检测字段代码。核查卡文可知其意为“不需要「融合」魔法卡”且「融合卡组」是额外卡组旧译名，脚本已用 aux.AddContactFusionProcedure 实现接触融合，逻辑上无需引用 0x46 字段。
function c17032740.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合素材手续：指定「元素英雄 新宇侠」「新空间侠·黑暗豹」「新空间侠·光辉青苔」3只怪兽为融合素材（不允许替代素材与常规融合）
	aux.AddFusionProcCode3(c,89943723,43237273,17732278,false,false)
	-- 添加接触融合手续：可将自己场上的上述素材卡送回卡组/额外卡组来特殊召唤这张卡
	aux.AddContactFusionProcedure(c,Card.IsAbleToDeckOrExtraAsCost,LOCATION_ONFIELD,0,aux.ContactFusionSendToDeck(c))
	-- 把自己场上存在的上记的卡回到卡组的场合才能从融合卡组特殊召唤（不需要「融合」魔法卡）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetValue(c17032740.splimit)
	c:RegisterEffect(e1)
	-- 注册「新空间」融合怪兽通用的结束阶段回到额外卡组的效果（并绑定 retop 处理与 set_category 分类回调）
	aux.EnableNeosReturn(c,c17032740.retop,c17032740.set_category)
	-- 进行3次投掷硬币，进行表出现次数的以下处理。这个效果1回合只有1次在自己的主要阶段1才能使用。●3次：对方场上存在的全部怪兽破坏。●2次：这个回合对方场上表侧表示存在的效果怪兽全部效果无效化。●1次：自己场上存在的全部怪兽回到持有者手卡。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(17032740,1))  --"投掷硬币"
	e5:SetCategory(CATEGORY_COIN+CATEGORY_DESTROY+CATEGORY_TOHAND)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetCondition(c17032740.coincon)
	e5:SetTarget(c17032740.cointg)
	e5:SetOperation(c17032740.coinop)
	c:RegisterEffect(e5)
end
c17032740.material_setcode=0x8
-- 定义特殊召唤限制函数：这张卡在额外卡组时不能通过此限制以外的方式特殊召唤
function c17032740.splimit(e,se,sp,st)
	return not e:GetHandler():IsLocation(LOCATION_EXTRA)
end
-- 为结束阶段返回额外卡组的效果动态设置 CATEGORY_MSET（改变怪兽为里侧盖放）分类
function c17032740.set_category(e,tp,eg,ep,ev,re,r,rp)
	e:SetCategory(CATEGORY_MSET)
end
-- 结束阶段时这张卡回到融合卡组，场上存在的全部表侧表示怪兽变成盖放的状态。
function c17032740.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	-- 将自身返回额外卡组并洗牌（REASON_EFFECT）
	Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	if c:IsLocation(LOCATION_EXTRA) then
		-- 获取双方场上所有表侧表示的怪兽
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		-- 将这些表侧表示怪兽全部变成里侧守备表示（盖放状态）
		Duel.ChangePosition(g,POS_FACEDOWN_DEFENSE)
	end
end
-- 检查投掷硬币效果的发动条件（仅限主要阶段1）
function c17032740.coincon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前阶段是否为主要阶段1（PHASE_MAIN1）
	return Duel.GetCurrentPhase()==PHASE_MAIN1
end
-- 设置投掷硬币效果的发动目标与操作信息
function c17032740.cointg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记操作信息：玩家 tp 进行3次投掷硬币（CATEGORY_COIN）
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,3)
end
-- 执行投掷硬币效果处理：投掷3次硬币并按正面次数执行对应效果
function c17032740.coinop(e,tp,eg,ep,ev,re,r,rp)
	-- 让己方玩家 tp 投掷3次硬币，结果存入 c1, c2, c3
	local c1,c2,c3=Duel.TossCoin(tp,3)
	if c1+c2+c3==3 then
		-- 正面为3次时：获取对方怪兽区的所有怪兽
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,nil)
		-- 将这些对方怪兽全部以效果破坏
		Duel.Destroy(g,REASON_EFFECT)
	elseif c1+c2+c3==2 then
		-- 正面为2次时：获取对方场上所有表侧表示的怪兽
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
		local c=e:GetHandler()
		local tc=g:GetFirst()
		while tc do
			-- ●2次：这个回合对方场上表侧表示存在的效果怪兽全部效果无效化（施加 EFFECT_DISABLE 使场上永续效果等无效，直到回合结束）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			-- ●2次：这个回合对方场上表侧表示存在的效果怪兽全部效果无效化（施加 EFFECT_DISABLE_EFFECT 使发动效果无效，直到回合结束；注意 e2 漏设 SetValue(RESET_TURN_SET)，详见第70行诊断）。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			-- 【真实脚本缺陷 - YGO307】单卡无效化效果 e2 (EFFECT_DISABLE_EFFECT) 缺少 SetValue(RESET_TURN_SET)。经核查 ocgcore/processor.cpp (第2067、4115行)，派生 EFFECT_DISABLE_CHAIN 时其 reset_flag 取自 deffect->get_value() 而非 deffect->reset_flag；此处未设置 value 导致值为 0，怪兽在连锁中变为里侧表示时已派生的无效状态可能无法正确重置。应补上 e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
			tc=g:GetNext()
		end
	elseif c1+c2+c3==1 then
		-- 正面为1次时：获取自己场上所有可以返回手卡的怪兽
		local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,LOCATION_MZONE,0,nil)
		-- 将这些怪兽全部以效果返回持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
