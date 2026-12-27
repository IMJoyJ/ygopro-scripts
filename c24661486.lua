--コールド・エンチャンター
-- 效果：
-- 丢弃1张手卡才能发动。选择场上表侧表示存在的1只怪兽放置1个冰指示物。只要这张卡在场上表侧表示存在，这张卡的攻击力上升场上的冰指示物数量×300的数值。
function c24661486.initial_effect(c)
	-- 丢弃1张手卡才能发动。选择场上表侧表示存在的1只怪兽放置1个冰指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(24661486,0))  --"放置指示物"
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c24661486.cost)
	e1:SetTarget(c24661486.target)
	e1:SetOperation(c24661486.operation)
	c:RegisterEffect(e1)
	-- 只要这张卡在场上表侧表示存在，这张卡的攻击力上升场上的冰指示物数量×300的数值。
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(c24661486.atkval)
	c:RegisterEffect(e2)
end
c24661486.mentioned_counter={
	[0x1015]=true,
}
-- ①效果的发动代价函数：检查并支付丢弃1张手卡的Cost
function c24661486.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己手卡是否存在除自身外至少1张可丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 让发动玩家从手卡选择并丢弃1张可丢弃的卡作为发动代价
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD)
end
-- ①效果的对象选择与操作信息设置函数（存在YGO304缺陷：chkc分支缺少位置限定）
function c24661486.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验仅检查chkc:IsCanAddCounter(0x1015,1)而缺少chkc:IsLocation(LOCATION_MZONE)。ocgcore中card::is_can_add_counter无loc参数时仅检查LOCATION_ONFIELD与POS_FACEUP，且冰指示物(0x1015)含COUNTER_WITHOUT_PERMIT标志可置于任意表侧卡上；实战中被暗迁士等效果转对象时可能非法转至魔陷区的表侧卡。应改为chkc:IsLocation(LOCATION_MZONE) and chkc:IsCanAddCounter(0x1015,1)
	if chkc then return chkc:IsCanAddCounter(0x1015,1) end
	-- 发动前检查双方怪兽区是否存在至少1只可放置1个冰指示物的表侧表示怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,0x1015,1) end
	-- 向发动玩家提示选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动玩家从双方怪兽区选择1只可放置冰指示物的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,0x1015,1)
	-- 记录操作信息：放置1个指示物（目标与玩家由结算时决定）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
-- ①效果的结算函数：给仍与效果相关联且可放置冰指示物的对象怪兽放置1个冰指示物
function c24661486.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁选择的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsCanAddCounter(0x1015,1) then
		tc:AddCounter(0x1015,1)
	end
end
-- ②效果的攻击力加成数值计算函数
function c24661486.atkval(e,c)
	-- 统计双方场上全部冰指示物的总数并乘以300，作为这张卡上升的攻击力
	return Duel.GetCounter(0,1,1,0x1015)*300
end
