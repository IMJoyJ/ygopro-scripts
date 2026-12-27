--夢見るネムレリア
-- 效果：
-- ←8 【灵摆】 8→
-- ①：1回合1次，自己主要阶段才能发动。从自己的卡组·墓地选1张「妮穆蕾莉娅」永续魔法卡在自己场上表侧表示放置，这张卡表侧表示加入额外卡组。这个效果发动的回合，自己不能把「梦见之妮穆蕾莉娅」特殊召唤。
-- 【怪兽效果】
-- 这张卡不能通常召唤。这张卡在额外卡组表侧表示存在，自己的额外卡组只有「梦见之妮穆蕾莉娅」存在的场合才能特殊召唤。自己对「梦见之妮穆蕾莉娅」1回合只能有1次特殊召唤。
-- ①：这张卡特殊召唤成功的场合才能发动。里侧表示除外的自己的卡每有3张，选对方的场上·墓地最多1张卡里侧表示除外。那之后，选这个效果除外的卡数量的里侧表示除外的自己的卡回到卡组。
function c70155677.initial_effect(c)
	c:EnableReviveLimit()
	c:SetSPSummonOnce(70155677)
	-- 为梦见之妮穆蕾莉娅添加灵摆怪兽属性（开启灵摆召唤与作为灵摆卡发动）。
	aux.EnablePendulumAttribute(c)
	-- 这张卡不能通常召唤。这张卡在额外卡组表侧表示存在，自己的额外卡组只有「梦见之妮穆蕾莉娅」存在的场合才能特殊召唤。（通过空的EFFECT_SPSUMMON_CONDITION禁用常规特殊召唤方式，强制走e1手续）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	c:RegisterEffect(e0)
	-- 这张卡在额外卡组表侧表示存在，自己的额外卡组只有「梦见之妮穆蕾莉娅」存在的场合才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetRange(LOCATION_EXTRA)
	e1:SetCondition(c70155677.sprcon)
	c:RegisterEffect(e1)
	-- 【灵摆】①：1回合1次，自己主要阶段才能发动。从自己的卡组·墓地选1张「妮穆蕾莉娅」永续魔法卡在自己场上表侧表示放置，这张卡表侧表示加入额外卡组。这个效果发动的回合，自己不能把「梦见之妮穆蕾莉娅」特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_PZONE)
	e2:SetCountLimit(1)
	e2:SetCost(c70155677.mvcost)
	e2:SetTarget(c70155677.mvtg)
	e2:SetOperation(c70155677.mvop)
	c:RegisterEffect(e2)
	-- 注册自定义活动计数器，用于记录本回合是否已经特殊召唤过「梦见之妮穆蕾莉娅」，供灵摆效果e2的誓约代价检查使用。
	Duel.AddCustomActivityCounter(70155677,ACTIVITY_SPSUMMON,c70155677.counterfilter)
	-- 【怪兽效果】①：这张卡特殊召唤成功的场合才能发动。里侧表示除外的自己的卡每有3张，选对方的场上·墓地最多1张卡里侧表示除外。那之后，选这个效果除外的卡数量的里侧表示除外的自己的卡回到卡组。（注：e3的SetCategory漏写CATEGORY_TODECK，见id 45诊断）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetTarget(c70155677.drmtg)
	e3:SetOperation(c70155677.drmop)
	c:RegisterEffect(e3)
end
-- 定义e1特殊召唤手续的条件函数sprcon：检查这张卡在额外卡组表侧表示存在、自己额外卡组只有「梦见之妮穆蕾莉娅」且存在可用额外特殊召唤格子。
function c70155677.sprcon(e,c)
	if c==nil then return true end
	if c:IsFacedown() then return false end
	local tp=c:GetControler()
	-- 获取自己额外卡组的全部卡片组exg。
	local exg=Duel.GetFieldGroup(tp,LOCATION_EXTRA,0)
	-- 统计exg中表侧表示且卡名为「梦见之妮穆蕾莉娅」的卡片数量ct。
	local ct=exg:FilterCount(aux.AND(Card.IsFaceup,Card.IsCode),nil,70155677)
	-- 判断额外卡组非空、全部卡片均为表侧表示的「梦见之妮穆蕾莉娅」，且存在可从额外卡组特殊召唤这张卡的怪兽区空位。
	return #exg>0 and #exg==ct and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 定义活动计数器过滤函数counterfilter：仅当特殊召唤的卡不是「梦见之妮穆蕾莉娅」时返回true（即特殊召唤同名卡时计数增加）。
