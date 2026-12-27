--ヘルフレイムゴースト
-- 效果：
-- 炎族4星怪兽×2
-- 1回合1次，把这张卡1个超量素材取除才能发动。这张卡的攻击力直到对方的结束阶段时上升500。此外，攻击力2500以上的这张卡被破坏时，选择双方墓地的怪兽合计3只从游戏中除外。
function c58712976.initial_effect(c)
	-- 炎族4星怪兽×2
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_PYRO),4,2)
	c:EnableReviveLimit()
	-- 1回合1次，把这张卡1个超量素材取除才能发动。这张卡的攻击力直到对方的结束阶段时上升500。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetDescription(aux.Stringid(58712976,0))  --"攻击上升"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c58712976.cost)
	e1:SetOperation(c58712976.operation)
	c:RegisterEffect(e1)
	-- 此外，攻击力2500以上的这张卡被破坏时，选择双方墓地的怪兽合计3只从游戏中除外。【脚本缺陷】e2漏设e2:SetCategory(CATEGORY_REMOVE)
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(58712976,1))  --"除外"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCondition(c58712976.rmcon)
	e2:SetTarget(c58712976.rmtg)
	e2:SetOperation(c58712976.rmop)
	c:RegisterEffect(e2)
end
-- ①效果的发动代价函数：检查并取除自身1个超量素材
function c58712976.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果的处理函数：若自身表侧表示且与效果有联系则使其攻击力直到对方结束阶段上升500
function c58712976.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 这张卡的攻击力直到对方的结束阶段时上升500
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END,2)
		c:RegisterEffect(e1)
	end
end
-- ②效果的发动条件函数：判断自身被破坏前在场上的攻击力是否在2500以上
function c58712976.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetPreviousAttackOnField()>=2500
end
-- 定义②效果的对象过滤条件：怪兽卡且可以被除外
function c58712976.filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- ②效果的对象选择与操作信息设置函数：必发效果，双方墓地存在3只可除外怪兽时必须选择3只
function c58712976.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c58712976.filter(chkc) end
	if chk==0 then return true end
	-- 检查双方墓地是否存在至少3只可以被除外的怪兽
	if Duel.IsExistingTarget(c58712976.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,3,nil) then
		-- 提示自己选择要除外的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 从双方墓地选择合计3只可除外的怪兽作为对象
		local g=Duel.SelectTarget(tp,c58712976.filter,tp,LOCATION_GRAVE,LOCATION_GRAVE,3,3,nil)
		-- 设置当前连锁的操作信息：将选中的3只墓地怪兽除外
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,3,PLAYER_ALL,LOCATION_GRAVE)
	end
end
-- ②效果的处理函数：过滤仍与效果有联系的对象怪兽并将其表侧除外
function c58712976.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象卡片组
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	if not g then return end
	local rg=g:Filter(Card.IsRelateToEffect,nil,e)
	if rg:GetCount()>0 then
		-- 以效果原因将仍与效果有联系的对象怪兽表侧除外【脚本缺陷/YGO402】所属效果e2在initial_effect中漏设SetCategory(CATEGORY_REMOVE)，尽管rmtg已设置CATEGORY_REMOVE的OperationInfo，缺少效果分类会导致依赖IsHasCategory(CATEGORY_REMOVE)的效果判定或AI识别漏判该除外效果；应在e2定义中补上e2:SetCategory(CATEGORY_REMOVE)
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)
	end
end
