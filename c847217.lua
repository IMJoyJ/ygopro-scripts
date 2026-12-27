--オレイカルコスの魔封剣
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：装备怪兽的效果无效化。
-- ②：自己的场地区域有卡存在的场合，以自己场上1只效果怪兽为对象才能发动。那只效果怪兽直到对方回合结束时得到以下效果。
-- ●自己·对方回合1次，把1张手卡送去墓地，以场上1张表侧表示卡为对象才能发动。那张表侧表示卡破坏。
local s,id,o=GetID()
-- 初始化「山铜魔封剑」的效果：注册装备魔法通用处理、装备怪兽效果无效的装备效果及赋予破坏效果的起动效果
function s.initial_effect(c)
	-- 调用通用辅助函数添加装备魔法效果，允许装备给双方场上表侧表示的怪兽
	aux.AddEquipSpellEffect(c,true,true,Card.IsFaceup,nil)
	-- ①：装备怪兽的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_EQUIP)
	e1:SetCode(EFFECT_DISABLE)
	c:RegisterEffect(e1)
	-- 这个卡名的②的效果1回合只能使用1次。②：自己的场地区域有卡存在的场合，以自己场上1只效果怪兽为对象才能发动。那只效果怪兽直到对方回合结束时得到以下效果。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"得到效果"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.effcon)
	e2:SetTarget(s.efftg)
	e2:SetOperation(s.effop)
	c:RegisterEffect(e2)
end
-- 判断②效果的发动条件：检查自己场地区域是否存在至少1张卡
function s.effcon(e)
	-- 检查自己场地区域（LOCATION_FZONE）是否存在至少1张卡
	return Duel.IsExistingMatchingCard(aux.TRUE,e:GetHandlerPlayer(),LOCATION_FZONE,0,1,nil)
end
-- 过滤函数：判断卡片是否为表侧表示的效果怪兽
function s.cfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- ②效果的对象与发动处理：确认并选择自己场上1只表侧表示的效果怪兽作为对象
function s.efftg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.cfilter(chkc) end
	-- 检查自己怪兽区域是否存在可成为对象的表侧表示效果怪兽
	if chk==0 then return Duel.IsExistingTarget(s.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向控制者发送提示消息“请选择表侧表示的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让控制者选择自己怪兽区域1只表侧表示效果怪兽作为效果对象
	Duel.SelectTarget(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果的处理函数：若对象仍在场、表侧表示、为效果怪兽且不免疫本效果，则注册客户端提示标记并赋予破坏的二速效果（注意第41行标记注册存在重置常量重复相加缺陷）
function s.effop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() and tc:IsFaceup() and tc:IsType(TYPE_EFFECT)
		and not tc:IsImmuneToEffect(e) then
		-- 【真实缺陷 LUA111】重置标志中重复相加了 RESET_OPPO_TURN（0x20000000）；与 RESET_PHASE（0x40000000）相加后发生二进制进位溢出，结果为 0x80000000（即 RESET_CHAIN），导致 RESET_PHASE 与 RESET_OPPO_TURN 两位均被清零。影响：「山铜魔封剑」效果适用中的客户端提示标记不会持续到对方回合结束，而会在当前连锁处理完毕时立刻消失（第50行实际赋予的 e2 仅写了一次 RESET_OPPO_TURN，不受此缺陷影响）。正确写法应删去多余的一个 +RESET_OPPO_TURN，或改用按位或 '|' 组合。
		tc:RegisterFlagEffect(0,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN+RESET_OPPO_TURN,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,1))  --"「山铜魔封剑」效果适用中"
		-- ●自己·对方回合1次，把1张手卡送去墓地，以场上1张表侧表示卡为对象才能发动。那张表侧表示卡破坏。
		local e2=Effect.CreateEffect(tc)
		e2:SetDescription(aux.Stringid(id,2))  --"破坏效果（山铜魔封剑）"
		e2:SetCategory(CATEGORY_DESTROY)
		e2:SetType(EFFECT_TYPE_QUICK_O)
		e2:SetCode(EVENT_FREE_CHAIN)
		e2:SetRange(LOCATION_MZONE)
		e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
		e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
		e2:SetCountLimit(1)
		e2:SetCost(s.descost)
		e2:SetTarget(s.destg)
		e2:SetOperation(s.desop)
		tc:RegisterEffect(e2)
	end
end
-- 所赋予效果的发动代价：提示对方后将1张手卡作为代价送去墓地
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡中是否存在至少1张可作为代价送去墓地的卡（排除了自身这张在场怪兽）
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToGraveAsCost,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 向对方提示“对方选择了：……”及该赋予效果的描述文本
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 让控制者选择1张可作为代价送去墓地的手卡并以 REASON_COST 原因送去墓地
	Duel.DiscardHand(tp,Card.IsAbleToGraveAsCost,1,1,REASON_COST)
end
-- 过滤函数：判断卡片是否为表侧表示的卡
function s.desfilter(c)
	return c:IsFaceup()
end
-- 所赋予效果的对象与发动处理：确认并选择场上1张表侧表示的卡作为破坏对象，并设置破坏操作信息
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and s.desfilter(chkc) end
	-- 检查双方场上是否存在至少1张可成为对象的表侧表示卡
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) end
	-- 向控制者发送提示消息“请选择要破坏的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让控制者选择双方场上1张表侧表示卡作为破坏对象
	local g=Duel.SelectTarget(tp,s.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置本次连锁的破坏操作信息，预计破坏所选对象卡1张
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 所赋予效果的处理函数：若对象卡仍与本次连锁有关联且为表侧表示，则将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的破坏对象卡
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToChain() and tc:IsFaceup() then
		-- 以效果破坏（REASON_EFFECT）方式破坏对象卡
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