function c70155677.counterfilter(c)
	return not c:IsCode(70155677)
end
-- 定义灵摆效果e2的代价函数mvcost：要求本回合未特殊召唤过「梦见之妮穆蕾莉娅」，并施加回合结束前不能特殊召唤「梦见之妮穆蕾莉娅」的誓约限制。
function c70155677.mvcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价合法性检查：确认自己本回合对「梦见之妮穆蕾莉娅」的特殊召唤活动计数为0。
	if chk==0 then return Duel.GetCustomActivityCount(70155677,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己不能把「梦见之妮穆蕾莉娅」特殊召唤。（对玩家注册本回合生效的特殊召唤限制誓约效果）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c70155677.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己注册不能特殊召唤「梦见之妮穆蕾莉娅」的誓约效果e1。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制的过滤函数splimit：禁止特殊召唤卡名为「梦见之妮穆蕾莉娅」的怪兽。
function c70155677.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsCode(70155677)
end
-- 定义放置过滤函数mvfilter：筛选未被禁止、属于「妮穆蕾莉娅」字段、卡片类型为永续魔法且满足场上唯一性检查的卡。
function c70155677.mvfilter(c,tp)
	return not c:IsForbidden() and c:IsSetCard(0x191) and c:GetType()==TYPE_CONTINUOUS+TYPE_SPELL and c:CheckUniqueOnField(tp)
end
-- 定义灵摆效果e2的目标检查函数mvtg：确认自己魔陷区有空位且卡组或墓地存在满足mvfilter条件的卡。
function c70155677.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己的魔法与陷阱区域至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认自己的卡组或墓地中存在至少1张可放置到场上的「妮穆蕾莉娅」永续魔法卡。
		and Duel.IsExistingMatchingCard(c70155677.mvfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,tp) end
end
-- 定义灵摆效果e2的处理函数mvop：从卡组或墓地选1张「妮穆蕾莉娅」永续魔法卡在自己场上表侧表示放置，若成功且本卡仍与效果关联则表侧加入额外卡组。
function c70155677.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取卡组与墓地中所有满足mvfilter且不受王家长眠之谷限制的「妮穆蕾莉娅」永续魔法卡。
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c70155677.mvfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,nil,tp)
	-- 若已无符合条件的卡或自己魔陷区没有空位则终止处理。
	if #g==0 or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 向自己发送选择提示：请选择要放置到场上的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
	local tc=g:Select(tp,1,1,nil):GetFirst()
	-- 将所选永续魔法卡表侧表示放置到自己的魔陷区并立即适用其效果，同时检查本卡是否仍与效果有联系。
	if Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true) and c:IsRelateToEffect(e) then
		-- 将灵摆区的这张卡以效果表侧表示加入持有者的额外卡组。
		Duel.SendtoExtraP(c,nil,REASON_EFFECT)
	end
end
-- 定义怪兽效果e3的目标检查与操作信息设置函数drmtg：检查里侧除外数量满足每3张换1张且对方有可里侧除外的卡、自己有可回卡组的里侧除外卡，并登记除外与回卡组的操作信息。
function c70155677.drmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己所有里侧表示除外的卡片组g。
	local g=Duel.GetMatchingGroup(Card.IsFacedown,tp,LOCATION_REMOVED,0,nil)
	local tg=g:Filter(Card.IsAbleToDeck,nil)
	-- 获取对方场上与墓地中所有可被里侧表示除外的卡片组rg。
	local rg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil,tp,POS_FACEDOWN)
	local ct=math.floor(#g/3)
	if chk==0 then return ct>0 and #tg>0 and #rg>0 end
	-- 设置连锁操作信息：声明本次效果将除外对方的卡片rg（至少1张）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,rg,1,0,0)
	-- 设置连锁操作信息：声明本次效果将把自己的里侧除外卡片tg返回卡组（至少1张）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,tg,1,0,0)
