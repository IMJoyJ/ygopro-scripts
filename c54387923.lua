--シドレミコード・ビューティア
-- 效果：
-- ←2 【灵摆】 2→
-- ①：在自己的「七音服」灵摆怪兽的灵摆召唤成功时对方不能把怪兽的效果·魔法·陷阱卡发动。
-- 【怪兽效果】
-- 这个卡名的①的怪兽效果1回合只能使用1次。
-- ①：自己·对方回合，以对方场上1只效果怪兽为对象才能发动。这个回合，那张卡从场上离开的场合除外。自己的灵摆区域有偶数的灵摆刻度存在的场合，也能以对方场上1张表侧表示的魔法·陷阱卡为对象。
-- ②：1回合1次，这张卡和持有自己的灵摆区域的最低灵摆刻度×300以上的攻击力的怪兽进行战斗的伤害步骤开始时发动。那只怪兽破坏。
function c54387923.initial_effect(c)
	-- ←2 【灵摆】 2→ 为该灵摆怪兽注册灵摆刻度与灵摆发动/灵摆召唤属性
	aux.EnablePendulumAttribute(c)
	-- ①：在自己的「七音服」灵摆怪兽的灵摆召唤成功时对方不能把怪兽的效果·魔法·陷阱卡发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(c54387923.actcon)
	e1:SetOperation(c54387923.actop)
	c:RegisterEffect(e1)
	-- ①：在自己的「七音服」灵摆怪兽的灵摆召唤成功时对方不能把怪兽的效果·魔法·陷阱卡发动。（配合连锁串结束时补充设置连锁限制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCode(EVENT_CHAIN_END)
	e2:SetOperation(c54387923.subop)
	c:RegisterEffect(e2)
	-- 这个卡名的①的怪兽效果1回合只能使用1次。①：自己·对方回合，以对方场上1只效果怪兽为对象才能发动。这个回合，那张卡从场上离开的场合除外。自己的灵摆区域有偶数的灵摆刻度存在的场合，也能以对方场上1张表侧表示的魔法·陷阱卡为对象。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(54387923,0))  --"选择卡片离场除外"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,54387923)
	e3:SetTarget(c54387923.rmtg)
	e3:SetOperation(c54387923.rmop)
	c:RegisterEffect(e3)
	-- ②：1回合1次，这张卡和持有自己的灵摆区域的最低灵摆刻度×300以上的攻击力的怪兽进行战斗的伤害步骤开始时发动。那只怪兽破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(54387923,2))  --"对方怪兽破坏"
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_BATTLE_START)
	e4:SetCountLimit(1)
	e4:SetCondition(c54387923.descon)
	e4:SetTarget(c54387923.destg)
	e4:SetOperation(c54387923.desop)
	c:RegisterEffect(e4)
end
-- 定义筛选条件：自己场上表侧表示的灵摆召唤成功的「七音服」灵摆怪兽
function c54387923.actfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsSetCard(0x162) and c:IsType(TYPE_PENDULUM) and c:IsSummonType(SUMMON_TYPE_PENDULUM)
end
-- 灵摆效果①的condition函数：事件组中存在自己灵摆召唤成功的「七音服」灵摆怪兽
function c54387923.actcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c54387923.actfilter,1,nil,tp)
end
-- 灵摆效果①的operation函数：若当前无连锁则立即封锁对方连锁发动直到本连锁串结束；若当前连锁1则打标并注册监听，待连锁串结束时再施加封锁
function c54387923.actop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断当前是否不在连锁中（Duel.GetCurrentChain()==0）
	if Duel.GetCurrentChain()==0 then
		-- 设置直到连锁串结束为止的连锁发动限制
		Duel.SetChainLimitTillChainEnd(c54387923.chlimit)
	-- 判断当前是否处于连锁1（如在连锁处理中灵摆召唤的场合）
	elseif Duel.GetCurrentChain()==1 then
		c:RegisterFlagEffect(54387923,RESET_EVENT+RESETS_STANDARD,0,1)
		-- 【灵摆效果①辅助】注册监听EVENT_CHAINING与EVENT_BREAK_EFFECT的全局连续效果，若在连锁结束前有新连锁或BreakEffect则清除标记取消延迟封锁；并包含后续怪兽效果实现
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAINING)
		e1:SetOperation(c54387923.resetop)
		-- 为tp注册监听EVENT_CHAINING的全局连续效果e1
		Duel.RegisterEffect(e1,tp)
		local e2=e1:Clone()
		e2:SetCode(EVENT_BREAK_EFFECT)
		e2:SetReset(RESET_CHAIN)
		-- 为tp注册监听EVENT_BREAK_EFFECT的全局连续效果e2（本连锁结束时重置）
		Duel.RegisterEffect(e2,tp)
	end
