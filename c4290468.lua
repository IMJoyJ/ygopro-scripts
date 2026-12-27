--スプレンディッド・ローズ
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 1回合1次，可以把自己墓地存在的1只植物族怪兽从游戏中除外，对方场上表侧表示存在的1只怪兽的攻击力直到这个回合的结束阶段时变成一半数值。此外，这张卡攻击的那次战斗阶段中，可以把自己墓地存在的1只植物族怪兽从游戏中除外，这张卡的攻击力直到结束阶段时变成一半数值，只有1次再攻击。
function c4290468.initial_effect(c)
	-- 设置同调召唤手续（同调素材：调整1只＋调整以外的怪兽1只以上）
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 1回合1次，可以把自己墓地存在的1只植物族怪兽从游戏中除外，对方场上表侧表示存在的1只怪兽的攻击力直到这个回合的结束阶段时变成一半数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(4290468,0))  --"攻击下降"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCost(c4290468.atkcost)
	e1:SetTarget(c4290468.atktg)
	e1:SetOperation(c4290468.atkop)
	c:RegisterEffect(e1)
	-- 此外，这张卡攻击的那次战斗阶段中，可以把自己墓地存在的1只植物族怪兽从游戏中除外，这张卡的攻击力直到结束阶段时变成一半数值，只有1次再攻击。（注：脚本以诱发即时效果＋自由时点模拟战斗步骤内发动属YGPro合法惯例；但daop中自身攻力减半的e1存在YGO401裁定缺陷）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(4290468,1))  --"再次攻击"
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c4290468.dacon)
	e2:SetCost(c4290468.dacost)
	e2:SetOperation(c4290468.daop)
	c:RegisterEffect(e2)
end
-- 定义墓地植物族怪兽除外代价的过滤函数（植物族且可作为代价除外）
function c4290468.costfilter(c)
	return c:IsRace(RACE_PLANT) and c:IsAbleToRemoveAsCost()
end
-- 定义①效果的发动代价：检查并除外自己墓地1只植物族怪兽
function c4290468.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己墓地是否存在至少1只可作为代价除外的植物族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c4290468.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 发送提示信息，引导玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1只满足条件的植物族怪兽
	local g=Duel.SelectMatchingCard(tp,c4290468.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将所选怪兽以表侧表示作为代价除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义①效果的取对象逻辑：以对方场上1只表侧表示怪兽为对象
function c4290468.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and chkc:IsFaceup() end
	-- 发动条件检查：确认对方怪兽区域是否存在至少1只可被取为对象的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,0,LOCATION_MZONE,1,nil) end
	-- 发送提示信息，引导玩家选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择对方怪兽区域1只表侧表示怪兽作为对象
	Duel.SelectTarget(tp,Card.IsFaceup,tp,0,LOCATION_MZONE,1,1,nil)
end
-- 定义①效果的处理函数：若对象仍在场上表侧表示且与效果保持关联，使其攻击力直到结束阶段变成一半（向上取整）
function c4290468.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) and tc:IsControler(1-tp) then
		-- 对方场上表侧表示存在的1只怪兽的攻击力直到这个回合的结束阶段时变成一半数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(math.ceil(tc:GetAttack()/2))
		tc:RegisterEffect(e1)
	end
end
-- 定义②效果的发动条件：自身攻击后的战斗步骤中、当前无进行中的攻击且不处于连锁处理中时才能发动
function c4290468.dacon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前是否处于战斗步骤且这张卡本回合已进行过攻击
	return Duel.GetCurrentPhase()==PHASE_BATTLE_STEP and e:GetHandler():GetAttackedCount()~=0
		-- 检查当前是否没有正在进行的攻击且连锁数为0（避免伤害步骤或连锁中发动）
		and Duel.GetAttacker()==nil and Duel.GetCurrentChain()==0
end
-- 定义②效果的发动代价：检查并除外自己墓地1只植物族怪兽
function c4290468.dacost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己墓地是否存在至少1只可作为代价除外的植物族怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c4290468.costfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 发送提示信息，引导玩家选择要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家从自己墓地选择1只满足条件的植物族怪兽
	local g=Duel.SelectMatchingCard(tp,c4290468.costfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 将所选怪兽以表侧表示作为代价除外
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 定义②效果的处理函数：将自身攻击力减半并获得1次额外攻击（注：其中e1存在YGO401缺陷，见id 27）
function c4290468.daop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 这张卡的攻击力直到结束阶段时变成一半数值（真实缺陷/YGO401：e1设置了EFFECT_FLAG_CANNOT_DISABLE且未包含RESET_DISABLE，违反官方FAQ 18191，自身效果被无效时攻击力不会恢复）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_ATTACK_FINAL)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	-- 【真实缺陷 / YGO401】仅作用于自身的怪兽攻守变化效果（daop的e1：EFFECT_TYPE_SINGLE＋EFFECT_SET_ATTACK_FINAL，owner==handler）在第72行误设EFFECT_FLAG_CANNOT_DISABLE且本行缺少+RESET_DISABLE。据ocgcore(effect.cpp:74-76, card.cpp:1750/2145)及官方OCG FAQ 18191原则，仅适用自身的攻守增减效果在怪兽效果被无效（如技能抽取/无限泡影/效果遮蒙者）时应失效且不再恢复；当前写法会导致被无效时仍错误维持减半攻击力。应移除EFFECT_FLAG_CANNOT_DISABLE并将本行改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e1:SetValue(math.ceil(c:GetAttack()/2))
	c:RegisterEffect(e1)
	-- 只有1次再攻击。（注：e2为额外攻击次数效果，不属YGO401攻守变化检查范围）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EXTRA_ATTACK)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	e2:SetValue(1)
	c:RegisterEffect(e2)
end
