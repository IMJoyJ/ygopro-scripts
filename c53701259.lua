--覚醒の三幻魔
-- 效果：
-- ①：得到自己场上的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」种类数量的以下效果。
-- ●1种类以上：每次对方对怪兽的召唤·特殊召唤成功，自己回复那些怪兽的攻击力数值的基本分。
-- ●2种类以上：对方场上的怪兽发动的效果无效化。
-- ●3种类：被送去对方墓地的怪兽不去墓地而除外。
-- ②：自己回合1次，自己场上有10星怪兽存在的场合才能发动。从自己墓地选1张永续陷阱卡加入手卡。
function c53701259.initial_effect(c)
	-- 记录这张卡的卡文记载了「神炎皇 乌利亚」(6007213)、「降雷皇 哈蒙」(32491822)、「幻魔皇 拉比艾尔」(69890967)的卡名
	aux.AddCodeList(c,6007213,32491822,69890967)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：●1种类以上：每次对方对怪兽的召唤成功，自己回复那些怪兽的攻击力数值的基本分。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetRange(LOCATION_SZONE)
	e2:SetLabel(1)
	e2:SetCondition(c53701259.lpcon)
	e2:SetOperation(c53701259.lpop1)
	c:RegisterEffect(e2)
	-- ①：●1种类以上：每次对方对怪兽的特殊召唤成功（非连锁处理中），自己回复那些怪兽的攻击力数值的基本分。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_SZONE)
	e3:SetLabel(1)
	e3:SetCondition(c53701259.lpcon1)
	e3:SetOperation(c53701259.lpop1)
	c:RegisterEffect(e3)
	-- ①：●1种类以上：对方在连锁处理中特殊召唤怪兽成功时，先记录这些怪兽并注册连锁结束标记，待该连锁处理结束后统一回复基本分
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetLabel(1)
	e4:SetCondition(c53701259.regcon)
	e4:SetOperation(c53701259.regop)
	c:RegisterEffect(e4)
	-- ①：●1种类以上：在连锁处理结束时，读取e4记录的对方在连锁中特殊召唤的怪兽并统一回复其攻击力合计数值的基本分
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e5:SetCode(EVENT_CHAIN_SOLVED)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCondition(c53701259.lpcon2)
	e5:SetOperation(c53701259.lpop2)
	e5:SetLabelObject(e4)
	c:RegisterEffect(e5)
	-- ①：●2种类以上：对方场上的怪兽发动的效果无效化。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e6:SetCode(EVENT_CHAIN_SOLVING)
	e6:SetRange(LOCATION_SZONE)
	e6:SetLabel(2)
	e6:SetCondition(c53701259.discon)
	e6:SetOperation(c53701259.disop)
	c:RegisterEffect(e6)
	-- ①：●3种类：被送去对方墓地的怪兽不去墓地而除外。
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_FIELD)
	e7:SetProperty(EFFECT_FLAG_SET_AVAILABLE+EFFECT_FLAG_IGNORE_RANGE+EFFECT_FLAG_IGNORE_IMMUNE)
	e7:SetCode(EFFECT_TO_GRAVE_REDIRECT)
	e7:SetRange(LOCATION_SZONE)
	e7:SetValue(LOCATION_REMOVED)
	e7:SetTargetRange(0,LOCATION_DECK)
	e7:SetTarget(c53701259.rmtg)
	e7:SetCondition(c53701259.rmcon)
	c:RegisterEffect(e7)
	-- ②：自己回合1次，自己场上有10星怪兽存在的场合才能发动。从自己墓地选1张永续陷阱卡加入手卡。
	local e8=Effect.CreateEffect(c)
	e8:SetDescription(aux.Stringid(53701259,0))
	e8:SetCategory(CATEGORY_TOHAND)
	e8:SetType(EFFECT_TYPE_QUICK_O)
	e8:SetCode(EVENT_FREE_CHAIN)
	e8:SetRange(LOCATION_SZONE)
	e8:SetCountLimit(1)
	-- 【真实脚本缺陷/Warning】误将SetCondition写成了SetCost！thcon无chk形参且无任何代价支付，仅检查场上有10星怪兽且为自己回合；虽因Lua忽略多余参数而未直接报错，但将发动条件错置为代价会导致引擎对条件/代价的语义判定异常，应改为e8:SetCondition(c53701259.thcon)
	e8:SetCost(c53701259.thcon)
	e8:SetTarget(c53701259.thtg)
	e8:SetOperation(c53701259.thop)
	c:RegisterEffect(e8)
end
-- 过滤函数：筛选表侧表示的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」
function c53701259.filter(c)
	return c:IsFaceup() and c:IsCode(6007213,32491822,69890967)
end
-- 过滤函数：筛选由指定玩家sp召唤成功的表侧表示怪兽
function c53701259.cfilter(c,sp)
	return c:IsSummonPlayer(sp) and c:IsFaceup()
end
-- 通用条件检查：统计自己场上表侧表示的三幻魔种类数，判断是否不少于当前效果Label设定的阈值（1或2）
function c53701259.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己场上所有表侧表示的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」
	local g=Duel.GetMatchingGroup(c53701259.filter,tp,LOCATION_ONFIELD,0,nil)
	local ct=e:GetLabel()
	return ct and g:GetClassCount(Card.GetCode)>=ct
end
-- 回复效果触发条件：满足三幻魔种类数要求，且事件卡组中存在对方召唤成功的表侧表示怪兽
function c53701259.lpcon(e,tp,eg,ep,ev,re,r,rp)
	return c53701259.condition(e,tp,eg,ep,ev,re,r,rp)
		and eg:IsExists(c53701259.cfilter,1,nil,1-tp)
