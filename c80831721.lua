--賢者の石－サバティエル
-- 效果：
-- ①：自己墓地有「羽翼栗子球」怪兽存在的场合，把基本分支付一半才能发动。从卡组把1张「融合」魔法卡加入手卡。
-- ②：这张卡在墓地存在的场合，把自己墓地3张「贤者之石-萨巴希尔」除外，以场上1只怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升场上的攻击力最高的怪兽的攻击力数值。
function c80831721.initial_effect(c)
	-- ①：自己墓地有「羽翼栗子球」怪兽存在的场合，把基本分支付一半才能发动。从卡组把1张「融合」魔法卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(80831721,0))  --"加入手卡"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c80831721.condition)
	e1:SetCost(c80831721.cost)
	e1:SetTarget(c80831721.target)
	e1:SetOperation(c80831721.operation)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的场合，把自己墓地3张「贤者之石-萨巴希尔」除外，以场上1只怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升场上的攻击力最高的怪兽的攻击力数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(80831721,1))  --"攻击上升"
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(c80831721.atkcost)
	e2:SetTarget(c80831721.atktg)
	e2:SetOperation(c80831721.atkop)
	c:RegisterEffect(e2)
end
-- 效果①的发动条件：检查自己墓地是否存在「羽翼栗子球」怪兽（字段 0x10a4）
function c80831721.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己墓地中是否存在至少1张字段为 0x10a4（「羽翼栗子球」）的卡
	return Duel.IsExistingMatchingCard(Card.IsSetCard,tp,LOCATION_GRAVE,0,1,nil,0x10a4)
end
-- 效果①的发动代价：将自己的当前基本分支付一半（向下取整）
function c80831721.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 让发动玩家支付当前基本分一半的 LP（math.floor 向下取整）
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
end
-- 卡组检索过滤函数：筛选可以加入手卡的「融合」魔法卡
function c80831721.filter(c)
	return c:IsSetCard(0x46) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- 效果①的发动检查与操作信息登记：确认卡组存在可检索的「融合」魔法卡
function c80831721.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在满足 filter 条件的「融合」魔法卡
	if chk==0 then return Duel.IsExistingMatchingCard(c80831721.filter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息：预计从自己卡组将1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果①的处理：从卡组选择1张「融合」魔法卡加入手卡并向对方确认
function c80831721.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己玩家选择要加入手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从卡组选择1张满足 filter 条件的「融合」魔法卡
	local g=Duel.SelectMatchingCard(tp,c80831721.filter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选出的「融合」魔法卡加入手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡向对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 效果②代价过滤函数：筛选可作为代价除外的「贤者之石-萨巴希尔」
function c80831721.rfilter(c)
	return c:IsCode(80831721) and c:IsAbleToRemoveAsCost()
end
-- 效果②的发动代价：检查并除外自己墓地3张「贤者之石-萨巴希尔」（注：内部 Duel.Remove 误传了 REASON_EFFECT，见第56行注释）
function c80831721.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在至少3张可作为代价除外的「贤者之石-萨巴希尔」
	if chk==0 then return Duel.IsExistingMatchingCard(c80831721.rfilter,tp,LOCATION_GRAVE,0,3,nil) end
	-- 提示自己玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择3张满足 rfilter 条件的「贤者之石-萨巴希尔」
	local g=Duel.SelectMatchingCard(tp,c80831721.rfilter,tp,LOCATION_GRAVE,0,3,3,nil)
	-- 将选中的3张卡表侧除外（真实缺陷：此函数是发动代价 cost，却错误传入 REASON_EFFECT 而非 REASON_COST，会导致涉及效果除外/代价除外的触发与判定出错）
	Duel.Remove(g,POS_FACEUP,REASON_EFFECT)
end
-- 效果②的发动检查与取对象：选择场上1只表侧表示的怪兽作为对象
function c80831721.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查场上是否存在至少1只可成为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示自己玩家选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 选择场上1只表侧表示的怪兽作为对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- 效果②的处理：获取对象怪兽并计算当前场上表侧表示怪兽的最高攻击力，使对象怪兽攻击力直到回合结束时上升该数值（缺陷：缺少 tc:IsRelateToEffect(e) 关联校验）
function c80831721.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() then
		-- 获取场上所有表侧表示的怪兽用于计算最高攻击力
		local og=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		local mg,matk=og:GetMaxGroup(Card.GetAttack)
		-- 那只怪兽的攻击力直到回合结束时上升场上的攻击力最高的怪兽的攻击力数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(matk)
		-- 将攻击力上升效果注册给对象怪兽 tc（真实缺陷 YGO351：前序仅检查 if tc and tc:IsFaceup() then，缺少 tc:IsRelateToEffect(e) 关联检查；若对象怪兽在连锁处理期间离场并重返或不再与本效果关联，脚本仍会错误地对其施加攻击力上升效果，应改为 if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then）
		tc:RegisterEffect(e1)
	end
end
