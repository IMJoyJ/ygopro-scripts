--トリックスター・スイートデビル
-- 效果：
-- 「淘气仙星」怪兽2只
-- ①：只要这张卡在怪兽区域存在，每次这张卡所连接区的怪兽被战斗·效果破坏送去墓地，给与对方200伤害。
-- ②：每次「淘气仙星」怪兽的效果让对方受到伤害发动。对方场上的全部表侧表示怪兽的攻击力直到回合结束时下降这张卡所连接区的怪兽数量×200。
function c94626871.initial_effect(c)
	c:EnableReviveLimit()
	-- 定义连接召唤素材条件：需要恰好2只「淘气仙星」(0xfb)怪兽作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0xfb),2,2)
	-- ①：只要这张卡在怪兽区域存在，每次这张卡所连接区的怪兽被战斗·效果破坏送去墓地，给与对方200伤害。（注册为场上不入连锁的诱发永续效果e2）
	local e2=Effect.CreateEffect(c)
	-- 【规范提示 / YGO402（非功能缺陷）】e2是EFFECT_TYPE_CONTINUOUS（不入连锁），SetCategory仅对入连锁效果有意义；此处e2:SetCategory(CATEGORY_DAMAGE)属于冗余写法，不影响正常伤害结算，可移除以保持脚本整洁。
	e2:SetCategory(CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c94626871.damcon)
	e2:SetOperation(c94626871.damop)
	c:RegisterEffect(e2)
	-- ②：每次「淘气仙星」怪兽的效果让对方受到伤害发动。对方场上的全部表侧表示怪兽的攻击力直到回合结束时下降这张卡所连接区的怪兽数量×200。（注册为场上必发诱发效果e3）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_DAMAGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c94626871.atkcon)
	e3:SetOperation(c94626871.atkop)
	c:RegisterEffect(e3)
end
-- 定义e2的送墓事件过滤函数：计算怪兽送墓前的区域序号（若此前由对方控制则偏移+16），判断其是否因战斗或效果被破坏、此前位于怪兽区且在e2持有者所连接区内。
function c94626871.cfilter(c,tp,zone)
	local seq=c:GetPreviousSequence()
	if c:IsPreviousControler(1-tp) then seq=seq+16 end
	return c:IsReason(REASON_DESTROY) and c:IsReason(REASON_BATTLE+REASON_EFFECT)
		and c:IsPreviousLocation(LOCATION_MZONE) and bit.extract(zone,seq)~=0
end
-- 定义e2的发动条件函数：检查本次送墓卡片组eg中是否存在至少1只满足cfilter（先前位于这张卡连接区且因战斗或效果破坏送墓）的怪兽。
function c94626871.damcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c94626871.cfilter,1,nil,tp,e:GetHandler():GetLinkedZone())
end
-- 定义e2的处理函数：播放这张卡的动画提示（不入连锁），并给与对方200效果伤害。
function c94626871.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方显示「淘气仙星·斯威特戴薇儿」(94626871)的效果适用提示动画。
	Duel.Hint(HINT_CARD,0,94626871)
	-- 以效果原因给与对方200点伤害。
	Duel.Damage(1-tp,200,REASON_EFFECT)
end
-- 定义e3的发动条件函数：检查受到伤害的是对方、伤害不是战斗伤害、存在原因效果re，且re是「淘气仙星」(0xfb)怪兽发动的效果。
function c94626871.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp and bit.band(r,REASON_BATTLE)==0 and re
		and re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsSetCard(0xfb)
end
-- 定义e3的效果处理函数：统计当前这张卡所连接区的怪兽数量ct（若为0则直接结束），对对方场上全部表侧表示怪兽分别注册攻击力下降ct×200、直到回合结束的永续单卡效果。
function c94626871.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetLinkedGroupCount()
	if ct<=0 then return end
	-- 获取对方场上全部表侧表示怪兽卡片组。
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil)
	local tc=g:GetFirst()
	while tc do
		-- 对方场上的全部表侧表示怪兽的攻击力直到回合结束时下降这张卡所连接区的怪兽数量×200。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-ct*200)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		tc=g:GetNext()
	end
end
