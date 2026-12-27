--超重武者ダイ－8
-- 效果：
-- 「超重武者 大八-8」的③的效果1回合只能使用1次。
-- ①：这张卡召唤·特殊召唤成功时才能发动。这张卡的表示形式变更。
-- ②：这张卡可以用表侧守备表示的状态作出攻击。那个场合，这张卡用守备力当作攻击力使用进行伤害计算。
-- ③：自己墓地没有魔法·陷阱卡存在的场合才能发动。自己场上的表侧守备表示的这张卡变成攻击表示，从卡组把1只「超重武者装留」怪兽加入手卡。
function c34496660.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤成功时才能发动。这张卡的表示形式变更。（e1处理通常召唤成功，e2克隆自e1处理特殊召唤成功。）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(34496660,0))
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c34496660.postg)
	e1:SetOperation(c34496660.posop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡可以用表侧守备表示的状态作出攻击。那个场合，这张卡用守备力当作攻击力使用进行伤害计算。（EFFECT_DEFENSE_ATTACK，value=1表示用守备力计算伤害。）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_DEFENSE_ATTACK)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ③：自己墓地没有魔法·陷阱卡存在的场合才能发动。自己场上的表侧守备表示的这张卡变成攻击表示，从卡组把1只「超重武者装留」怪兽加入手卡。（这个卡名的③的效果1回合只能使用1次。）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(34496660,1))
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,34496660)
	e4:SetCondition(c34496660.thcon)
	e4:SetTarget(c34496660.thtg)
	e4:SetOperation(c34496660.thop)
	c:RegisterEffect(e4)
end
-- ①效果发动检查与操作信息：作为单卡表示形式变更效果直接返回true，并登记改变自身表示形式的操作信息。
function c34496660.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计改变自身（e:GetHandler()）1只怪兽的表示形式。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：若自身仍与本效果保持联系，则将自身在表侧攻击表示与表侧守备表示之间切换（里侧时也变为表侧攻击表示）。
function c34496660.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 改变自身表示形式：若原本是表侧攻击（au）则变为表侧守备，若原本是其他形式（ad/du/dd）则变为表侧攻击。
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
	end
end
-- ③效果发动条件：自身必须处于表侧守备表示，且自己墓地不存在魔法·陷阱卡。
function c34496660.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPosition(POS_FACEUP_DEFENSE)
		-- 确认自己墓地没有任何魔法卡或陷阱卡（TYPE_SPELL+TYPE_TRAP）。
		and not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_SPELL+TYPE_TRAP)
end
-- ③效果检索过滤函数：筛选卡名含「超重武者装留」（0x109a）且能加入手卡的卡（【缺陷提示】缺少怪兽类型限制，详见第50行注释）。
function c34496660.thfilter(c)
	-- 【真实边界缺陷 / YGO264（低危Info）】卡文明确限定检索「超重武者装留」**怪兽**，但本过滤函数只判断了 `c:IsSetCard(0x109a) and c:IsAbleToHand()`，缺少 `c:IsType(TYPE_MONSTER)`。若当前或后续卡池中出现「超重武者装留」字段的魔法·陷阱卡，将会被误检并错误加入手卡；建议补为 `c:IsSetCard(0x109a) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()`。
	return c:IsSetCard(0x109a) and c:IsAbleToHand()
end
-- ③效果发动检查与操作信息：检查卡组是否存在符合条件的「超重武者装留」怪兽（注：受thfilter缺IsType限制），并登记检索1张卡加入手卡的操作信息。
function c34496660.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己卡组存在至少1张符合 thfilter 条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c34496660.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果处理函数：先将表侧守备表示的自身变为表侧攻击表示，成功后再从卡组选择1只「超重武者装留」怪兽加入手卡并展示给对方。
function c34496660.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理前检查：若自身已失去效果联系、已不是表侧守备表示，或变为表侧攻击表示失败（返回0），则终止后续检索处理。
	if not c:IsRelateToEffect(e) or not c:IsPosition(POS_FACEUP_DEFENSE) or Duel.ChangePosition(c,POS_FACEUP_ATTACK)==0 then return end
	-- 向发动方提示选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动方从自己卡组选择1张符合 thfilter 条件的卡。
	local g=Duel.SelectMatchingCard(tp,c34496660.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡片以效果原因加入发动方手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将刚加入手卡的卡片展示给对方确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
