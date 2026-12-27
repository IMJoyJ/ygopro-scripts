--面子蝙蝠
-- 效果：
-- ①：1回合最多3次，对方把怪兽召唤·特殊召唤的场合，以那之内的1只为对象才能发动。进行1次投掷硬币。表的场合，那只怪兽变成表侧攻击表示。里的场合，那只怪兽变成里侧守备表示。
-- ②：1回合1次，这张卡在怪兽区域存在的状态，场上的怪兽反转的场合或者表侧表示怪兽变成里侧守备表示的场合，以那之内的1只为对象才能发动（伤害步骤也能发动）。那只怪兽变成表侧攻击表示或里侧守备表示。
local s,id,o=GetID()
-- 初始化卡片效果：注册①对方召唤（e1）/特殊召唤（e2）时共用3次限制的硬币变表示形式诱发效果，以及②场上有怪兽反转或变成里侧守备时发动的变表示形式诱发效果（e3）
function s.initial_effect(c)
	-- ①：1回合最多3次，对方把怪兽召唤·特殊召唤的场合，以那之内的1只为对象才能发动。进行1次投掷硬币。表的场合，那只怪兽变成表侧攻击表示。里的场合，那只怪兽变成里侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"用①效果改变表现形式"
	e1:SetCategory(CATEGORY_COIN+CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(3,EFFECT_COUNT_CODE_SINGLE)
	e1:SetTarget(s.postg)
	e1:SetOperation(s.posop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：1回合1次，这张卡在怪兽区域存在的状态，场上的怪兽反转的场合或者表侧表示怪兽变成里侧守备表示的场合，以那之内的1只为对象才能发动（伤害步骤也能发动）。那只怪兽变成表侧攻击表示或里侧守备表示。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"用②效果改变表现形式"
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_CHANGE_POS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCondition(s.poscon2)
	e3:SetTarget(s.postg2)
	e3:SetOperation(s.posop2)
	c:RegisterEffect(e3)
end
s.toss_coin=true
-- ①效果的对象过滤函数：需位于怪兽区、由对方召唤/特殊召唤、可改变表示形式、可成为本效果对象，且非表侧攻击表示或可里侧盖放
function s.filter(c,e,tp)
	return c:IsCanChangePosition() and c:IsCanBeEffectTarget(e) and c:IsLocation(LOCATION_MZONE) and c:IsSummonPlayer(1-tp)
		and (not c:IsPosition(POS_FACEUP_ATTACK) or c:IsCanTurnSet())
end
-- ①效果的目标函数：选择满足条件的1只对方怪兽作为对象并登记表示形式变更与硬币操作信息（注意第41行存在LUA105多余参数缺陷）
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return eg:IsContains(chkc) and s.filter(chkc,e,tp) end
	-- 【缺陷/LUA105，真缺陷】Group.IsContains在ocgcore/libgroup.cpp中仅读取1个Card参数（check_param_count(L,2)含self），多传的tp会被Lua静默忽略，虽不报错但不符合API签名，应改为eg:IsContains(e:GetHandler())；另本行排除自身属于多余/偏保守写法（s.filter已限定IsSummonPlayer(1-tp)）
	if chk==0 then return eg:IsExists(s.filter,1,nil,e,tp) and not eg:IsContains(e:GetHandler(),tp) end
	local tc=eg:FilterSelect(tp,s.filter,1,1,nil,e,tp)
	-- 将玩家选择的1只怪兽设为本效果对象
	Duel.SetTargetCard(tc)
	-- 设置改变该对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,tc,1,0,0)
	-- 设置投掷1次硬币的操作信息
	Duel.SetOperationInfo(0,CATEGORY_COIN,nil,0,tp,1)
end
-- ①效果的处理函数：若对象仍在场且关联、可改变表示形式，则投1次硬币，表变表侧攻击表示、里变里侧守备表示
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) and tc:IsCanChangePosition() then
		-- 由控制者进行1次投掷硬币（正面1，反面0）
		local c1=Duel.TossCoin(tp,1)
		if c1==1 and not tc:IsPosition(POS_FACEUP_ATTACK) then
			-- 硬币正面且未处于表侧攻击表示时，将其变为表侧攻击表示
			Duel.ChangePosition(tc,POS_FACEUP_ATTACK)
		elseif c1==0 and not tc:IsPosition(POS_FACEDOWN_DEFENSE) then
			-- 硬币反面且未处于里侧守备表示时，将其变为里侧守备表示
			Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
		end
	end
