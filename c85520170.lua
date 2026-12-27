--くず鉄の神像
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己的墓地·除外状态的1只7·8星的龙族同调怪兽为对象才能发动。那只怪兽特殊召唤。这个效果特殊召唤的怪兽在结束阶段回到额外卡组。发动后这张卡不送去墓地，直接盖放。
-- ②：盖放的这张卡被对方的效果破坏的场合才能发动。从额外卡组把1只「红龙」特殊召唤。
local s,id,o=GetID()
-- 注册卡片「废铁神像」的效果：标记卡名记述「红龙」，注册①苏生/归还并盖放自身、②被对方效果破坏时特召「红龙」两个效果。
function s.initial_effect(c)
	-- 记录这张卡的效果文本上记载了「红龙」（63436931）的卡名。
	aux.AddCodeList(c,63436931)
	-- ①：以自己的墓地·除外状态的1只7·8星的龙族同调怪兽为对象才能发动。那只怪兽特殊召唤。发动后这张卡不送去墓地，直接盖放。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_SSET)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：盖放的这张卡被对方的效果破坏的场合才能发动。从额外卡组把1只「红龙」特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果对象过滤条件：7或8星、龙族、同调、表侧除外或墓地状态（IsFaceupEx）且可被特殊召唤的怪兽。
function s.filter(c,e,tp)
	return c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO) and c:IsLevel(7,8)
		and c:IsFaceupEx() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义①效果的取对象检查与对象转移校验（chkc 分支）。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【防御性瑕疵 / YGO304】对象转移校验 if chkc then 仅检查了位置（LOCATION_GRAVE+LOCATION_REMOVED）和 s.filter，漏写了单侧控制者限定 chkc:IsControler(tp)，与下方仅限己方的 Duel.IsExistingTarget(...,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,...) 不一致。当前 OCG 暂无能把非场上取对象目标转移到对方墓地·除外区的卡，故暂不触发实战 bug，但规范上建议补上 chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_GRAVE+LOCATION_REMOVED) and s.filter(chkc,e,tp) end
	-- 检查自己怪兽区域是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地·除外区是否存在至少1只满足 s.filter 条件且可作为对象的怪兽。
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp) end
	-- 向控制者发送选择要特殊召唤的卡的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从自己墓地·除外区选择1只满足 s.filter 条件的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 登记将该对象怪兽特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果处理：若对象有效且不受王家长眠之谷限制，则特殊召唤之并注册结束阶段返回额外卡组的延迟效果；随后若自身仍在场且可盖放，则中断效果后不送墓直接重新盖放。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取①效果指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	local fid=e:GetHandler():GetFieldID()
	-- 确认对象怪兽仍与当前效果有联系，且未被王家长眠之谷等效果限制离开墓地。
	if tc:IsRelateToEffect(e) and aux.NecroValleyFilter()(tc) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 这个效果特殊召唤的怪兽在结束阶段回到额外卡组。发动后这张卡不送去墓地，直接盖放。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetLabel(fid)
		e1:SetLabelObject(tc)
		e1:SetCondition(s.tdcon)
		e1:SetOperation(s.tdop)
		-- 向己方注册在结束阶段将这次特殊召唤的怪兽返回额外卡组的延迟触发效果。
		Duel.RegisterEffect(e1,tp)
	end
	if c:IsRelateToEffect(e) and c:IsCanTurnSet() then
		-- 中断当前效果处理，使随后的重新盖放与前面的特殊召唤视为不同时处理。
		Duel.BreakEffect()
		c:CancelToGrave()
		-- 将这张卡变为里侧表示（盖放）。
		Duel.ChangePosition(c,POS_FACEDOWN)
		-- 手动触发这张卡被盖放（EVENT_SSET）的相关事件。
		Duel.RaiseEvent(c,EVENT_SSET,e,REASON_EFFECT,tp,tp,0)
	end
end
-- 结束阶段返回额外卡组效果的条件函数：检查标记标签是否仍与注册时的 field ID 一致，不一致则重置并注销该效果。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(id)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段返回额外卡组效果的处理函数：将绑定的怪兽返回额外卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 将这次特殊召唤的怪兽返回持有者的额外卡组（洗切）。
	Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
-- ②效果的发动条件：原因玩家为对方、此前由自己控制、处于里侧表示、位于场上且因效果被破坏。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return rp==1-tp and c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEDOWN)
		and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_EFFECT)
end
-- ②效果特召过滤条件：卡号为「红龙」（63436931）、可被特殊召唤且额外卡组怪兽有可用落位。
function s.spfilter(c,e,tp)
	return c:IsCode(63436931) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己场上是否存在能让「红龙」从额外卡组特殊召唤的可用格子。
		and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 定义②效果的发动检查：检查额外卡组是否存在满足 spfilter 的「红龙」并登记操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己额外卡组是否存在至少1只满足 spfilter 条件的「红龙」。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 登记从自己额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ②效果处理：从自己额外卡组取得满足条件的「红龙」并将其表侧特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 从自己额外卡组获取第1只满足 spfilter 条件的「红龙」。
	local tg=Duel.GetFirstMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp)
	if tg then
		-- 将取得的「红龙」以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP)
	end
end
