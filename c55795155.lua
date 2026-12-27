--ペンデュラム・エボリューション
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：从手卡让1只灵摆怪兽回到卡组才能发动。和回去的怪兽卡名不同的1只攻击力2500的灵摆怪兽从卡组加入手卡。
-- ②：自己把额外卡组的里侧的灵摆怪兽特殊召唤的回合的自己主要阶段才能发动。进行怪兽的灵摆召唤。
-- ③：以自己场上1只「霸王龙 扎克」为对象才能发动。这个回合，那只怪兽可以向对方怪兽全部各作1次攻击。
function c55795155.initial_effect(c)
	-- 记录本卡卡文中记载了「霸王龙 扎克」（13331639）的卡名
	aux.AddCodeList(c,13331639)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：从手卡让1只灵摆怪兽回到卡组才能发动。和回去的怪兽卡名不同的1只攻击力2500的灵摆怪兽从卡组加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(55795155,0))  --"卡组检索"
	e2:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,55795155)
	e2:SetTarget(c55795155.thtg)
	e2:SetOperation(c55795155.thop)
	c:RegisterEffect(e2)
	-- ②：自己把额外卡组的里侧的灵摆怪兽特殊召唤的回合的自己主要阶段才能发动。进行怪兽的灵摆召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(55795155,1))  --"灵摆召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,55795156)
	e3:SetCondition(c55795155.pcon)
	e3:SetTarget(c55795155.ptg)
	e3:SetOperation(c55795155.pop)
	c:RegisterEffect(e3)
	-- ③：以自己场上1只「霸王龙 扎克」为对象才能发动。这个回合，那只怪兽可以向对方怪兽全部各作1次攻击。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(55795155,2))  --"攻击全体"
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_SZONE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetCountLimit(1,55795157)
	e4:SetCondition(c55795155.atkcon)
	e4:SetTarget(c55795155.atktg)
	e4:SetOperation(c55795155.atkop)
	c:RegisterEffect(e4)
	if not c55795155.global_check then
		c55795155.global_check=true
		-- 全局监测：记录本回合内把额外卡组里侧的灵摆怪兽特殊召唤成功的玩家
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_SPSUMMON_SUCCESS)
		ge1:SetOperation(c55795155.checkop)
		-- 注册全局持续监听效果，监听全场特殊召唤成功事件
		Duel.RegisterEffect(ge1,0)
	end
end
-- 过滤出原本为里侧表示且从额外卡组特殊召唤的灵摆怪兽
function c55795155.checkfilter(c)
	return c:IsType(TYPE_PENDULUM) and c:IsPreviousPosition(POS_FACEDOWN) and c:IsSummonLocation(LOCATION_EXTRA)
end
-- 遍历符合条件的怪兽，为其召唤玩家注册本回合生效的标识效果
function c55795155.checkop(e,tp,eg,ep,ev,re,r,rp)
	local g=eg:Filter(c55795155.checkfilter,nil)
	local tc=g:GetFirst()
	while tc do
		-- 为对应玩家登记55795155标识，持续至本回合结束阶段
		Duel.RegisterFlagEffect(tc:GetSummonPlayer(),55795155,RESET_PHASE+PHASE_END,0,1)
		tc=g:GetNext()
	end
end
-- 过滤手卡中可作为cost回卡组的灵摆怪兽，且卡组存在与其卡名不同的检索目标
function c55795155.cfilter(c,tp)
	return c:IsType(TYPE_PENDULUM) and c:IsAbleToDeckAsCost()
		-- 确认卡组中存在与当前手卡灵摆怪兽不同名的攻击力2500灵摆怪兽
		and Duel.IsExistingMatchingCard(c55795155.thfilter,tp,LOCATION_DECK,0,1,nil,c:GetCode())
end
-- 过滤卡组中与cost卡不同名、攻击力2500且可加入手卡的灵摆怪兽
function c55795155.thfilter(c,code)
	return c:IsType(TYPE_PENDULUM) and c:IsAttack(2500) and not c:IsCode(code) and c:IsAbleToHand()