end
-- 定义实际除外校验过滤函数rmdfilter：筛选确实位于除外区且未因重定向原因离开的卡片。
function c70155677.rmdfilter(c)
	return c:IsLocation(LOCATION_REMOVED) and not c:IsReason(REASON_REDIRECT)
end
-- 定义回卡组过滤函数tdfilter：筛选里侧表示且可以返回卡组的卡片。
function c70155677.tdfilter(c)
	return c:IsFacedown() and c:IsAbleToDeck()
end
-- 定义怪兽效果e3的处理函数drmop：按里侧除外数每3张最多选1张将对方场上·墓地的卡里侧除外，再按实际除外成功的数量选自己里侧除外的卡洗回卡组。
function c70155677.drmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时重新获取自己所有里侧表示除外的卡片组g。
	local g=Duel.GetMatchingGroup(Card.IsFacedown,tp,LOCATION_REMOVED,0,nil)
	local tg=g:Filter(Card.IsAbleToDeck,nil)
	-- 处理时重新获取对方场上与墓地中可被里侧除外且不受王家长眠之谷限制的卡片组rg。
	local rg=Duel.GetMatchingGroup(aux.NecroValleyFilter(Card.IsAbleToRemove),tp,0,LOCATION_ONFIELD+LOCATION_GRAVE,nil,tp,POS_FACEDOWN)
	local ct=math.floor(#g/3)
	if ct==0 or #tg==0 or #rg==0 then return end
	if ct>#tg then ct=#tg end
	-- 向自己发送选择提示：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local mg=rg:Select(tp,1,ct,nil)
	-- 向双方高亮显示所选要除外的对象卡mg（不取对象效果的视觉提示）。
	Duel.HintSelection(mg)
	-- 将选中的对方卡片组mg以效果里侧表示除外。
	Duel.Remove(mg,POS_FACEDOWN,REASON_EFFECT)
	-- 筛选本次操作实际进入除外区（且未被重定向）的卡片组og，用于确定后续回卡组数量。
	local og=Duel.GetOperatedGroup():Filter(c70155677.rmdfilter,nil)
	if #og==0 then return end
	-- 向自己发送选择提示：请选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 从自己里侧表示除外的卡中选择与实际除外数量#og相同的可回卡组卡片组tg1。
	local tg1=Duel.SelectMatchingCard(tp,c70155677.tdfilter,tp,LOCATION_REMOVED,0,#og,#og,nil)
	-- 中断效果处理，将之前的除外与之后的回卡组视为非同时进行（符合“那之后”文本）。
	Duel.BreakEffect()
	-- 向双方高亮显示所选要返回卡组的里侧除外卡片组tg1。
	Duel.HintSelection(tg1)
	-- 【真实脚本缺陷 / YGO402】将所选的自己里侧表示除外的卡片组tg1洗回持有者卡组。但注册e3时第34行仅设置了e3:SetCategory(CATEGORY_REMOVE)，漏写了CATEGORY_TODECK，与drmtg中发动条件要求#tg>0及明确调用SetOperationInfo(0,CATEGORY_TODECK,tg,1,0,0)以及卡文必发“那之后……回到卡组”不一致。影响：依赖IsHasCategory(CATEGORY_TODECK)的规则判定、反制检测或AI提示无法识别该效果包含回卡组处理。正确思路：将第34行改为e3:SetCategory(CATEGORY_REMOVE+CATEGORY_TODECK)。
	Duel.SendtoDeck(tg1,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
