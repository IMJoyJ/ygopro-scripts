--DDD超死偉王ホワイテスト・ヘル・アーマゲドン
-- 效果：
-- ←1 【灵摆】 1→
-- ①：1回合1次，对方怪兽的攻击宣言时以自己场上1只「DDD」同调怪兽为对象才能发动。持有那只怪兽的攻击力以下的守备力的对方场上的怪兽全部破坏，给与对方破坏的怪兽数量×1000伤害。
-- 【怪兽效果】
-- 「DD」调整＋调整以外的「DDD」怪兽1只以上
-- ①：只要这张卡在怪兽区域存在，对方不能把自己场上的怪兽作为效果的对象。
-- ②：这张卡已在怪兽区域存在的状态，这张卡以外的怪兽召唤·特殊召唤的场合才能发动。对方选自身场上1只灵摆怪兽。那只怪兽以外的对方场上的怪兽的效果无效化。
-- ③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
function c72402069.initial_effect(c)
	c:EnableReviveLimit()
	-- 为这张灵摆同调怪兽启用灵摆属性（刻度1），参数false表示不注册作为灵摆卡的卡的发动效果（需先从额外卡组同调召唤后再经自身效果置入灵摆区）
	aux.EnablePendulumAttribute(c,false)
	-- 设置同调召唤素材要求：「DD」调整＋调整以外的「DDD」怪兽1只以上
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0xaf),aux.NonTuner(Card.IsSetCard,0x10af),1)
	-- 【灵摆效果】①：1回合1次，对方怪兽的攻击宣言时以自己场上1只「DDD」同调怪兽为对象才能发动。持有那只怪兽的攻击力以下的守备力的对方场上的怪兽全部破坏，给与对方破坏的怪兽数量×1000伤害。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(72402069,0))  --"破坏并伤害"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(c72402069.descon)
	e1:SetTarget(c72402069.destg)
	e1:SetOperation(c72402069.desop)
	c:RegisterEffect(e1)
	-- 【怪兽效果】①：只要这张卡在怪兽区域存在，对方不能把自己场上的怪兽作为效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 仅当发动效果的玩家是对方时禁止将其选为效果对象（即自己仍可将自己场上的怪兽作为对象）
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	-- 【怪兽效果】②：这张卡已在怪兽区域存在的状态，这张卡以外的怪兽召唤·特殊召唤的场合才能发动。对方选自身场上1只灵摆怪兽。那只怪兽以外的对方场上的怪兽的效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(72402069,1))  --"效果无效"
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c72402069.distg)
	e3:SetOperation(c72402069.disop)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
	-- 【怪兽效果】③：怪兽区域的这张卡被破坏的场合才能发动。这张卡在自己的灵摆区域放置。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(72402069,3))  --"这张卡在自己的灵摆区域放置"
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetCode(EVENT_DESTROYED)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCondition(c72402069.pencon)
	e6:SetTarget(c72402069.pentg)
	e6:SetOperation(c72402069.penop)
	c:RegisterEffect(e6)
end
-- 灵摆效果①的发动条件：判定攻击怪兽的控制者是否为对方
function c72402069.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前攻击怪兽的控制者不等于己方tp（即对方怪兽的攻击宣言）
	return Duel.GetAttacker():GetControler()~=tp
end
-- 过滤函数：找出自己场上表侧表示的「DDD」同调怪兽，且对方场上至少存在1只守备力在其攻击力以下的怪兽
function c72402069.desfilter1(c,tp)
	return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsSetCard(0x10af)
		-- 追加检查对方怪兽区域是否存在至少1只符合desfilter2（守备力不高于该同调怪兽攻击力）的表侧表示怪兽
		and Duel.IsExistingMatchingCard(c72402069.desfilter2,tp,0,LOCATION_MZONE,1,nil,c:GetAttack())
end
-- 过滤函数：筛选对方场上表侧表示且守备力小于等于指定攻击力atk的怪兽
function c72402069.desfilter2(c,atk)
	return c:IsFaceup() and c:IsDefenseBelow(atk)