end
-- 重置回调：清除此卡身上的flag标记54387923并销毁该临时监听效果
function c54387923.resetop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:ResetFlagEffect(54387923)
	e:Reset()
end
-- EVENT_CHAIN_END回调：若此卡仍有flag标记，则施加直到连锁串结束的连锁发动限制
function c54387923.subop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:GetFlagEffect(54387923)~=0 then
		-- 设置直到连锁串结束为止的连锁发动限制
		Duel.SetChainLimitTillChainEnd(c54387923.chlimit)
	end
end
-- 连锁限制判定函数：仅允许自己发动，或对方发动非卡片发动形式的魔法·陷阱效果
function c54387923.chlimit(e,ep,tp)
	return ep==tp or e:IsActiveType(TYPE_SPELL+TYPE_TRAP) and not e:IsHasType(EFFECT_TYPE_ACTIVATE)
end
-- 定义对象筛选条件：表侧表示的效果怪兽，或在szone为true时也可为表侧表示的魔法·陷阱卡
function c54387923.rfilter(c,szone)
	return c:IsFaceup() and (c:IsType(TYPE_EFFECT) or szone and c:IsType(TYPE_SPELL+TYPE_TRAP))
end
-- 定义筛选条件：当前灵摆刻度为偶数的灵摆卡
function c54387923.pfilter(c)
	return c:GetCurrentScale()%2==0
end
-- 怪兽效果①的target函数：检查自己灵摆区是否有偶数刻度，并选择对方场上1张符合条件的表侧表示卡片作为对象
function c54387923.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 判断自己灵摆区是否存在偶数灵摆刻度的卡
	local szone=Duel.IsExistingMatchingCard(c54387923.pfilter,tp,LOCATION_PZONE,0,1,nil)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and c54387923.rfilter(chkc,szone) end
	-- 发动条件检查：确认对方场上存在至少1张符合rfilter的对象卡
	if chk==0 then return Duel.IsExistingTarget(c54387923.rfilter,tp,0,LOCATION_ONFIELD,1,nil,szone) end
	-- 向自己玩家提示选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择对方场上1张符合rfilter条件的卡作为本连锁的对象
	Duel.SelectTarget(tp,c54387923.rfilter,tp,0,LOCATION_ONFIELD,1,1,nil,szone)
end
-- 怪兽效果①的operation函数：若对象仍与效果有关联，则赋予其直到回合结束为止离场时除外的单卡重定向效果
function c54387923.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本效果所选取的唯一对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 这个回合，那张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(54387923,1))  --"「西之七音服·比蒂娅」效果适用中"
		e1:SetType(EFFECT_TYPE_SINGLE)
		-- 【偏保守提醒/基本属误报】诊断提示EFFECT_LEAVE_FIELD_REDIRECT缺少EFFECT_FLAG_CANNOT_DISABLE。据ocgcore源码(effect.cpp:74-77)，当powner!=phandler且未设EFFECT_FLAG_OWNER_RELATE时，目标tc被效果无效不会禁用此重定向效果；因此常规以对方卡为对象时可正常工作。但若极端情况下tc变为与owner相同(powner==phandler)且被无效则会失效，规范上仍建议加上EFFECT_FLAG_CANNOT_DISABLE。
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT+RESET_PHASE+PHASE_END)
		e1:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e1,true)
	end
end
-- 怪兽效果②的condition函数：判断战斗对象是否为表侧表示，且攻击力大于等于自己灵摆区最低灵摆刻度×300
function c54387923.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if not (bc and bc:IsFaceup()) then return false end
	-- 获取自己灵摆区域中的全部卡片组
	local g=Duel.GetFieldGroup(tp,LOCATION_PZONE,0)
	if g:GetCount()==0 then return false end
	local _,min=g:GetMinGroup(Card.GetCurrentScale)
	return bc:IsAttackAbove(min*300)
end
-- 怪兽效果②的target函数：诱发必发，设置破坏对方战斗怪兽bc的操作信息
function c54387923.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	-- 设置当前连锁的CATEGORY_DESTROY操作信息，对象为战斗怪兽bc、数量为1
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,bc,1,0,0)
end
-- 怪兽效果②的operation函数：若对方战斗怪兽bc仍与本次战斗相关联，则用效果将其破坏
function c54387923.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if bc:IsRelateToBattle() then
		-- 以效果破坏原因将战斗怪兽bc破坏
		Duel.Destroy(bc,REASON_EFFECT)
	end
end
