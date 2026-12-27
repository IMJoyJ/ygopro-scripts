--逆巻く炎の宝札
-- 效果：
-- 这个卡名在规则上也当作「转生炎兽」卡使用。这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是炎属性怪兽不能召唤·特殊召唤。
-- ①：对方场上的卡数量比自己场上的卡多的场合，以对方场上1只连接怪兽为对象才能发动。自己抽出那只怪兽的连接标记的数量。
function c46898368.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：对方场上的卡数量比自己场上的卡多的场合，以对方场上1只连接怪兽为对象才能发动。自己抽出那只怪兽的连接标记的数量。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,46898368+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c46898368.condition)
	e1:SetCost(c46898368.cost)
	e1:SetTarget(c46898368.target)
	e1:SetOperation(c46898368.activate)
	c:RegisterEffect(e1)
	-- 注册召唤类型的自定义活动计数器（代号46898368），配合c46898368.counterfilter记录本回合是否召唤过非炎属性怪兽
	Duel.AddCustomActivityCounter(46898368,ACTIVITY_SUMMON,c46898368.counterfilter)
	-- 注册特殊召唤类型的自定义活动计数器（代号46898368），配合c46898368.counterfilter记录本回合是否特殊召唤过非炎属性怪兽；【诊断确认-YGO346】因counterfilter未校验c:IsFaceup()且ocgcore的card::get_attribute()不检查里侧表示，里侧特召的炎属性怪兽不会被计入违规，建议补充c:IsFaceup()
	Duel.AddCustomActivityCounter(46898368,ACTIVITY_SPSUMMON,c46898368.counterfilter)
end
-- 自定义活动计数器过滤函数：返回怪兽是否为炎属性；【脚本缺陷-YGO346】缺少and c:IsFaceup()，导致里侧守备表示特召的炎属性怪兽（规则上不具备公开属性）也返回true而漏计，使玩家在错误情况下仍可发动本卡
function c46898368.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_FIRE)
end
-- 效果发动条件函数：检查对方场上的卡数量是否多于自己场上的卡数量
function c46898368.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 对比双方场上（怪兽区+魔法陷阱区）的卡片总数，判断对方场上是否比自己场上更多
	return Duel.GetFieldGroupCount(tp,0,LOCATION_ONFIELD)>Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)
end
-- 发动代价函数：检查本回合是否未召唤·特殊召唤过非炎属性怪兽，并施加本回合的炎属性召唤·特召誓约限制
function c46898368.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查本回合召唤计数器（非炎属性）是否为0
	if chk==0 then return Duel.GetCustomActivityCount(46898368,tp,ACTIVITY_SUMMON)==0
		-- 同时检查本回合特殊召唤计数器（非炎属性）是否为0
		and Duel.GetCustomActivityCount(46898368,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是炎属性怪兽不能召唤·特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c46898368.splimit)
	-- 向己方玩家tp注册e1（本回合不能召唤非炎属性怪兽的誓约效果）
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	-- 向己方玩家tp注册e2（本回合不能特殊召唤非炎属性怪兽的誓约效果）
	Duel.RegisterEffect(e2,tp)
end
-- 誓约限制目标过滤函数：返回非炎属性怪兽（true表示禁止召唤/特殊召唤）
function c46898368.splimit(e,c)
	return not c:IsAttribute(ATTRIBUTE_FIRE)
end
-- 对象过滤函数：检查对方怪兽是否是表侧表示的连接怪兽，且己方可以抽出等于其连接标记数量的卡
function c46898368.filter(c,tp)
	-- 同时判断表侧表示、属于连接怪兽、以及玩家tp能否按其连接标记数抽卡
	return c:IsFaceup() and c:IsType(TYPE_LINK) and Duel.IsPlayerCanDraw(tp,c:GetLink())
end
-- 取对象及操作信息设置函数：验证/选择对方场上1只符合条件的连接怪兽为对象，并记录抽卡玩家与预计抽卡数量
function c46898368.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c46898368.filter(chkc,tp) end
	-- 发动前检查对方怪兽区是否存在至少1只可作为对象的连接怪兽（且己方能按其连接数抽卡）
	if chk==0 then return Duel.IsExistingTarget(c46898368.filter,tp,0,LOCATION_MZONE,1,nil,tp) end
	-- 向玩家tp发送选择对象提示信息（"请选择效果的对象"）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家tp选择对方怪兽区1只符合c46898368.filter的连接怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c46898368.filter,tp,0,LOCATION_MZONE,1,1,nil,tp)
	local lk=g:GetFirst():GetLink()
	-- 将当前连锁的对象玩家设置为己方tp
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为所选连接怪兽的连接标记数lk
	Duel.SetTargetParam(lk)
	-- 设置当前连锁的抽卡操作信息（玩家tp预计抽lk张卡）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,lk)
end
-- 效果处理函数：确认对象怪兽仍与效果有关联后，让对象玩家抽出等于该怪兽连接标记数量的卡
function c46898368.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的对象连接怪兽tc
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 从当前连锁信息中取出对象玩家p
	local p=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER)
	local d=tc:GetLink()
	-- 让玩家p因效果原因抽d张卡（d为对象怪兽的连接标记数）
	Duel.Draw(p,d,REASON_EFFECT)
end
