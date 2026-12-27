--DDD制覇王カイゼル
-- 效果：
-- ①：这张卡灵摆召唤成功的场合发动。对方场上的表侧表示的卡的效果直到回合结束时无效。
-- ②：这张卡灵摆召唤成功的回合的主要阶段1次，以自己的魔法与陷阱区域最多2张卡为对象才能发动。那些卡破坏。这个回合，这张卡在同1次的战斗阶段中在通常攻击外加上可以作出最多有这个效果破坏的卡数量的攻击。
function c44186624.initial_effect(c)
	-- ①：这张卡灵摆召唤成功的场合发动。对方场上的表侧表示的卡的效果直到回合结束时无效。（注：其disop内e2缺少SetValue(RESET_TURN_SET)，详见第49行说明）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c44186624.effcon)
	e1:SetTarget(c44186624.distg)
	e1:SetOperation(c44186624.disop)
	c:RegisterEffect(e1)
	-- 为②效果注册前提标记：这张卡灵摆召唤成功的回合（带EFFECT_FLAG_CANNOT_DISABLE，即使自身效果被无效仍会记录标记）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(c44186624.effcon)
	e2:SetOperation(c44186624.regop)
	c:RegisterEffect(e2)
	-- ②：这张卡灵摆召唤成功的回合的主要阶段1次，以自己的魔法与陷阱区域最多2张卡为对象才能发动。那些卡破坏。这个回合，这张卡在同1次的战斗阶段中在通常攻击外加上可以作出最多有这个效果破坏的卡数量的攻击。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(c44186624.descon)
	e3:SetTarget(c44186624.destg)
	e3:SetOperation(c44186624.desop)
	c:RegisterEffect(e3)
end
-- 判断这张卡是否是通过灵摆召唤出场的
function c44186624.effcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_PENDULUM)
end
-- ①效果的发动目标检测函数（必发效果，不取对象）
function c44186624.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查对方场上是否存在至少1张表侧表示的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsFaceup,tp,0,LOCATION_ONFIELD,1,nil) end
end
-- ①效果的处理函数：获取对方场上所有表侧表示的卡，逐一赋予直到回合结束时有效的无效效果（注意e2存在YGO307缺陷）
function c44186624.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上所有表侧表示的卡的卡片组
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_ONFIELD,nil)
	local tc=g:GetFirst()
	while tc do
		-- 对方场上的表侧表示的卡的效果直到回合结束时无效（挂上EFFECT_DISABLE禁用怪兽自身效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 对方场上的表侧表示的卡的效果直到回合结束时无效（挂上EFFECT_DISABLE_EFFECT禁用已发动效果；注：此处缺少SetValue(RESET_TURN_SET)）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷/YGO307】单卡EFFECT_DISABLE_EFFECT缺少e2:SetValue(RESET_TURN_SET)。按ocgcore源码(processor.cpp:2067,4115)，受影响卡发动效果时生成的EFFECT_DISABLE_CHAIN会以deffect->get_value()作为reset_flag；缺少RESET_TURN_SET会使该卡在效果处理前被变为里侧表示时，e2虽重置但已挂上的EFFECT_DISABLE_CHAIN不会重置，导致其已发动的连锁效果仍被错误无效。正确写法应补充e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
end
-- 在自己身上注册一个持续至回合结束或离场重置的FlagEffect（44186624），用于标记本回合已灵摆召唤成功
function c44186624.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(44186624,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- ②效果的发动条件：检查这张卡是否带有本回合灵摆召唤成功的FlagEffect（44186624）
function c44186624.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(44186624)~=0
end
-- 过滤函数：判定魔陷区的卡序列号是否小于5（即排除场地区域，仅限自己的魔法与陷阱区域）
function c44186624.filter(c)
	return c:GetSequence()<5
end
-- ②效果的发动目标函数：检测并选择自己魔法与陷阱区域1~2张卡作为破坏对象，并设置破坏操作信息
function c44186624.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c44186624.filter(chkc) end
	-- 检查自己魔法与陷阱区域是否存在至少1张可成为对象的卡
	if chk==0 then return Duel.IsExistingTarget(c44186624.filter,tp,LOCATION_SZONE,0,1,nil) end
	-- 向控制者发送提示信息：请选择要破坏的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己选择自己魔法与陷阱区域的1~2张卡作为当前连锁的对象
	local g=Duel.SelectTarget(tp,c44186624.filter,tp,LOCATION_SZONE,0,1,2,nil)
	-- 设置当前连锁的破坏操作信息（目标为选中的对象卡组g，数量为g的张数）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ②效果的处理函数：破坏仍与效果有联系的对象卡，若成功破坏且自身仍在场，则赋予自身追加攻击次数
function c44186624.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的对象卡片组，并过滤出仍与本效果有联系的卡
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 以效果破坏这些对象卡，并将实际破坏的卡数量记录为ct
	local ct=Duel.Destroy(g,REASON_EFFECT)
	if ct>0 and c:IsRelateToEffect(e) then
		-- 这个回合，这张卡在同1次的战斗阶段中在通常攻击外加上可以作出最多有这个效果破坏的卡数量的攻击（追加ct次攻击）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EXTRA_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(ct)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
