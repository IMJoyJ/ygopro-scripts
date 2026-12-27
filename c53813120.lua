--絢嵐たる権能
-- 效果：
-- ①：1回合1次，以包含「绚岚」卡的自己墓地3张速攻魔法卡为对象才能发动。以下适用。
-- ●那些卡回到卡组。那之后，自己抽1张。
-- ●这个回合中，自己场上的风属性怪兽的攻击力·守备力上升300。
-- ②：「旋风」发动时，以对方场上1张表侧表示卡为对象才能发动（同一连锁上最多1次）。那张卡的效果无效。
-- ③：这张卡被「旋风」的效果破坏的场合才能发动。这张卡在自己场上盖放。
local s,id,o=GetID()
-- 初始化「绚岚之权能」：记录「旋风」(5318639)卡名，注册卡片发动e1以及①回收增幅e2、②无效效果e3、③被旋风破坏自盖e4
function s.initial_effect(c)
	-- 记录这张卡的卡文记载了「旋风」(5318639)的卡名
	aux.AddCodeList(c,5318639)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，以包含「绚岚」卡的自己墓地3张速攻魔法卡为对象才能发动。以下适用。●那些卡回到卡组。那之后，自己抽1张。●这个回合中，自己场上的风属性怪兽的攻击力·守备力上升300。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"回收效果"
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCountLimit(1)
	e2:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_END_PHASE+TIMING_DAMAGE_STEP)
	e2:SetTarget(s.drtg)
	e2:SetOperation(s.drop)
	c:RegisterEffect(e2)
	-- ②：「旋风」发动时，以对方场上1张表侧表示卡为对象才能发动（同一连锁上最多1次）。那张卡的效果无效。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"无效效果"
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCondition(s.discon)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
	-- ③：这张卡被「旋风」的效果破坏的场合才能发动。这张卡在自己场上盖放。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"盖放"
	e4:SetCategory(CATEGORY_SSET)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetCondition(s.setcon)
	e4:SetTarget(s.settg)
	e4:SetOperation(s.setop)
	c:RegisterEffect(e4)
end
-- 过滤函数：筛选可回到卡组且能成为效果对象的速攻魔法卡
function s.tdfilter(c)
	return c:IsType(TYPE_QUICKPLAY) and c:IsAbleToDeck() and c:IsCanBeEffectTarget()
end
-- 子集校验函数：确认选出的卡片组中至少包含1张「绚岚」(0x1d1)字段的卡
function s.gcheck(g)
	return g:FilterCount(Card.IsSetCard,nil,0x1d1)>0
end
-- ①效果目标设置：从自己墓地选择满足3张且含「绚岚」卡的速攻魔法卡作为对象，并登记回卡组与抽卡操作信息
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己墓地中符合tdfilter条件的全部速攻魔法卡
	local dg=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_GRAVE,0,nil)
	if chk==0 then return dg:CheckSubGroup(s.gcheck,3,3) end
	-- 向自己发送选择提示：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	local g=dg:SelectSubGroup(tp,s.gcheck,false,3,3)
	-- 将选出的3张速攻魔法卡设为本效果的对象
	Duel.SetTargetCard(g)
	-- 登记将对象3张卡返回卡组的操作信息（CATEGORY_TODECK）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,3,0,0)
	-- 登记自己抽1张卡的操作信息（CATEGORY_DRAW）
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果处理：将仍与连锁相关的对象卡洗回卡组，若有卡回到卡组则抽1张，随后施加本回合自己场上风属性怪兽攻守上升300的效果
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前仍与本连锁相关的所有对象卡
	local g=Duel.GetTargetsRelateToChain()
	if #g~=0 then
		-- 将对象卡洗切返回卡组，并检查实际有卡成功回到卡组区域
		if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 and g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK) then
			-- 中断效果处理，使回卡组与后续抽卡视为不同时处理
			Duel.BreakEffect()
			-- 自己以效果原因抽1张卡
			Duel.Draw(tp,1,REASON_EFFECT)
			-- 中断效果处理，使抽卡与后续攻守上升适用视为不同时处理
			Duel.BreakEffect()
		end
	end
	-- ●这个回合中，自己场上的风属性怪兽的攻击力·守备力上升300。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.atktg)
	e1:SetValue(300)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将原本配置为增加攻击力的e1注册为场上效果（注意第85行错将e1再次SetCode修改为EFFECT_UPDATE_DEFENSE）
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	-- 【真实脚本缺陷/Warning】变量名写错！第83行已完成e1注册，第84行创建了e2=e1:Clone()，此处本应调用e2:SetCode(EFFECT_UPDATE_DEFENSE)，却错写成了e1:SetCode(EFFECT_UPDATE_DEFENSE)，直接篡改了已注册的e1（而e2仍保持EFFECT_UPDATE_ATTACK），属于严重的复制粘贴缺陷，必须改为e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e1:SetCode(EFFECT_UPDATE_DEFENSE)
	-- 注册克隆得到的e2（因第85行写错，实际注册时e2仍保持EFFECT_UPDATE_ATTACK，依靠已注册的e1被篡改成DEFENSE凑巧生效，但存在严重隐患）
	Duel.RegisterEffect(e2,tp)
