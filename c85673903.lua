--オルターガイスト・フィジアラート
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：这张卡在手卡存在，「幻变骚灵」连接怪兽在自己场上连接召唤时，以那只怪兽以外的场上1只连接怪兽为对象才能发动。这张卡在作为成为对象的怪兽所连接区的自己场上特殊召唤。这个回合，作为对象的怪兽也当作「幻变骚灵」怪兽使用。
function c85673903.initial_effect(c)
	-- ①：这张卡在手卡存在，「幻变骚灵」连接怪兽在自己场上连接召唤时，以那只怪兽以外的场上1只连接怪兽为对象才能发动。这张卡在作为成为对象的怪兽所连接区的自己场上特殊召唤。这个回合，作为对象的怪兽也当作「幻变骚灵」怪兽使用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(85673903,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,85673903)
	e1:SetCondition(c85673903.spcon)
	e1:SetTarget(c85673903.sptg)
	e1:SetOperation(c85673903.spop)
	c:RegisterEffect(e1)
end
-- ①效果的触发条件过滤函数：检查是否为自己场上表侧表示、连接召唤登场的「幻变骚灵」（0x103）连接怪兽
function c85673903.cfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x103) and c:IsControler(tp) and c:IsType(TYPE_LINK) and c:IsSummonType(SUMMON_TYPE_LINK)
end
-- ①效果的发动条件函数：检查本次特殊召唤事件组 eg 中是否存在满足 s.cfilter 的怪兽
function c85673903.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c85673903.cfilter,1,nil,tp)
end
-- ①效果的对象过滤函数：检查是否为连接怪兽，且这张卡能否在以 tp 视角来看该连接怪兽所连接的主要怪兽区（mask 0x1f）内特殊召唤
function c85673903.tgfilter(c,e,tp)
	if not c:IsType(TYPE_LINK) then return false end
	local zone=bit.band(c:GetLinkedZone(tp),0x1f)
	return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,tp,zone)
end
-- ①效果的发动检测与取对象函数：排除 eg:GetFirst() 后检查双方场上是否存在满足 s.tgfilter 的连接怪兽及自己怪兽区空位
function c85673903.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c85673903.tgfilter(chkc,e,tp) and chkc~=eg:GetFirst() end
	-- 检查双方主要/额外怪兽区是否存在除 eg:GetFirst() 以外至少1只满足 s.tgfilter 的连接怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(c85673903.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,eg:GetFirst(),e,tp)
		-- 检查自己怪兽区是否至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 向自己玩家发送提示消息：请选择效果的对象
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从双方场上选择除 eg:GetFirst() 以外1只满足 s.tgfilter 的连接怪兽并设为连锁对象
	Duel.SelectTarget(tp,c85673903.tgfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,eg:GetFirst(),e,tp)
	-- 登记本次连锁的特殊召唤操作信息（目标为自身 e:GetHandler()）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若对象仍在场则计算其连接区并特召自身到该区域，随后赋予对象卡本回合视为「幻变骚灵」字段的效果
function c85673903.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的第1个对象连接怪兽
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local zone=bit.band(tc:GetLinkedZone(tp),0x1f)
	if c:IsRelateToEffect(e) and zone~=0 then
		-- 将自身从手卡特殊召唤到对象连接怪兽所连接的自己主要怪兽区（zone）
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP,zone)
	end
	-- 这个回合，作为对象的怪兽也当作「幻变骚灵」怪兽使用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(85673903,1))
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_ADD_SETCODE)
	e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	-- 【真实缺陷/YGO302】对 EFFECT_TYPE_SINGLE 效果 e1 调用了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE。根据 ocgcore effect.cpp 源码，缺少该标志时引擎不会检查 in_range，导致该范围限制永远不会生效。影响：虽然因配合了 RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END 而在大多数离场或里侧场合会被重置，但范围限制本身无效（若留在场上变为非怪兽区卡仍不会受此 range 约束）。正确写法：补上 EFFECT_FLAG_SINGLE_RANGE（或去掉多余的 SetRange）。
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(0x103)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc:RegisterEffect(e1)
end
