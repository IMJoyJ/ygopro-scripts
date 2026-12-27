--ブラック・レイ・ランサー
-- 效果：
-- 水属性3星怪兽×2
-- 1回合1次，把这张卡1个超量素材取除，选择场上表侧表示存在的1只怪兽才能发动。选择的怪兽的效果直到结束阶段时无效。
function c74416224.initial_effect(c)
	-- 设置超量召唤手续：水属性3星怪兽×2
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WATER),3,2)
	c:EnableReviveLimit()
	-- 1回合1次，把这张卡1个超量素材取除，选择场上表侧表示存在的1只怪兽才能发动。选择的怪兽的效果直到结束阶段时无效。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetDescription(aux.Stringid(74416224,0))  --"效果无效化"
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c74416224.cost)
	e1:SetTarget(c74416224.target)
	e1:SetOperation(c74416224.operation)
	c:RegisterEffect(e1)
end
-- ①效果代价函数：检查并从这张卡取除1个超量素材
function c74416224.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ①效果取对象函数：选择场上1只表侧表示怪兽作为对象并设置无效化操作信息
function c74416224.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 发动检查：确认场上存在至少1只表侧表示的怪兽可成为对象
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择表侧表示的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择场上1只表侧表示的怪兽并设为本次连锁的对象
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置本次连锁无效化对象怪兽效果的操作信息（CATEGORY_DISABLE）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ①效果处理函数：若对象怪兽仍表侧表示且与本效果有联系，则赋予其效果无效与发动效果无效直到结束阶段
function c74416224.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 选择的怪兽的效果直到结束阶段时无效（赋予EFFECT_DISABLE）。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 选择的怪兽的效果直到结束阶段时无效（赋予EFFECT_DISABLE_EFFECT）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【静态诊断YGO307真实缺陷】给目标怪兽注册EFFECT_DISABLE_EFFECT时缺少e2:SetValue(RESET_TURN_SET)。据ocgcore源码processor.cpp(2060-2068、4109-4116)，EFFECT_DISABLE_EFFECT会自动创建EFFECT_DISABLE_CHAIN，其reset_flag直接取自RESET_EVENT | deffect->get_value()；缺省时该派生效果不含RESET_TURN_SET，若目标怪兽发动效果进入连锁后被变为里侧表示，e2虽会被重置但已生成的EFFECT_DISABLE_CHAIN不会随RESET_TURN_SET解除，导致该效果仍会被错误无效。应补充e2:SetValue(RESET_TURN_SET)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
