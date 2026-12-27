--CX－CHレジェンド・アーサー
-- 效果：
-- 5星怪兽×3
-- 这张卡1回合只有1次不会被战斗破坏。此外，这张卡有「漫画英雄 亚瑟王」在作为超量素材的场合，得到以下效果。
-- ●这张卡战斗破坏怪兽送去墓地时，把这张卡1个超量素材取除才能发动。破坏的怪兽从游戏中除外，给与对方基本分那个原本攻击力数值的伤害。
function c13030280.initial_effect(c)
	-- 5星怪兽×3
	aux.AddXyzProcedure(c,nil,5,3)
	c:EnableReviveLimit()
	-- 这张卡1回合只有1次不会被战斗破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
	e1:SetCountLimit(1)
	e1:SetValue(c13030280.valcon)
	c:RegisterEffect(e1)
	-- 此外，这张卡有「漫画英雄 亚瑟王」在作为超量素材的场合，得到以下效果。●这张卡战斗破坏怪兽送去墓地时，把这张卡1个超量素材取除才能发动。破坏的怪兽从游戏中除外，给与对方基本分那个原本攻击力数值的伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(13030280,0))  --"除外并伤害"
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCondition(c13030280.damcon)
	e2:SetCost(c13030280.damcost)
	e2:SetTarget(c13030280.damtg)
	e2:SetOperation(c13030280.damop)
	c:RegisterEffect(e2)
end
-- 战破抗性判定：破坏原因包含战斗破坏（REASON_BATTLE）
function c13030280.valcon(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 效果发动条件：有「漫画英雄 亚瑟王」（77631175）作为超量素材，自身仍与战斗相关且战破对象为墓地怪兽
function c13030280.damcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return c:GetOverlayGroup():IsExists(Card.IsCode,1,nil,77631175)
		and c:IsRelateToBattle() and bc:IsLocation(LOCATION_GRAVE) and bc:IsType(TYPE_MONSTER)
end
-- 检查并支付发动代价：取除这张卡的1个超量素材
function c13030280.damcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 检查战破怪兽能否被除外，设置广义对象及除外、伤害操作信息
function c13030280.damtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetHandler():GetBattleTarget()
	if chk==0 then return bc:IsAbleToRemove() end
	-- 将战斗破坏的怪兽设为当前连锁的处理对象（不取对象效果的广义对象）
	Duel.SetTargetCard(bc)
	-- 设置操作信息：从墓地除外该战斗破坏的怪兽
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,bc,1,bc:GetControler(),LOCATION_GRAVE)
	-- 设置操作信息：给与对方该怪兽原本攻击力数值的伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,bc:GetBaseAttack())
end
-- 效果处理：将战斗破坏的怪兽除外，成功后给与对方其原本攻击力数值的伤害
function c13030280.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时记录的战斗破坏怪兽
	local bc=Duel.GetFirstTarget()
	-- [YGO402 真实脚本缺陷] 确认对象仍与本效果相关并将其表侧除外；damtg 已登记 CATEGORY_REMOVE 操作信息且此处必执行 Duel.Remove，但 e2:SetCategory(CATEGORY_DAMAGE) 漏写了 CATEGORY_REMOVE（应为 CATEGORY_REMOVE+CATEGORY_DAMAGE），影响依赖 SetCategory 的效果分类检测与 AI 判断
	if bc:IsRelateToEffect(e) and Duel.Remove(bc,POS_FACEUP,REASON_EFFECT)>0 then
		-- 以效果原因给与对方该怪兽原本攻击力数值的伤害
		Duel.Damage(1-tp,bc:GetBaseAttack(),REASON_EFFECT)
	end
end