end
-- 灵摆效果①的Target函数：在发动时检查并选择自己场上1只合法的「DDD」同调怪兽为对象，并登记破坏与伤害的操作信息
function c72402069.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c72402069.desfilter1(chkc,tp) end
	-- 发动前检查自己场上是否存在符合desfilter1且能成为效果对象的「DDD」同调怪兽
	if chk==0 then return Duel.IsExistingTarget(c72402069.desfilter1,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向己方发送提示消息：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让己方选择自己场上1只符合desfilter1的「DDD」同调怪兽作为对象，并取出第一张卡tc
	local tc=Duel.SelectTarget(tp,c72402069.desfilter1,tp,LOCATION_MZONE,0,1,1,nil,tp):GetFirst()
	-- 获取对方场上所有表侧表示且守备力不高于tc攻击力的怪兽集合g
	local g=Duel.GetMatchingGroup(c72402069.desfilter2,tp,0,LOCATION_MZONE,nil,tc:GetAttack())
	-- 设置当前连锁的破坏操作信息：预计破坏对象为怪兽组g，数量为g中卡数
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 设置当前连锁的伤害操作信息：预计给与对方1-tp造成g中怪兽数量×1000点的伤害
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,g:GetCount()*1000)
end
-- 灵摆效果①的Operation函数：效果处理时重新按对象当前攻击力筛选对方场上守备力在其以下的怪兽并全部破坏，再按实际破坏数量×1000给与对方伤害
function c72402069.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的目标「DDD」同调怪兽tc
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 效果处理时重新获取对方场上所有表侧表示且守备力不高于tc当前攻击力的怪兽集合g
		local g=Duel.GetMatchingGroup(c72402069.desfilter2,tp,0,LOCATION_MZONE,nil,tc:GetAttack())
		if g:GetCount()==0 then return end
		-- 以效果原因破坏怪兽组g，并记录实际破坏成功的数量oc
		local oc=Duel.Destroy(g,REASON_EFFECT)
		-- 若实际破坏了至少1只怪兽，则以效果原因给与对方1-tp造成oc×1000点伤害
		if oc>0 then Duel.Damage(1-tp,oc*1000,REASON_EFFECT) end
	end
end
-- 过滤函数：筛选表侧表示的灵摆怪兽
function c72402069.disfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_PENDULUM)
end
-- 怪兽效果②的Target函数：检查事件组eg中不包含自身（即这张卡已在场上且是这张卡以外的怪兽召唤·特殊召唤），且对方场上有表侧表示灵摆怪兽
function c72402069.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not eg:IsContains(e:GetHandler())
		-- 确认对方怪兽区域至少存在1只符合disfilter的表侧表示灵摆怪兽
		and Duel.IsExistingMatchingCard(c72402069.disfilter,tp,0,LOCATION_MZONE,1,nil) end
end
-- 怪兽效果②的Operation函数：让对方选自身场上1只表侧表示灵摆怪兽，将该怪兽以外的对方场上可无效效果的怪兽全部无效化
function c72402069.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 向对方1-tp发送提示消息：请选择场上1只灵摆怪兽
	Duel.Hint(HINT_SELECTMSG,1-tp,aux.Stringid(72402069,2))  --"请选择场上1只灵摆怪兽"
	-- 由对方1-tp从自身怪兽区域选择1只表侧表示灵摆怪兽pc
	local pc=Duel.SelectMatchingCard(1-tp,c72402069.disfilter,tp,0,LOCATION_MZONE,1,1,nil):GetFirst()
	if not pc then return end
	-- 获取对方怪兽区域除pc外所有符合aux.NegateMonsterFilter（表侧表示、未被无效且为效果怪兽）的怪兽组g
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,pc)
	local tc=g:GetFirst()
	while tc do
		-- 那只怪兽以外的对方场上的怪兽的效果无效化（创建并赋予EFFECT_DISABLE，持续至离场/标准重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那只怪兽以外的对方场上的怪兽的效果无效化（创建并赋予EFFECT_DISABLE_EFFECT；【缺陷】缺少e2:SetValue(RESET_TURN_SET)，见id=34）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实脚本缺陷/YGO307】单卡无效化效果e2(EFFECT_DISABLE_EFFECT)缺少e2:SetValue(RESET_TURN_SET)。根据ocgcore源码(processor.cpp:2067/4115)，EFFECT_DISABLE_CHAIN的reset_flag会按deffect->get_value()拼接重置标志；漏写RESET_TURN_SET会导致该怪兽变为里侧表示时，其关联的EFFECT_DISABLE_CHAIN无法按预期随翻面重置。修复思路：补写e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- 怪兽效果③的发动条件：判定自身被破坏前位于怪兽区域且当前为表侧表示
function c72402069.pencon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsFaceup()
end
-- 怪兽效果③的Target函数：检查自己的左右灵摆区域至少有一个空位
function c72402069.pentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己tp的灵摆区0号位或1号位是否为空可用
	if chk==0 then return Duel.CheckLocation(tp,LOCATION_PZONE,0) or Duel.CheckLocation(tp,LOCATION_PZONE,1) end
end
-- 怪兽效果③的Operation函数：若自身仍与该效果相关联，则将其表侧表示放置到自己的灵摆区域
function c72402069.penop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡由己方表侧表示移动并放置到自己的灵摆区域，并立刻适用其灵摆效果
		Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
	end
end
