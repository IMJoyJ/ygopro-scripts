--リンク・デス・ターレット
-- 效果：
-- ①：作为这张卡的发动时的效果处理，给这张卡放置4个指示物。
-- ②：每次自己受到战斗伤害给这张卡放置1个指示物。
-- ③：自己主要阶段2，把这张卡1个指示物取除，以自己墓地1只「弹丸」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化，从场上离开的场合除外。这个效果发动的回合，自己不是暗属性连接怪兽不能从额外卡组特殊召唤。
function c55034079.initial_effect(c)
	c:EnableCounterPermit(0x48)
	-- ①：作为这张卡的发动时的效果处理，给这张卡放置4个指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_COUNTER)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c55034079.target)
	e1:SetOperation(c55034079.activate)
	c:RegisterEffect(e1)
	-- ②：每次自己受到战斗伤害给这张卡放置1个指示物。
	local e2=Effect.CreateEffect(c)
	-- 【诊断确认·冗余代码（Info/YGO402）】e2 为 EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS（不入连锁），ocgcore 仅对入连锁发动效果使用 SetCategory，此处设置 CATEGORY_COUNTER 无实际规则作用，属冗余写法（不影响实际运行效果），可移除。
	e2:SetCategory(CATEGORY_COUNTER)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_DAMAGE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(c55034079.ctcon)
	e2:SetOperation(c55034079.ctop)
	c:RegisterEffect(e2)
	-- ③：自己主要阶段2，把这张卡1个指示物取除，以自己墓地1只「弹丸」怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽的效果无效化，从场上离开的场合除外。这个效果发动的回合，自己不是暗属性连接怪兽不能从额外卡组特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCondition(c55034079.spcon)
	e3:SetCost(c55034079.spcost)
	e3:SetTarget(c55034079.sptg)
	e3:SetOperation(c55034079.spop)
	c:RegisterEffect(e3)
	-- 注册特殊召唤自定义活动计数器（ID 55034079），用于检查本回合内是否特殊召唤过暗属性连接怪兽以外的额外卡组怪兽。
	Duel.AddCustomActivityCounter(55034079,ACTIVITY_SPSUMMON,c55034079.counterfilter)
end
-- 发动时的对象检查函数：确认发动时能否给自身放置4个指示物（0x48）。
function c55034079.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	-- 时点检查（chk==0）：判定自己能否向这张卡放置4个 0x48 指示物。
	if chk==0 then return Duel.IsCanAddCounter(tp,0x48,4,c) end
end
-- 发动时的效果处理函数：若自身仍与效果有联系，则给这张卡放置4个 0x48 指示物。
function c55034079.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		c:AddCounter(0x48,4)
	end
end
-- 活动计数器过滤函数：返回 true 表示不计入违规——非从额外卡组特殊召唤的怪兽，或表侧表示的暗属性连接怪兽均允许。
function c55034079.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or (c:IsType(TYPE_LINK) and c:IsAttribute(ATTRIBUTE_DARK) and c:IsFaceup())
end
-- ②效果的触发条件：受到伤害的玩家为自己（ep==tp）且伤害原因为战斗伤害（REASON_BATTLE）。
function c55034079.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and bit.band(r,REASON_BATTLE)==REASON_BATTLE
end
-- ②效果的处理：不入连锁地给这张卡放置1个 0x48 指示物。
function c55034079.ctop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():AddCounter(0x48,1)
end
-- ③效果的发动条件函数：仅限自己回合的主要阶段2。
function c55034079.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是自己（tp）且当前阶段为主要阶段2（PHASE_MAIN2）。
	return Duel.GetTurnPlayer()==tp and Duel.GetCurrentPhase()==PHASE_MAIN2
end
-- ③效果的代价函数：检查能否取除自身1个指示物，以及本回合是否未违反暗属性连接怪兽以外的额外特召誓约。
function c55034079.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanRemoveCounter(tp,0x48,1,REASON_EFFECT)
		-- 检查本回合特殊召唤自定义活动计数器计数为0（即此前未从额外卡组特召过非暗属性连接怪兽）。
		and Duel.GetCustomActivityCount(55034079,tp,ACTIVITY_SPSUMMON)==0 end
	c:RemoveCounter(tp,0x48,1,REASON_EFFECT)
	-- 这个效果发动的回合，自己不是暗属性连接怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c55034079.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将誓约性质的特殊召唤限制效果注册到玩家自己（tp）上，持续至回合结束。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制过滤函数：禁止从额外卡组特殊召唤不是暗属性连接怪兽的怪兽。
function c55034079.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not (c:IsType(TYPE_LINK) and c:IsAttribute(ATTRIBUTE_DARK)) and c:IsLocation(LOCATION_EXTRA)
end
-- ③效果的墓地目标过滤函数：筛选「弹丸」字段（0x102）且可被此效果特殊召唤的怪兽。
function c55034079.spfilter(c,e,tp)
	return c:IsSetCard(0x102) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的对象函数：检查场上有空怪兽格且自己墓地存在符合条件的「弹丸」怪兽。
function c55034079.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c55034079.spfilter(chkc,e,tp) end
	-- 检查自己主要怪兽区是否有至少1个可用空格（LOCATION_MZONE）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可作为效果对象的「弹丸」怪兽。
		and Duel.IsExistingTarget(c55034079.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己发送选择要特殊召唤的怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的「弹丸」怪兽作为发动对象。
	local g=Duel.SelectTarget(tp,c55034079.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：预计从墓地特殊召唤1只选定的「弹丸」怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的处理函数：若自身与目标仍有关联，表侧特殊召唤该怪兽，并施加效果无效与离场除外的单卡效果。
function c55034079.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取③效果发动时所选的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e)
		-- 以表侧表示特殊召唤对象怪兽到自己场上，并判断是否成功特殊召唤。
		and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的怪兽的效果无效化（施加 EFFECT_DISABLE，直到离场等重置）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		tc:RegisterEffect(e1,true)
		-- 这个效果特殊召唤的怪兽的效果无效化（施加 EFFECT_DISABLE_EFFECT，覆盖/离场等时重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		tc:RegisterEffect(e2,true)
		-- 从场上离开的场合除外（施加不可被无效的 EFFECT_LEAVE_FIELD_REDIRECT，值为 LOCATION_REMOVED）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e3:SetValue(LOCATION_REMOVED)
		tc:RegisterEffect(e3,true)
	end
end
