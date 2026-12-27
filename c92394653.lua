--スピリットの誘い
-- 效果：
-- 这张卡的控制者在每次自己的准备阶段支付500基本分。或者不支付500基本分让这张卡破坏。场上表侧表示存在的灵魂怪兽回到自己手卡时，由对方选择对方场上存在的1只怪兽，回到持有者的手卡。
function c92394653.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 场上表侧表示存在的灵魂怪兽回到自己手卡时，由对方选择对方场上存在的1只怪兽，回到持有者的手卡。［缺陷(YGO402)：target 中无条件声明了 CATEGORY_TOHAND 且 operation 调用了 Duel.SendtoHand，但 e2 初始化时漏写 e2:SetCategory(CATEGORY_TOHAND)，导致依赖 e:GetCategory()/IsHasCategory 的检查无法识别回手牌分类，应补充 SetCategory(CATEGORY_TOHAND)］
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(92394653,0))  --"返回手牌"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_TO_HAND)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c92394653.condition)
	e2:SetTarget(c92394653.target)
	e2:SetOperation(c92394653.operation)
	c:RegisterEffect(e2)
	-- 这张卡的控制者在每次自己的准备阶段支付500基本分。或者不支付500基本分让这张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c92394653.mtcon)
	e3:SetOperation(c92394653.mtop)
	c:RegisterEffect(e3)
end
c92394653.has_text_type=TYPE_SPIRIT
-- 灵魂怪兽过滤函数：检查卡片之前是否位于自己(tp)的怪兽区且为表侧表示，并且离场前在场上的类型包含灵魂(TYPE_SPIRIT)
function c92394653.filter(c,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousPosition(POS_FACEUP)
		and c:IsControler(tp) and c:GetPreviousTypeOnField()&TYPE_SPIRIT>0
end
-- e2的发动条件：事件卡组(eg)中存在满足条件的灵魂怪兽，且本卡当前处于效果可用状态(STATUS_EFFECT_ENABLED)
function c92394653.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c92394653.filter,1,nil,tp) and e:GetHandler():IsStatus(STATUS_EFFECT_ENABLED)
end
-- e2的发动对象与操作信息设置：作为诱发必发效果无条件发动，收集对方场上所有可回手牌的怪兽并无条件声明CATEGORY_TOHAND操作信息
function c92394653.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取对方(1-tp)场上所有能够返回手牌(Card.IsAbleToHand)的怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(Card.IsAbleToHand,tp,0,LOCATION_MZONE,nil)
	-- 设置当前连锁的操作信息：声明将从对方场上的可回手牌怪兽组(g)中使1张卡片返回手牌(CATEGORY_TOHAND)
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- e2的效果处理：由对方玩家(1-tp)从自己场上的怪兽中选择1只返回持有者的手卡。［缺陷(YGO402)：此处执行 Duel.SendtoHand，但 e2 未设置 CATEGORY_TOHAND］
function c92394653.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向对方玩家(1-tp)发送提示信息，引导其选择要返回手牌的卡(HINTMSG_RTOHAND)
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让对方玩家(1-tp)从自己场上(相对于tp的0,LOCATION_MZONE)可回手牌的怪兽中选择1只
	local g=Duel.SelectMatchingCard(1-tp,Card.IsAbleToHand,tp,0,LOCATION_MZONE,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因(REASON_EFFECT)返回持有者手牌(player为nil)。［缺陷(YGO402)：e2 初始化时漏写 SetCategory(CATEGORY_TOHAND)，应补充 e2:SetCategory(CATEGORY_TOHAND)］
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
-- e3维持费用的触发条件：仅在控制者(tp)自己的回合触发
function c92394653.mtcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为这张卡的控制者(tp)
	return Duel.GetTurnPlayer()==tp
end
-- e3维持费用的处理：若控制者能支付500基本分且选择支付则支付500LP维持此卡，否则以代价原因(REASON_COST)破坏这张卡
function c92394653.mtop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查控制者(tp)的基本分是否足够支付500点，并询问其是否支付500基本分来维持「灵魂的引诱」
	if Duel.CheckLPCost(tp,500) and Duel.SelectYesNo(tp,aux.Stringid(92394653,1)) then  --"是否要支付500基本分维持「灵魂的引诱」？"
		-- 让控制者(tp)支付500点基本分(LP)
		Duel.PayLPCost(tp,500)
	else
		-- 若不支付或基本分不足，则以代价原因(REASON_COST)破坏这张卡自身
		Duel.Destroy(e:GetHandler(),REASON_COST)
	end
end