end
-- ①效果发动校验：确保支付cost且手卡存在满足条件的灵摆怪兽
function c55795155.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 检查手卡是否存在满足cfilter条件的灵摆怪兽
		and Duel.IsExistingMatchingCard(c55795155.cfilter,tp,LOCATION_HAND,0,1,nil,tp) end
	-- 向对方提示自己发动了①效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 提示玩家选择要返回卡组的灵摆怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从手卡选择1只满足条件的灵摆怪兽作为cost
	local g=Duel.SelectMatchingCard(tp,c55795155.cfilter,tp,LOCATION_HAND,0,1,1,nil,tp)
	e:SetLabel(g:GetFirst():GetCode())
	-- 给对方确认作为cost展示的灵摆怪兽
	Duel.ConfirmCards(1-tp,g)
	-- 将所选手卡作为cost洗回卡组
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
	-- 登记从卡组将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果处理：从卡组选择1只与cost不同名的攻击力2500灵摆怪兽加入手卡并给对方确认
function c55795155.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的灵摆怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从卡组选择1只与e:GetLabel()不同名的攻击力2500灵摆怪兽
	local g=Duel.SelectMatchingCard(tp,c55795155.thfilter,tp,LOCATION_DECK,0,1,1,nil,e:GetLabel())
	if g:GetCount()>0 then
		-- 将所选灵摆怪兽加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 给对方确认加入手卡的灵摆怪兽
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ②效果发动条件：检查自己本回合是否已有把额外卡组里侧灵摆怪兽特召的记录
function c55795155.pcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断tp玩家本回合是否已登记55795155标识
	return Duel.GetFlagEffect(tp,55795155)>0
end
-- ②效果发动校验：临时注册额外灵摆召唤许可并检查当前灵摆刻度下是否有可灵摆召唤的怪兽
function c55795155.ptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		-- 获取自己左侧灵摆区域的卡
		local lpz=Duel.GetFieldCard(tp,LOCATION_PZONE,0)
		-- 获取自己右侧灵摆区域的卡
		local rpz=Duel.GetFieldCard(tp,LOCATION_PZONE,1)
		if lpz==nil or rpz==nil then return false end
		local loc=0
		-- 若自己主要怪兽区有空位，将手卡纳入灵摆召唤候选位置
		if Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then loc=loc+LOCATION_HAND end
		-- 若额外怪兽区/连接端有可供额外灵摆怪兽出场的空位，将额外卡组纳入候选位置
		if Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM)>0 then loc=loc+LOCATION_EXTRA end
		if loc==0 then return false end
		-- 进行怪兽的灵摆召唤。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_EXTRA_PENDULUM_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		-- 设定额外灵摆召唤许可的值函数为aux.TRUE（允许所有符合条件的怪兽）
		e1:SetValue(aux.TRUE)
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 为tp玩家临时注册EFFECT_EXTRA_PENDULUM_SUMMON效果
		Duel.RegisterEffect(e1,tp)
		local eset={e1}
		local lscale=lpz:GetLeftScale()
		local rscale=rpz:GetRightScale()
		if lscale>rscale then lscale,rscale=rscale,lscale end
		-- 获取候选位置（手卡/额外卡组）内的所有卡片
		local g=Duel.GetFieldGroup(tp,loc,0)
		-- 检查候选卡片中是否存在可在当前刻度区间内进行灵摆召唤的怪兽
		local res=g:IsExists(aux.PConditionFilter,1,nil,e,tp,lscale,rscale,eset)
		e1:Reset()
		return res
	end
	-- 向对方提示自己发动了②效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ②效果处理：注册临时额外灵摆召唤效果，选择怪兽进行灵摆召唤并重置临时效果
