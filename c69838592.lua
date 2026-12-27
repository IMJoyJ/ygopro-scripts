--妖仙獣 大幽谷響
-- 效果：
-- 「妖仙兽 大幽谷响」的①的效果1回合只能使用1次。
-- ①：对方怪兽的直接攻击宣言时从手卡把「妖仙兽 大幽谷响」以外的1只「妖仙兽」怪兽送去墓地才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡和对方怪兽进行战斗的伤害步骤开始时才能发动。这张卡的攻击力·守备力直到回合结束时变成和进行战斗的对方怪兽的原本攻击力相同。
-- ③：这张卡被战斗破坏送去墓地时才能发动。从卡组把1张「妖仙兽」卡加入手卡。
function c69838592.initial_effect(c)
	-- 「妖仙兽 大幽谷响」的①的效果1回合只能使用1次。①：对方怪兽的直接攻击宣言时从手卡把「妖仙兽 大幽谷响」以外的1只「妖仙兽」怪兽送去墓地才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69838592,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,69838592)
	e1:SetCondition(c69838592.spcon)
	e1:SetCost(c69838592.spcost)
	e1:SetTarget(c69838592.sptg)
	e1:SetOperation(c69838592.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡和对方怪兽进行战斗的伤害步骤开始时才能发动。这张卡的攻击力·守备力直到回合结束时变成和进行战斗的对方怪兽的原本攻击力相同。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69838592,1))  --"攻守变化"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLE_START)
	e2:SetCondition(c69838592.condition)
	e2:SetOperation(c69838592.operation)
	c:RegisterEffect(e2)
	-- ③：这张卡被战斗破坏送去墓地时才能发动。从卡组把1张「妖仙兽」卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(69838592,2))  --"从卡组把1张「妖仙兽」卡加入手卡"
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_BATTLE_DESTROYED)
	e3:SetCondition(c69838592.thcon)
	e3:SetTarget(c69838592.thtg)
	e3:SetOperation(c69838592.thop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件函数：判断当前攻击宣言的怪兽是否为对方怪兽且没有攻击对象（即直接攻击）
function c69838592.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认攻击怪兽的控制者为对方（1-tp）且为直接攻击（Duel.GetAttackTarget()==nil）
	return Duel.GetAttacker():IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- 代价过滤函数：筛选手卡中属于「妖仙兽」字段（0xb3）、卡名不为「妖仙兽 大幽谷响」且可作为代价送去墓地的怪兽
function c69838592.cfilter(c)
	return c:IsSetCard(0xb3) and c:IsType(TYPE_MONSTER) and not c:IsCode(69838592) and c:IsAbleToGraveAsCost()
end
-- ①效果的发动代价函数：检查并要求从手卡丢弃（送去墓地）1只满足 cfilter 的「妖仙兽」怪兽作为发动 cost
function c69838592.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 可行性检查（chk==0）：确认自己手卡存在至少1只满足 cfilter 的「妖仙兽」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c69838592.cfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 让玩家 tp 从手卡选择1只满足 cfilter 的怪兽以代价原因（REASON_COST）送去墓地
	Duel.DiscardHand(tp,c69838592.cfilter,1,1,REASON_COST)
end
-- ①效果的发动目标函数（前半）：检查自己怪兽区有空位且手卡中的这张卡可以被效果特殊召唤
function c69838592.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查（chk==0）：确认自己怪兽区可用空格数大于0
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记操作信息：预计从手卡特殊召唤这张卡自身 1 只（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：确认这张卡仍与效果有联系后，将其表侧表示特殊召唤到自己场上
function c69838592.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以通常效果特殊召唤方式（sumtype=0）表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
-- 过滤辅助函数：确认自身表侧表示，且当前攻击力或守备力至少有一项与对方战斗怪兽 tc 的原本攻击力不同
function c69838592.filter(c,tc)
	if c:IsFacedown() then return false end
	return tc:GetBaseAttack()~=c:GetAttack() or tc:GetBaseAttack()~=c:GetDefense()
end
-- ②效果的发动条件函数：确认自身与对方表侧怪兽均与战斗相关，且自身当前攻守至少有一项与对方的原本攻击力不同
function c69838592.condition(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return c:IsRelateToBattle() and bc and c69838592.filter(c,bc) and bc:IsFaceup() and bc:IsRelateToBattle()
end
-- ②效果的处理函数：在伤害步骤开始时双方仍表侧表示参与战斗的场合，将自身攻击力（e1）与守备力（e2）直到回合结束时变为对方战斗怪兽的原本攻击力
function c69838592.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if c:IsFaceup() and c:IsRelateToBattle() and bc:IsFaceup() and bc:IsRelateToBattle() then
		-- 这张卡的攻击力·守备力直到回合结束时变成和进行战斗的对方怪兽的原本攻击力相同。（攻击力变更效果 e1，下方 e2 克隆此重置设置以变更守备力）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(bc:GetBaseAttack())
		-- [真实裁定缺陷/YGO401] 此处为怪兽自身诱发发动、仅作用于自身的攻击力（以及第 76 行 e2:Clone() 复制的守备力）数值变更效果，但 SetReset 缺少 RESET_DISABLE；按官方 OCG FAQ 18191，仅作用于自身的攻守变化效果在怪兽被效果遮蒙者/无限泡影等无效化时适用消失且不再恢复。经核查 ocgcore（field.cpp:2066、card.cpp:1750、effect.cpp:635），缺少 RESET_DISABLE 会导致临时无效解除后攻守错误回弹；应补充 +RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
		c:RegisterEffect(e2)
	end
end
-- ③效果的发动条件函数：确认这张卡当前位于墓地且是由于战斗破坏送去墓地（排除被除外等未送墓情况）
function c69838592.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsLocation(LOCATION_GRAVE) and e:GetHandler():IsReason(REASON_BATTLE)
end
-- 检索过滤函数：筛选卡组中属于「妖仙兽」字段（0xb3）且可以加入手卡的卡
function c69838592.thfilter(c)
	return c:IsSetCard(0xb3) and c:IsAbleToHand()
end
-- ③效果的发动目标函数：检查卡组是否存在可检索的「妖仙兽」卡，并登记加入手卡的操作信息
function c69838592.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查（chk==0）：确认自己卡组存在至少1张满足 thfilter 的「妖仙兽」卡
	if chk==0 then return Duel.IsExistingMatchingCard(c69838592.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记操作信息：预计从自己卡组把1张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果的处理函数：从自己卡组选择1张「妖仙兽」卡加入手卡并向对方展示确认
function c69838592.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送选择提示：「请选择要加入手牌的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张满足 thfilter 的「妖仙兽」卡
	local g=Duel.SelectMatchingCard(tp,c69838592.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡组 g 以效果原因（REASON_EFFECT）加入自己的手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚才从卡组加入手卡的卡片 g
		Duel.ConfirmCards(1-tp,g)
	end
end
