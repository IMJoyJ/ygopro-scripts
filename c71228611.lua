--ユーカリ・モール
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤的场合才能发动。从卡组把1只4星以下的兽族怪兽里侧守备表示特殊召唤。这张卡是攻击表示的场合，再让这张卡变成守备表示。
-- ②：这张卡被破坏的场合才能发动。从卡组把1只「树熊」怪兽特殊召唤，直到下个回合的结束时以下效果适用。
-- ●效果怪兽以外的自己场上的兽族怪兽的攻击力上升自身的原本守备力数值。
local s,id,o=GetID()
-- 初始化卡片「桉树鼹鼠」，注册①召唤/特殊召唤成功时（e1及克隆e2）从卡组里侧守备特召并转守备，以及②被破坏时（e3）特召「树熊」怪兽并赋予全局加攻效果
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合才能发动。从卡组把1只4星以下的兽族怪兽里侧守备表示特殊召唤。这张卡是攻击表示的场合，再让这张卡变成守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡被破坏的场合才能发动。从卡组把1只「树熊」怪兽特殊召唤，直到下个回合的结束时以下效果适用。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤「树熊」怪兽"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,id+o)
	e3:SetTarget(s.sptg2)
	e3:SetOperation(s.spop2)
	c:RegisterEffect(e3)
end
-- 定义①效果特召过滤函数spfilter：筛选4星以下的兽族怪兽且能以里侧守备表示特殊召唤
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_BEAST) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 定义①效果target函数：检查己方怪兽区有空位且卡组存在符合spfilter条件的怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查（chk==0）：确认自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续检查自己卡组是否存在至少1只满足spfilter条件的怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记连锁操作信息：预计从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义①效果operation函数：从卡组选1只4星以下兽族怪兽里侧守备特殊召唤，若自身仍与连锁有联系且为攻击表示，再将其变为表侧守备表示（注：第46行缺失Duel.ConfirmCards向对手公开确认）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次确认自己怪兽区仍有空位，否则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组中选择1只满足spfilter条件的兽族怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	-- 【缺陷/YGO350】以里侧守备表示特殊召唤选中的卡组怪兽到己方场上，但未调用Duel.ConfirmCards(1-tp,g)向对方公开确认；因卡组属非公开区域且特召有「4星以下兽族」条件限制，规则上必须公开确认以验证召唤合法性
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)~=0
		and c:IsRelateToChain() and c:IsPosition(POS_FACEUP_ATTACK) then
		-- 中断当前效果处理，使特召与随后自身变为守备表示视为不同时处理
		Duel.BreakEffect()
		-- 将这张卡变为表侧守备表示
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
-- 定义②效果特召过滤函数spfilter2：筛选属于「树熊」（0x1d6）字段且能被特殊召唤的怪兽
function s.spfilter2(c,e,tp)
	return c:IsSetCard(0x1d6) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果target函数：检查己方怪兽区有空位且卡组存在符合spfilter2条件的「树熊」怪兽
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查（chk==0）：确认自己怪兽区至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 继续检查自己卡组是否存在至少1只满足spfilter2条件的「树熊」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter2,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 登记连锁操作信息：预计从自己卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 定义②效果operation函数：从卡组特殊召唤1只「树熊」怪兽，成功则在自己场上施加直到下个回合结束时的兽族非效果怪兽加攻效果
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时再次确认自己怪兽区仍有空位，否则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己卡组中选择1只满足spfilter2条件的「树熊」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter2,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	-- 若成功选中并以表侧表示特殊召唤该「树熊」怪兽，则继续施加后续全局效果
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- ●效果怪兽以外的自己场上的兽族怪兽的攻击力上升自身的原本守备力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,2))  --"「桉树鼹鼠」效果适用中"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【缺陷/YGO335】全局效果e1（经Duel.RegisterEffect注册）仅设置了EFFECT_FLAG_CLIENT_HINT而缺少EFFECT_FLAG_PLAYER_TARGET；经核查ocgcore源码field.cpp:1231，注册全局效果时必须同时具备这两个标志才会发出MSG_PLAYER_HINT，因此客户端永不显示「桉树鼹鼠」效果适用中提示；修复思路：不可直接给EFFECT_UPDATE_ATTACK叠加EFFECT_FLAG_PLAYER_TARGET（会改变TargetRange语义），应另外注册一个带EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_CLIENT_HINT与SetTargetRange(1,0)的专用提示效果
		e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
		e1:SetTargetRange(LOCATION_MZONE,0)
		e1:SetTarget(s.atktg)
		e1:SetValue(s.atkval)
		e1:SetReset(RESET_PHASE+PHASE_END,2)
		-- 将全局效果e1注册到玩家tp的场地效果中
		Duel.RegisterEffect(e1,tp)
	end
end
-- 定义atktg函数：限定适用对象为不是效果怪兽的兽族怪兽
function s.atktg(e,c)
	return not c:IsType(TYPE_EFFECT) and c:IsRace(RACE_BEAST)
end
-- 定义atkval函数：返回目标怪兽自身的原本守备力数值作为攻击力上升值
function s.atkval(e,c)
	return c:GetBaseDefense()
end
