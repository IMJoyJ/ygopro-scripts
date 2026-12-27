--機動石器ドグラード
-- 效果：
-- 包含岩石族怪兽的怪兽2只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合，以自己墓地1只岩石族怪兽为对象才能发动。这张卡的攻击力上升作为对象的怪兽的攻击力数值。
-- ②：对方主要阶段，以持有这张卡的攻击力以下的攻击力的场上1只其他怪兽为对象才能发动。这张卡的攻击力下降作为对象的怪兽的攻击力数值，作为对象的怪兽破坏。
local s,id,o=GetID()
-- 注册卡片的连接召唤手续、苏生限制以及①②两个效果
function s.initial_effect(c)
	-- 定义连接召唤素材要求：包含岩石族怪兽的怪兽2只以上
	aux.AddLinkProcedure(c,nil,2,99,s.lcheck)
	c:EnableReviveLimit()
	-- ①：这张卡特殊召唤的场合，以自己墓地1只岩石族怪兽为对象才能发动。这张卡的攻击力上升作为对象的怪兽的攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"攻击力上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.atktg)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	-- ②：对方主要阶段，以持有这张卡的攻击力以下的攻击力的场上1只其他怪兽为对象才能发动。这张卡的攻击力下降作为对象的怪兽的攻击力数值，作为对象的怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"攻击力下降并破坏"
	e2:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.descon)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 连接素材组校验函数：要求素材中至少包含1只岩石族怪兽
function s.lcheck(g)
	return g:IsExists(Card.IsLinkRace,1,nil,RACE_ROCK)
end
-- ①效果的目标过滤函数：筛选攻击力在1以上的岩石族怪兽
function s.atkfilter(c)
	return c:IsRace(RACE_ROCK) and c:IsAttackAbove(1)
end
-- ①效果的发动检测与取对象处理函数，检查自己墓地是否存在可作为对象的岩石族怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【严重脚本缺陷/YGO304】两处问题：1）笔误将 s.atkfilter(chkc) 误写为 s.atkfilter(chk)，把整数 chk（0/1）当作 Card 传入过滤函数，一旦被转移对象效果调用将直接触发 Lua 运行时报错（attempt to index a number value）；2）缺少 chkc:IsLocation(LOCATION_GRAVE) 位置限定，防御性不足。应改为 chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.atkfilter(chkc)。
	if chkc then return chkc:IsControler(tp) and s.atkfilter(chk) end
	-- 检查自己墓地是否存在至少1只攻击力1以上的岩石族怪兽作为对象
	if chk==0 then return Duel.IsExistingTarget(s.atkfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家选择自己墓地1只攻击力1以上的岩石族怪兽作为对象
	Duel.SelectTarget(tp,s.atkfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end
-- ①效果的处理函数：确认这张卡表侧表示且与对象均与效果保持联系后，上升这张卡的攻击力
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的墓地岩石族怪兽对象
	local tc=Duel.GetFirstTarget()
	if c:IsFaceup() and c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
		-- 这张卡的攻击力上升作为对象的怪兽的攻击力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetAttack())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
-- ②效果的发动条件函数：仅限对方的主要阶段
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前是否为对方回合且处于主要阶段
	return Duel.GetTurnPlayer()~=tp and Duel.IsMainPhase()
end
-- ②效果的目标过滤函数：筛选表侧表示且攻击力在1以上且不超过指定数值的怪兽
function s.desfilter(c,atk)
	return c:IsFaceup() and c:IsAttackBelow(atk) and c:IsAttackAbove(1)
end
-- ②效果的发动检测与取对象处理函数，检查场上是否存在其他符合条件的可破坏怪兽
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	local atk=c:GetAttack()
	-- 【脚本缺陷 YGO304】对象转移校验缺少自身排除条件 chkc~=c，与下方 Duel.IsExistingTarget/Duel.SelectTarget 排除自身（符合卡文“场上1只其他怪兽”）矛盾；若被暗迁士等效果转移对象，可能非法将对象转移至本卡自身。应改为 chkc:IsLocation(LOCATION_MZONE) and chkc~=c and s.desfilter(chkc,atk)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and s.desfilter(chkc,atk) end
	-- 检查双方场上是否存在至少1只这张卡以外、攻击力在当前攻击力以下且大于0的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c,atk) end
	-- 提示玩家选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家选择场上1只这张卡以外且满足条件的怪兽作为对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c,atk)
	-- 登记效果处理信息：将选中的怪兽破坏
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理函数：检查这张卡表侧表示、攻击力足够且对象仍有效表侧表示且攻击力大于0
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	local atk=tc:GetAttack()
	if c:IsFacedown() or not c:IsRelateToEffect(e) or c:GetAttack()<atk
		or not tc:IsRelateToEffect(e) or not tc:IsFaceup() or not tc:IsType(TYPE_MONSTER) or atk<=0 then
		return
	end
	-- 这张卡的攻击力下降作为对象的怪兽的攻击力数值，
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
	e1:SetValue(-atk)
	c:RegisterEffect(e1)
	if not c:IsHasEffect(EFFECT_REVERSE_UPDATE) and tc:IsRelateToEffect(e) then
		-- 在未受攻击力增减反转效果影响且对象仍与效果保持联系时，破坏作为对象的怪兽
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
