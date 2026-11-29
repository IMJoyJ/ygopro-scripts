--創世方界超神ディヴァイン・アニマ・インフィニティ
local s,id,o=GetID()
-- 初始化卡片效果，登记「方界胤 毗贾姆」卡名列表、设定「方界」怪兽4只的融合召唤手续与苏生限制，并注册融合限定(e0)、按墓地「方界胤 毗贾姆」数量加攻(e1)、不受攻击力低于自身怪兽的发动效果影响(e2)、双方回合1次回收除外区「方界」卡并炸对方1卡(e3)以及因对方离场时从墓地特召最多3只「方界胤 毗贾姆」(e4)。
function s.initial_effect(c)
	-- 记录这张卡的卡名文本中记载了「方界胤 毗贾姆」(15610297)。
	aux.AddCodeList(c,15610297)
	-- 为这张卡添加融合召唤手续：需要4只满足s.ffilter条件（「方界」怪兽）的怪兽作为融合素材。
	aux.AddFusionProcFunRep(c,s.ffilter,4,true)
	c:EnableReviveLimit()
	-- 这张卡不用融合召唤不能特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤限制值为aux.fuslimit，限定只能通过融合召唤方式特殊召唤。
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	-- ①：这张卡的攻击力上升自己墓地的「方界胤 毗贾姆」数量×1500。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- ②：这张卡不受攻击力比这张卡低的怪兽发动的效果影响。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.immval)
	c:RegisterEffect(e2)
	-- ③：1回合1次，自己·对方回合才能发动。除外状态的自己的「方界」卡全部回到卡组，选对方场上1张卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_TODECK+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	-- ④：表侧表示的这张卡因对方从场上离开的场合才能发动。从自己墓地把最多3只「方界胤 毗贾姆」特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(s.spcon)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
-- 融合素材过滤函数：筛选「方界」融合素材怪兽。
function s.ffilter(c)
	return c:IsFusionSetCard(0xe3)
end
-- e1的攻击力计算函数：统计控制者墓地中「方界胤 毗贾姆」的数量并乘以1500。
function s.atkval(e,c)
	-- 获取控制者墓地中「方界胤 毗贾姆」(15610297)的数量，乘以1500后作为攻击力加成值返回。
	return Duel.GetMatchingGroupCount(Card.IsCode,c:GetControler(),LOCATION_GRAVE,0,nil,15610297)*1500
end
-- e2的效果免疫判断函数：判断已发动的怪兽效果，若发动该效果的怪兽攻击力（在场上与连锁关联则取当前攻击力，否则取原本攻击力）非负且低于这张卡的攻击力，则对其免疫。
function s.immval(e,te)
	if not te:IsActiveType(TYPE_MONSTER) or not te:IsActivated() then return false end
	local catk=e:GetHandler():GetAttack()
	local tc=te:GetHandler()
	local atk=tc:GetTextAttack()
	-- 获取当前正在处理的连锁总层数。
	local ct=Duel.GetCurrentChain()
	for ev=1,ct do
		-- 获取第ev层连锁所发动的效果对象。
		local ce=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_EFFECT)
		if ce==te then
			if tc:IsRelateToChain(ev) and not tc:IsFacedown() then
				atk=tc:GetAttack()
			end
		end
	end
	return atk>=0 and atk<catk
end
-- e3的回卡组过滤函数：筛选表侧表示且属于「方界」字段并能够返回卡组的卡。
function s.tdfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0xe3) and c:IsAbleToDeck()
end
-- e3的发动条件与操作信息设置函数：检查除外区有可回卡组的「方界」卡且对方场上有卡，并登记回卡组与破坏的操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查时，确认自己除外状态存在至少1张可返回卡组的「方界」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_REMOVED,0,1,nil)
		-- 同时确认对方场上存在至少1张卡。
		and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取自己除外状态中全部可返回卡组的「方界」卡组成卡片组rg。
	local rg=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_REMOVED,0,nil)
	-- 获取对方场上所有的卡组成卡片组dg。
	local dg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 设置当前连锁的操作信息：将破坏对方场上的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,1,0,0)
	-- 设置当前连锁的操作信息：将除外状态的rg中全部「方界」卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,rg,rg:GetCount(),0,LOCATION_REMOVED)
end
-- e3的效果处理函数：将除外状态的己方「方界」卡全部返回卡组洗切，若至少有1张实际回到卡组或额外卡组，则选对方场上1张卡破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己除外状态中所有符合条件的「方界」卡组成卡片组g。
	local g=Duel.GetMatchingGroup(s.tdfilter,tp,LOCATION_REMOVED,0,nil)
	-- 将卡片组g返回持有者卡组并洗切，检查实际操作数量是否不为0。
	if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0
		and g:IsExists(Card.IsLocation,1,nil,LOCATION_DECK+LOCATION_EXTRA) then
		-- 向自己发送“请选择要破坏的卡”的选择提示消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让自己在对方场上选择1张卡组成卡片组sg。
		local sg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
		if sg:GetCount()>0 then
			-- 为选中的卡sg显示被选中的动画提示。
			Duel.HintSelection(sg)
			-- 将选中的对方场上的1张卡以效果破坏。
			Duel.Destroy(sg,REASON_EFFECT)
		end
	end
end
-- e4的发动条件检查：确认这张卡原本在场上表侧表示且由自己控制，并因对方的原因离开场上。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp) and c:GetReasonPlayer()==1-tp
end
-- e4的特殊召唤过滤函数：筛选卡号为15610297（「方界胤 毗贾姆」）且能被该效果特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	return c:IsCode(15610297) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- e4的发动条件与操作信息设置函数：检查自己怪兽区有空位且墓地存在可特召的「方界胤 毗贾姆」，并登记特召操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查时，确认自己主要怪兽区域有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 同时确认自己墓地存在至少1只可特殊召唤的「方界胤 毗贾姆」。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置当前连锁的操作信息：将从自己墓地特殊召唤怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- e4的效果处理函数：根据自己怪兽区空位数（最多3个，受「青眼精灵龙」影响时上限为1），从自己墓地选「方界胤 毗贾姆」特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区域当前的可用空位数量ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	if ft>3 then ft=3 end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向自己发送“请选择要特殊召唤的卡”的选择提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1至ft只不受「王家长眠之谷」影响且可特殊召唤的「方界胤 毗贾姆」。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选出的「方界胤 毗贾姆」以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
