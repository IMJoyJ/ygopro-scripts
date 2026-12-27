--一斉蜂起
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是昆虫族怪兽不能从额外卡组特殊召唤。
-- ①：以最多有对方场上的怪兽数量的自己墓地的4星以下的「蜂军」怪兽为对象才能发动。那些怪兽特殊召唤。
function c52838896.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是昆虫族怪兽不能从额外卡组特殊召唤。①：以最多有对方场上的怪兽数量的自己墓地的4星以下的「蜂军」怪兽为对象才能发动。那些怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,52838896+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c52838896.spcost)
	e1:SetTarget(c52838896.sptg)
	e1:SetOperation(c52838896.spop)
	c:RegisterEffect(e1)
	-- 注册自定义活动计数器52838896，监听特殊召唤事件（ACTIVITY_SPSUMMON），记录本回合是否从额外卡组特殊召唤过非昆虫族怪兽。（诊断说明[YGO346]：c52838896.counterfilter的正向特征过滤c:IsRace(RACE_INSECT)未校验c:IsFaceup()；按OCG裁定里侧特召怪兽不具备公开种族信息，防御性写法建议补充c:IsFaceup()判定，避免极少数里侧从额外特召场合的种族判定偏差）。
	Duel.AddCustomActivityCounter(52838896,ACTIVITY_SPSUMMON,c52838896.counterfilter)
end
-- 自定义计数器过滤函数：返回true表示本次特殊召唤符合限制（不是从额外卡组特殊召唤，或是昆虫族怪兽）；返回false则计入违规次数。（注[YGO346]：未加c:IsFaceup()，若从额外卡组里侧特召昆虫族时按里侧无公开种族裁定存在差异）。
function c52838896.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsRace(RACE_INSECT)
end
-- 发动代价与誓约限制函数：检查本回合尚未从额外卡组特殊召唤过非昆虫族怪兽，并在发动时注册本回合结束前禁止从额外卡组特殊召唤非昆虫族怪兽的誓约效果。
function c52838896.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- chk==0时检查本回合自定义活动计数器52838896（特殊召唤）的违规次数是否为0，确认此前未从额外卡组特召过非昆虫族怪兽。
	if chk==0 then return Duel.GetCustomActivityCount(52838896,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是昆虫族怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c52838896.splimit)
	-- 将该玩家效果类型的誓约限制效果注册给玩家tp（本回合结束前生效）。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的过滤函数：禁止从额外卡组特殊召唤种族不是昆虫族的怪兽。
function c52838896.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsRace(RACE_INSECT)
end
-- ①效果的对象过滤函数：判定卡片为4星以下、「蜂军」字段怪兽，且能被当前效果特殊召唤。
function c52838896.filter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsSetCard(0x12f) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的对象检查与选择函数：包含chkc转移校验、chk==0检查（自己有空位、对方场上有怪兽、墓地有符合条件的目标），并受「青眼精灵龙」等禁止同时特召2只以上的效果约束选择1至min(空位数,对方怪兽数)只目标。
function c52838896.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c52838896.filter(chkc,e,tp) end
	-- 获取自己主要怪兽区当前可用的空位数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 获取对方主要怪兽区当前存在的怪兽数量。
	local ct=Duel.GetFieldGroupCount(tp,0,LOCATION_MZONE)
	-- chk==0时确认自己怪兽区有空位、对方场上有怪兽，且自己墓地至少存在1只可特殊召唤的4星以下「蜂军」怪兽。
	if chk==0 then return ft>0 and ct>0 and Duel.IsExistingTarget(c52838896.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	ct=math.min(ft,ct)
	-- 向自己发送选择提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从自己墓地选择1至ct只满足条件的4星以下「蜂军」怪兽并设为连锁对象。
	local g=Duel.SelectTarget(tp,c52838896.filter,tp,LOCATION_GRAVE,0,1,ct,nil,e,tp)
	-- 设置操作信息：预计将选中的对象怪兽g（数量为g:GetCount()）特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- ①效果的处理函数：检查自己怪兽区空位后筛出仍与效果关联的对象怪兽；若受「青眼精灵龙」影响且待特召数量大于1则无法处理（因属同时特殊召唤）；若待特召数量超过当前空位则由自己从中选出空位数量只，最后同时表侧表示特殊召唤。
function c52838896.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取自己主要怪兽区当前可用的空位数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 获取当前连锁发动时指定的所有对象卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local sg=g:Filter(Card.IsRelateToEffect,nil,e)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if sg:GetCount()>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	if sg:GetCount()>ft then
		-- 向自己发送选择提示信息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		sg=sg:Select(tp,ft,ft,nil)
	end
	-- 将最终确定的一组「蜂军」怪兽同时表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
