--環境適応力
local s,id,o=GetID()
-- 卡片初始化函数，注册场地魔法发动效果 e1、召唤/特召加攻防效果 e2、被破坏时全场无效并还原攻守效果 e3 以及准备阶段从墓地放置到场地区的效果 e4。
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 为当前卡片注册合并延迟事件监听，合并通常召唤成功和特殊召唤成功时点。
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,{EVENT_SUMMON_SUCCESS,EVENT_SPSUMMON_SUCCESS})
	-- ①：每次怪兽召唤·特殊召唤，若场上有与那只怪兽相同种族的表侧表示怪兽存在，则那只召唤·特殊召唤的怪兽的攻击力·守备力上升1000。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(custom_code)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCondition(s.atkcon)
	e2:SetTarget(s.atktg)
	e2:SetOperation(s.atkop)
	c:RegisterEffect(e2)
	-- ②：这张卡被破坏的场合发动。场上全部表侧表示怪兽的效果无效化，攻击力·守备力变成各自的原本数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_DISABLE+CATEGORY_ATKCHANGE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetTarget(s.distg)
	e3:SetOperation(s.disop)
	c:RegisterEffect(e3)
	-- ③：1回合1次，自己·对方的准备阶段，场地区域没有卡存在的场合才能发动。墓地的这张卡在自己的场地区域表侧表示放置。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e4:SetCountLimit(1)
	e4:SetCondition(s.ftcon)
	e4:SetTarget(s.fttg)
	e4:SetOperation(s.ftop)
	c:RegisterEffect(e4)
end
-- 效果 e2 的发动条件函数，确认引发事件的卡片组不包含这张场地卡自身。
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	return not eg:IsContains(e:GetHandler())
end
-- 过滤函数，判断怪兽是否表侧表示且双方场上存在至少1只与其同种族的其他表侧表示怪兽。
function s.atkfilter(c)
	-- 检查卡片表侧表示且双方怪兽区存在除自身外与其同种族的表侧表示怪兽。
	return c:IsFaceup() and Duel.IsExistingMatchingCard(aux.AND(Card.IsFaceup,Card.IsRace),0,LOCATION_MZONE,LOCATION_MZONE,1,c,c:GetRace())
end
-- 效果 e2 的对象设置函数，筛选引发事件中符合条件的怪兽并设为连锁对象。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(s.atkfilter,nil)
	if chk==0 then return g:GetCount()>0 end
	-- 将满足条件的召唤·特殊召唤怪兽组设置为当前连锁的处理对象。
	Duel.SetTargetCard(g)
end
-- 过滤函数，判断怪兽是否不受当前效果影响。
function s.cfilter(c,e)
	return not c:IsImmuneToEffect(e)
end
-- 效果 e2 的处理函数，令仍与连锁相关且不受免疫的召唤怪兽攻击力·守备力各上升1000。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取与当前连锁相关且不受该效果免疫的目标怪兽组。
	local g=Duel.GetTargetsRelateToChain():Filter(s.cfilter,nil,e)
	if g:GetCount()>0 then
		-- 遍历目标怪兽组中的每一只怪兽。
		for tc in aux.Next(g) do
			-- 那只怪兽的攻击力·守备力上升1000。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetValue(1000)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_UPDATE_DEFENSE)
			tc:RegisterEffect(e2)
		end
	end
end
-- 效果 e3 的对象设置函数，必发效果总是返回可发动，并登记场上可被无效的效果怪兽。
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方怪兽区所有表侧表示且未被无效的效果怪兽。
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置操作信息，声明将使获取到的表侧效果怪兽无效化。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
end
-- 效果 e3 的处理函数，先无效场上所有表侧效果怪兽的效果并刷新场地，再将全部表侧怪兽攻守设为原本数值。
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取双方怪兽区所有可被无效效果的表侧效果怪兽。
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 遍历需要无效效果的怪兽组。
	for tc in aux.Next(g) do
		-- 场上全部表侧表示效果怪兽的永续效果无效化。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 场上全部表侧表示效果怪兽的发动效果与诱发效果无效化（变成里侧表示时重置）。
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetValue(RESET_TURN_SET)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
	-- 立刻刷新场地状态，使效果无效对攻守变更等永续效果的影响即时生效。
	Duel.AdjustAll()
	-- 重新获取双方怪兽区所有表侧表示的怪兽。
	g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 遍历场上所有表侧表示怪兽。
	for tc in aux.Next(g) do
		-- 场上全部表侧表示怪兽的攻击力·守备力变成各自的原本数值。
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetCode(EFFECT_SET_ATTACK_FINAL)
		e3:SetValue(tc:GetBaseAttack())
		e3:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e3)
		local e4=e3:Clone()
		e4:SetCode(EFFECT_SET_DEFENSE_FINAL)
		e4:SetValue(tc:GetBaseDefense())
		tc:RegisterEffect(e4)
	end
end
-- 效果 e4 的发动条件函数，检查双方场地区域是否没有任何卡。
function s.ftcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查双方场地区域的卡片数量是否为0。
	return Duel.GetFieldGroupCount(tp,LOCATION_FZONE,LOCATION_FZONE)==0
end
-- 效果 e4 的对象设置函数，确认自身未被禁止且可在己方场上唯一存在，并登记离开墓地信息。
function s.fttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return not e:GetHandler():IsForbidden() and e:GetHandler():CheckUniqueOnField(tp) end
	-- 设置操作信息，声明这张卡将离开墓地。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- 效果 e4 的处理函数，在不受王家长眠之谷限制时将这张卡表侧表示放到己方场地区域。
function s.ftop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与当前连锁相关且不受王家长眠之谷效果限制。
	if c:IsRelateToChain() and aux.NecroValleyFilter()(c) then
		-- 获取己方场地区域当前存在的场地魔法卡（若有）。
		local fc=Duel.GetFieldCard(tp,LOCATION_SZONE,5)
		if fc then
			-- 若己方场地区域已有场地魔法，则按规则将其送去墓地。
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 插入效果中断，使后续放置场地的处理与规则送墓视为不同时处理。
			Duel.BreakEffect()
		end
		-- 将这张卡以表侧表示移动到己方场地区域并立刻适用其效果。
		Duel.MoveToField(c,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
	end
end