end
-- 特殊召唤（非连锁中）回复条件：满足lpcon且当前不处于连锁处理中
function c53701259.lpcon1(e,tp,eg,ep,ev,re,r,rp)
	return c53701259.lpcon(e,tp,eg,ep,ev,re,r,rp)
		-- 判断当前是否不在连锁处理过程中
		and not Duel.IsChainSolving()
end
-- 回复处理：筛选本次对方召唤·特招成功的表侧怪兽，计算其攻击力总和并回复自己对应基本分
function c53701259.lpop1(e,tp,eg,ep,ev,re,r,rp)
	local lg=eg:Filter(c53701259.cfilter,nil,1-tp)
	local rnum=lg:GetSum(Card.GetAttack)
	-- 使控制者tp以效果原因回复rnum点基本分
	Duel.Recover(tp,rnum,REASON_EFFECT)
end
-- 连锁中特殊召唤记录条件：满足lpcon且当前正处于连锁处理中
function c53701259.regcon(e,tp,eg,ep,ev,re,r,rp)
	return c53701259.lpcon(e,tp,eg,ep,ev,re,r,rp)
		-- 判断当前是否正处于连锁处理过程中
		and Duel.IsChainSolving()
end
-- 记录处理：将连锁处理中对方特殊召唤的怪兽并入e4的LabelObject组（KeepAlive），并给自身注册连锁内有效的触发标识
function c53701259.regop(e,tp,eg,ep,ev,re,r,rp)
	local lg=eg:Filter(c53701259.cfilter,nil,1-tp)
	local g=e:GetLabelObject()
	if g==nil or #g==0 then
		lg:KeepAlive()
		e:SetLabelObject(lg)
	else
		g:Merge(lg)
	end
	e:GetHandler():RegisterFlagEffect(53701259,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,0,1)
end
-- 延迟回复触发条件：自身带有e4注册的连锁内标识（表示本连锁中有对方特招成功）
function c53701259.lpcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(53701259)>0
end
-- 延迟回复处理：重置标识，取出并清空e4记录的怪兽组，计算攻击力合计后释放临时组并回复基本分
function c53701259.lpop2(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():ResetFlagEffect(53701259)
	local lg=e:GetLabelObject():GetLabelObject()
	local rnum=lg:GetSum(Card.GetAttack)
	local g=Group.CreateGroup()
	g:KeepAlive()
	e:GetLabelObject():SetLabelObject(g)
	lg:DeleteGroup()
	-- 使控制者tp以效果原因回复rnum点基本分
	Duel.Recover(tp,rnum,REASON_EFFECT)
end
-- 无效化条件：满足至少2种三幻魔，且当前处理的连锁由对方在怪兽区域发动的怪兽效果产生
function c53701259.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁ev的发动位置信息
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return c53701259.condition(e,tp,eg,ep,ev,re,r,rp)
		and re:IsActiveType(TYPE_MONSTER) and loc==LOCATION_MZONE and rp==1-tp
end
-- 无效化处理：无效当前正在处理的连锁ev的效果
function c53701259.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的效果无效化
	Duel.NegateEffect(ev)
end
-- 除外重定向目标过滤：仅影响持有者不是自己、且符合次元裂缝过滤规则（原本为怪兽且非超量素材等）的卡片
function c53701259.rmtg(e,c)
	-- 判断卡片c的持有者是否为对方且满足aux.DimensionalFissureTarget条件
	return c:GetOwner()~=e:GetHandlerPlayer() and aux.DimensionalFissureTarget(e,c)
end
-- 除外生效条件：自己场上表侧表示的三幻魔种类数正好等于3
function c53701259.rmcon(e)
	local tp=e:GetHandlerPlayer()
	-- 获取自己场上所有表侧表示的「神炎皇 乌利亚」「降雷皇 哈蒙」「幻魔皇 拉比艾尔」
	local g=Duel.GetMatchingGroup(c53701259.filter,tp,LOCATION_ONFIELD,0,nil)
	return g:GetClassCount(Card.GetCode)==3
end
-- 过滤函数：筛选表侧表示的10星怪兽
function c53701259.ffilter(c)
	return c:IsFaceup() and c:IsLevel(10)
end
-- ②效果发动条件（注意被误注册为SetCost）：自己怪兽区存在表侧10星怪兽，且当前为自己回合
function c53701259.thcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只表侧10星怪兽，且当前回合玩家为自己
	return Duel.IsExistingMatchingCard(c53701259.ffilter,tp,LOCATION_MZONE,0,1,nil) and Duel.GetTurnPlayer()==tp
end
-- 过滤函数：筛选能加入手卡的永续陷阱卡
function c53701259.thfilter(c)
	return c:IsType(TYPE_CONTINUOUS) and c:IsType(TYPE_TRAP) and c:IsAbleToHand()
end
-- ②效果目标设置：发动前检查自己墓地是否存在符合条件的永续陷阱卡，并登记1张加入手卡的操作信息
function c53701259.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可能性检查：确认自己墓地存在至少1张可加入手卡的永续陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(c53701259.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 登记从自己墓地将1张卡加入手卡的操作信息（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果处理：提示并从自己墓地选1张不受「王家长眠之谷」限制的永续陷阱卡加入手卡并给对方确认
function c53701259.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让自己在自己墓地选择1张满足thfilter且不受「王家长眠之谷」限制的永续陷阱卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c53701259.thfilter),tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选出的永续陷阱卡以效果原因加入持有者手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡展示给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
