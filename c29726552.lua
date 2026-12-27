--粘糸壊獣クモグス
-- 效果：
-- ①：这张卡可以把对方场上1只怪兽解放，从手卡往对方场上攻击表示特殊召唤。
-- ②：对方场上有「坏兽」怪兽存在的场合，这张卡可以从手卡攻击表示特殊召唤。
-- ③：「坏兽」怪兽在自己场上只能有1只表侧表示存在。
-- ④：对方对怪兽的召唤·特殊召唤成功时，把自己·对方场上2个坏兽指示物取除才能发动。直到下个回合的结束时，那些怪兽不能攻击，效果无效化。
function c29726552.initial_effect(c)
	-- ③：「坏兽」怪兽在自己场上只能有1只表侧表示存在。
	c:SetUniqueOnField(1,0,aux.FilterBoolFunction(Card.IsSetCard,0xd3),LOCATION_MZONE)
	-- ①：这张卡可以把对方场上1只怪兽解放，从手卡往对方场上攻击表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_HAND)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e1:SetTargetRange(POS_FACEUP_ATTACK,1)
	e1:SetCondition(c29726552.spcon)
	e1:SetTarget(c29726552.sptg)
	e1:SetOperation(c29726552.spop)
	c:RegisterEffect(e1)
	-- ②：对方场上有「坏兽」怪兽存在的场合，这张卡可以从手卡攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SPSUMMON_PROC)
	e2:SetRange(LOCATION_HAND)
	e2:SetProperty(EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SPSUM_PARAM)
	e2:SetTargetRange(POS_FACEUP_ATTACK,0)
	e2:SetCondition(c29726552.spcon2)
	c:RegisterEffect(e2)
	-- ④：对方对怪兽的召唤·特殊召唤成功时，把自己·对方场上2个坏兽指示物取除才能发动。直到下个回合的结束时，那些怪兽不能攻击，效果无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(c29726552.cost)
	e3:SetTarget(c29726552.target)
	e3:SetOperation(c29726552.operation)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e4)
end
c29726552.mentioned_counter={
	[0x37]=true,
}
-- 定义①效果的解放过滤函数：筛选可作为特殊召唤代价解放且解放后对方怪兽区有空位的怪兽。
function c29726552.spfilter(c,tp)
	-- 检查怪兽能否因特殊召唤原因解放，且解放该怪兽后对方场上至少有1个可用的怪兽区。
	return c:IsReleasable(REASON_SPSUMMON) and Duel.GetMZoneCount(1-tp,c,tp)>0
end
-- 定义①效果的特殊召唤条件函数：检查手卡的这张卡能否解放对方怪兽特召到对方场上。
function c29726552.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查对方怪兽区是否存在至少1只满足解放且腾出空位条件的怪兽。
	return Duel.IsExistingMatchingCard(c29726552.spfilter,tp,0,LOCATION_MZONE,1,nil,tp)
end
-- 定义①效果的特殊召唤选择目标函数：让玩家选择要解放的对方怪兽并记录到效果标签对象中。
function c29726552.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取对方怪兽区所有满足解放条件的怪兽卡片组。
	local g=Duel.GetMatchingGroup(c29726552.spfilter,tp,0,LOCATION_MZONE,nil,tp)
	-- 向发动方提示“请选择要解放的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local tc=g:SelectUnselect(nil,tp,false,true,1,1)
	if tc then
		e:SetLabelObject(tc)
		return true
	else return false end
end
-- 定义①效果的特殊召唤处理函数：将先前选择的对方怪兽解放。
function c29726552.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因解放所记录的对方怪兽。
	Duel.Release(g,REASON_SPSUMMON)
end
-- 定义②效果的过滤函数：筛选表侧表示的「坏兽」怪兽。
function c29726552.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xd3)
end
-- 定义②效果的特殊召唤条件函数：检查自己怪兽区有空位且对方场上有表侧表示的「坏兽」怪兽。
function c29726552.spcon2(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查自己场上至少有1个可用的怪兽区。
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且对方场上存在至少1只表侧表示的「坏兽」怪兽。
		and Duel.IsExistingMatchingCard(c29726552.cfilter,tp,0,LOCATION_MZONE,1,nil)
end
-- 定义④效果的过滤函数：筛选由指定玩家召唤·特殊召唤且处于表侧表示的怪兽。
function c29726552.filter(c,tp)
	return c:IsSummonPlayer(tp) and c:IsFaceup()
end
-- 定义④效果的发动代价函数：检查并取除自己·对方场上共2个坏兽指示物。
function c29726552.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查是否能以代价原因从双方场上取除2个坏兽指示物（0x37）。
	if chk==0 then return Duel.IsCanRemoveCounter(tp,1,1,0x37,2,REASON_COST) end
	-- 从双方场上以代价原因取除2个坏兽指示物（0x37）。
	Duel.RemoveCounter(tp,1,1,0x37,2,REASON_COST)
end
-- 定义④效果的目标函数：确认事件组中存在对方召唤·特召的表侧怪兽且不含自身，并将其设为连锁对象。
function c29726552.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c29726552.filter,1,nil,1-tp) and not eg:IsContains(e:GetHandler()) end
	local g=eg:Filter(c29726552.filter,nil,1-tp)
	-- 将筛选出的对方召唤·特召怪兽设置为当前连锁的对象卡片组（广义对象）。
	Duel.SetTargetCard(g)
end
-- 定义④效果的处理函数：对仍与效果保持联系的对象怪兽施加直到下个回合结束时的不能攻击与效果无效化效果。
function c29726552.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 从当前连锁对象中过滤出仍与本效果保持联系的怪兽。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	local tc=g:GetFirst()
	while tc do
		-- 直到下个回合的结束时，那些怪兽不能攻击
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e1)
		-- 直到下个回合的结束时，那些怪兽效果无效化（注册EFFECT_DISABLE）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e2)
		-- 直到下个回合的结束时，那些怪兽效果无效化（注册EFFECT_DISABLE_EFFECT，但缺少SetValue(RESET_TURN_SET)缺陷见本行诊断）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		-- [确认真缺陷 / YGO307] e3(EFFECT_DISABLE_EFFECT) 缺少 SetValue(RESET_TURN_SET)。据 ocgcore processor.cpp:2067，怪兽在受此效果影响时发动效果所派生的 EFFECT_DISABLE_CHAIN 的 reset_flag 为 RESET_EVENT | deffect->get_value()；缺少 SetValue(RESET_TURN_SET) 会使 get_value() 为 0，导致怪兽变为里侧表示时已派生的连锁无效状态无法随盖覆重置。正确写法应补 e3:SetValue(RESET_TURN_SET)。
		e3:SetCode(EFFECT_DISABLE_EFFECT)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,2)
		tc:RegisterEffect(e3)
		tc=g:GetNext()
	end
end