end
-- 适用对象过滤：仅对风属性怪兽生效
function s.atktg(e,c)
	return c:IsAttribute(ATTRIBUTE_WIND)
end
-- ②效果发动条件：连锁发动的是魔法卡「旋风」(5318639)的发动（EFFECT_TYPE_ACTIVATE）
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:GetHandler():IsCode(5318639)
end
-- ②效果目标设置：以对方场上1张可被无效的表侧表示卡为对象，并登记无效操作信息
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 校验既有对象是否为对方场上的可无效表侧表示卡
	if chkc then return chkc:IsControler(1-tp) and chkc:IsOnField() and aux.NegateAnyFilter(chkc) end
	-- 发动可能性检查：确认对方场上存在至少1张可被无效的表侧表示卡
	if chk==0 then return Duel.IsExistingTarget(aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向自己发送选择提示：请选择要无效的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
	-- 让玩家选择对方场上1张可被无效的表侧表示卡作为对象
	local g=Duel.SelectTarget(tp,aux.NegateAnyFilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 登记将选定卡片效果无效的操作信息（CATEGORY_DISABLE）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ②效果处理：若对象卡仍表侧在场且可被无效，则无效与其相关的连锁并赋予EFFECT_DISABLE、EFFECT_DISABLE_EFFECT（陷阱怪兽额外赋予EFFECT_DISABLE_TRAPMONSTER）
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的第一个对象卡
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToChain() and tc:IsCanBeDisabledByEffect(e,false) then
		-- 无效与对象卡tc相关的连锁（直至其变成里侧表示）
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那张卡的效果无效。（赋予不可被无效的EFFECT_DISABLE）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那张卡的效果无效。（赋予不可被无效的EFFECT_DISABLE_EFFECT）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		if tc:IsType(TYPE_TRAPMONSTER) then
			-- 若对象是陷阱怪兽，额外赋予EFFECT_DISABLE_TRAPMONSTER使其怪兽效果同样无效
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e3)
		end
	end
end
-- ③效果发动条件：这张卡因效果破坏，且破坏它的效果卡片是「旋风」(5318639)
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and re:GetHandler():IsCode(5318639)
end
-- ③效果目标设置：确认这张卡可以盖放，并登记离开墓地的操作信息
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable() end
	-- 登记这张卡离开墓地的操作信息（CATEGORY_LEAVE_GRAVE）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- ③效果处理：若这张卡仍与本连锁相关且不受「王家长眠之谷」影响，则将其盖放到自己场上
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡是否仍与连锁相关且能被「王家长眠之谷」以外的规则移动
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 将「绚岚之权能」盖放到自己场上
		Duel.SSet(tp,c)
	end
end
