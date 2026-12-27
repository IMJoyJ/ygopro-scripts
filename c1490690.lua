--カノプスの守護者
-- 效果：
-- 这个卡名的②的效果1回合只能使用1次。
-- ①：对方把效果发动时才能发动（同一连锁上最多1次）。从自己的手卡·墓地把1只「荷鲁斯」怪兽特殊召唤。这个回合，自己不能把原本卡名和这个效果特殊召唤的怪兽相同的怪兽用「卡诺匹斯的守护者」的效果特殊召唤。
-- ②：这张卡从手卡·场上送去墓地的场合才能发动。这张卡在自己场上盖放。这个效果盖放的这张卡从场上离开的场合除外。
function c1490690.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	e0:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e0)
	-- ①：对方把效果发动时才能发动（同一连锁上最多1次）。从自己的手卡·墓地把1只「荷鲁斯」怪兽特殊召唤。这个回合，自己不能把原本卡名和这个效果特殊召唤的怪兽相同的怪兽用「卡诺匹斯的守护者」的效果特殊召唤。（缺陷：splimit 未对 se 判空，详见 id 17）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(1490690,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e1:SetCondition(c1490690.con)
	e1:SetTarget(c1490690.tg)
	e1:SetOperation(c1490690.op)
	c:RegisterEffect(e1)
	-- ②：这张卡从手卡·场上送去墓地的场合才能发动。这张卡在自己场上盖放。这个效果盖放的这张卡从场上离开的场合除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1490690,1))
	e2:SetCategory(CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,1490690)
	e2:SetCondition(c1490690.stcon)
	e2:SetTarget(c1490690.sttg)
	e2:SetOperation(c1490690.stop)
	c:RegisterEffect(e2)
end
-- e1 的发动条件：当前连锁由对方发动（rp==1-tp）
function c1490690.con(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- 特召过滤条件：「荷鲁斯」字段怪兽且能以表侧表示特殊召唤
function c1490690.filter(c,e,tp)
	return c:IsSetCard(0x19d) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- e1 的发动目标：检查自己主要怪兽区有空位且手卡或墓地存在可特召的「荷鲁斯」怪兽
function c1490690.tg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己场上是否有可用的主要怪兽区空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 发动时检查自己手卡或墓地是否存在可特召的「荷鲁斯」怪兽
		and Duel.IsExistingMatchingCard(c1490690.filter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 声明当前连锁将从手卡或墓地特殊召唤 1 只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- e1 的效果处理：从手卡或墓地选 1 只「荷鲁斯」怪兽特召，并施加本回合禁止再用「卡诺匹斯的守护者」的效果特召同名怪兽的誓约限制
function c1490690.op(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时若主要怪兽区没有空位则直接返回不处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 提示自己选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 结合王谷过滤，从手卡或墓地选择 1 只可特召的「荷鲁斯」怪兽
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c1490690.filter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp)
	if #g>0 then
		-- 将所选怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		-- 这个回合，自己不能把原本卡名和这个效果特殊召唤的怪兽相同的怪兽用「卡诺匹斯的守护者」的效果特殊召唤。（缺陷：splimit 回调未对 se 做判空保护，详见 id 17）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e1:SetTargetRange(1,0)
		e1:SetTarget(c1490690.splimit)
		e1:SetLabel(g:GetFirst():GetOriginalCodeRule())
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 向玩家 tp 注册持续到回合结束的特殊召唤限制效果 e1
		Duel.RegisterEffect(e1,tp)
	end
end
-- 特殊召唤限制回调：禁止玩家通过「卡诺匹斯的守护者」的效果特殊召唤原本卡名与已特召怪兽相同的怪兽（存在 se 为 nil 时的空引用报错缺陷，见 id 17）
function c1490690.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	-- 真实缺陷 [YGO389]：直接解引用第 7 参数 se 调用 se:GetHandler() 且缺少判空保护。在非效果特殊召唤（如通常/规则特召或 IsPlayerCanSpecialSummon* 校验路径）中 se 可能为 nil，会触发 Lua 运行时报错 attempt to index a nil value (local 'se')。应改为 return se and se:GetHandler():IsCode(1490690) and c:IsOriginalCodeRule(e:GetLabel()) 或先判断 if not se then return false end。
	local sc=se:GetHandler()
	return sc and sc:IsCode(1490690) and c:IsOriginalCodeRule(e:GetLabel())
end
-- e2 的发动条件：这张卡送去墓地前位于手卡或场上
function c1490690.stcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND+LOCATION_ONFIELD)
end
-- e2 的发动目标：检查这张卡能否盖放，并声明涉及离开墓地的操作信息
function c1490690.sttg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable() end
	-- 声明当前连锁将使墓地的这张卡离开墓地的操作信息（用于王谷检测）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
-- e2 的效果处理：将这张卡在自己场上盖放，并赋予其离场时除外的重定向效果
function c1490690.stop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断这张卡是否仍与效果关联且成功盖放到自己场上
	if c:IsRelateToEffect(e) and Duel.SSet(tp,c)~=0 then
		-- 这个效果盖放的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1)
	end
end