function c55795155.pop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 进行怪兽的灵摆召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_EXTRA_PENDULUM_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	-- 设定额外灵摆召唤许可的值函数为aux.TRUE
	e1:SetValue(aux.TRUE)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为tp玩家注册临时EFFECT_EXTRA_PENDULUM_SUMMON效果
	Duel.RegisterEffect(e1,tp)
	local eset={e1}
	-- 获取自己左侧灵摆区域的卡
	local lpz=Duel.GetFieldCard(tp,LOCATION_PZONE,0)
	-- 获取自己右侧灵摆区域的卡
	local rpz=Duel.GetFieldCard(tp,LOCATION_PZONE,1)
	-- 【严重脚本缺陷/YGO330】e3为可被连锁的起动效果，若对方连锁破坏左侧灵摆区的卡，此处lpz为nil，直接调用lpz:GetLeftScale()会引发Lua运行时崩溃(attempt to index a nil value)；必须在调用前判空（if not lpz or not rpz then e1:Reset() return end）
	local lscale=lpz:GetLeftScale()
	-- 【严重脚本缺陷/YGO330】e3为可被连锁的起动效果，若对方连锁破坏右侧灵摆区的卡，此处rpz为nil，直接调用rpz:GetRightScale()会引发Lua运行时崩溃(attempt to index a nil value)；必须在调用前判空并及时调用e1:Reset()清理已注册的临时效果
	local rscale=rpz:GetRightScale()
	if lscale>rscale then lscale,rscale=rscale,lscale end
	local loc=0
	-- 获取自己主要怪兽区可用空格数（手卡特召上限）
	local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取自己可供额外卡组灵摆怪兽特召的空格数
	local ft2=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM)
	-- 获取自己总体可用的怪兽区数量
	local ft=Duel.GetUsableMZoneCount(tp)
	-- 检查【召唤之门】(29724053)是否生效并读取本回合剩余可从额外卡组特召的次数
	local ect=c29724053 and Duel.IsPlayerAffectedByEffect(tp,29724053) and c29724053[tp]
	if ect and ect<ft2 then ft2=ect end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then
		if ft1>0 then ft1=1 end
		if ft2>0 then ft2=1 end
		ft=1
	end
	if ft1>0 then loc=loc|LOCATION_HAND end
	if ft2>0 then loc=loc|LOCATION_EXTRA end
	-- 筛选手卡/额外卡组中符合当前刻度区间且可灵摆召唤的怪兽
	local tg=Duel.GetMatchingGroup(aux.PConditionFilter,tp,loc,0,nil,e,tp,lscale,rscale,eset)
	-- 进一步筛选满足本次额外灵摆召唤许可e1条件的怪兽
	tg=tg:Filter(aux.PConditionExtraFilterSpecific,nil,e,tp,lscale,rscale,e1)
	-- 提示玩家选择要灵摆召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 设置多选校验回调，确保手卡/额外/总数量不超过各自格子上限
	aux.GCheckAdditional=aux.PendOperationCheck(ft1,ft2,ft)
	-- 让玩家选择要灵摆召唤的1只至上限数量的怪兽
	local g=tg:SelectSubGroup(tp,aux.TRUE,false,1,math.min(#tg,ft))
	-- 清理临时设置的多选校验回调aux.GCheckAdditional
	aux.GCheckAdditional=nil
	if not g then
		e1:Reset()
		return
	end
	local sg=Group.CreateGroup()
	sg:Merge(g)
	-- 高亮显示左侧灵摆区域的卡
	Duel.HintSelection(Group.FromCards(lpz))
	-- 高亮显示右侧灵摆区域的卡
	Duel.HintSelection(Group.FromCards(rpz))
	-- 触发灵摆召唤的特殊召唤前事件通知
	Duel.RaiseEvent(sg,EVENT_SPSUMMON_SUCCESS_G_P,e,REASON_EFFECT,tp,tp,0)
	-- 以灵摆召唤方式将所选怪兽表侧表示特殊召唤
	Duel.SpecialSummon(sg,SUMMON_TYPE_PENDULUM,tp,tp,true,true,POS_FACEUP)
	e1:Reset()
end
-- ③效果发动条件：检查回合玩家当前是否能够进入战斗阶段
function c55795155.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断能否进入战斗阶段
	return Duel.IsAbleToEnterBP()
end
-- 过滤自己场上表侧表示的「霸王龙 扎克」（13331639）
function c55795155.atkfilter(c)
	return c:IsCode(13331639) and c:IsFaceup()
end
-- ③效果对象选择：检查并取自己场上1只表侧表示的「霸王龙 扎克」为对象
function c55795155.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsCode(13331639) and chkc:IsFaceup() end
	-- 检查自己怪兽区是否存在可作为对象的「霸王龙 扎克」
	if chk==0 then return Duel.IsExistingTarget(c55795155.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向对方提示自己发动了③效果
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 提示玩家选择表侧表示的「霸王龙 扎克」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 取自己场上1只表侧表示的「霸王龙 扎克」为效果对象
	Duel.SelectTarget(tp,c55795155.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ③效果处理：若对象仍与效果有联系，赋予其本回合可向对方怪兽全部各作1次攻击的效果
function c55795155.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 这个回合，那只怪兽可以向对方怪兽全部各作1次攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_ATTACK_ALL)
		e1:SetValue(1)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