end
-- ②效果的过滤函数：判定怪兽由里侧变表侧（反转）且非表侧攻击或可盖放，或由表侧变里侧
function s.cfilter(c)
	return c:IsPreviousPosition(POS_FACEDOWN) and c:IsFaceup() and (not c:IsPosition(POS_FACEUP_ATTACK) or c:IsCanTurnSet())
		or c:IsPreviousPosition(POS_FACEUP) and c:IsFacedown()
end
-- ②效果的发动条件函数：检查eg中是否存在满足s.cfilter的怪兽（注：s.cfilter仅定义1个参数，此处多传了tp）
function s.poscon2(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- ②效果的目标函数：筛选场上满足条件的1只怪兽设为对象并登记表示形式变更操作信息（缺陷：第67行LUA105多余参数、第69行Duel.Hint放在了FilterSelect之后导致选择时无提示、未检查IsCanChangePosition与IsCanBeEffectTarget）
function s.postg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and s.cfilter(chkc) and eg:IsContains(chkc) end
	-- 【缺陷/LUA105，真缺陷】Group.IsContains在ocgcore/libgroup.cpp中仅接受1个Card参数，多传的tp会被忽略，应删除多余tp改为eg:IsContains(e:GetHandler())；另s.cfilter只收1个参数而此处多传了e，且未检查对象能否成为对象/改变表示形式，若自身与其他怪兽同时变更表示形式，not eg:IsContains(e:GetHandler())还会阻止发动
	if chk==0 then return eg:Filter(Card.IsOnField,nil):IsExists(s.cfilter,1,nil,e) and not eg:IsContains(e:GetHandler(),tp) end
	local tc=eg:Filter(Card.IsOnField,nil):FilterSelect(tp,s.cfilter,1,1,nil)
	-- 设置改变表示形式的选择提示（缺陷：该行位于第68行FilterSelect之后，执行时为时已晚，应移至FilterSelect之前）
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 将玩家选择的1只怪兽设为本效果对象
	Duel.SetTargetCard(tc)
	-- 设置改变该对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,tc,1,0,0)
end
-- ②效果的处理函数：若对象仍与效果关联且为怪兽，则在表侧攻击表示与里侧守备表示间切换（表侧守备且可盖放时由玩家二选一，不可盖放时转表侧攻击）
function s.posop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsType(TYPE_MONSTER) then
		if tc:IsPosition(POS_FACEUP_ATTACK) then
			-- 对象当前为表侧攻击表示时，将其变为里侧守备表示
			Duel.ChangePosition(tc,POS_FACEDOWN_DEFENSE)
		elseif tc:IsPosition(POS_FACEDOWN_DEFENSE) then
			-- 对象当前为里侧守备表示时，将其变为表侧攻击表示
			Duel.ChangePosition(tc,POS_FACEUP_ATTACK)
		elseif tc:IsCanTurnSet() then
			-- 对象为表侧守备表示且可盖放时，让控制者在表侧攻击表示与里侧守备表示中选择
			local pos=Duel.SelectPosition(tp,tc,POS_FACEUP_ATTACK+POS_FACEDOWN_DEFENSE)
			-- 将对象变为玩家选择的表示形式
			Duel.ChangePosition(tc,pos)
		else
			-- 对象为表侧守备表示但不可盖放时，将其变为表侧攻击表示
			Duel.ChangePosition(tc,POS_FACEUP_ATTACK)
		end
	end
end
