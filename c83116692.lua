--死眼の伝霊－プシュコポンポス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤成功的场合发动。对方墓地的以下的卡之内数量较多方的效果适用。
-- ●怪兽卡：这张卡除外，对方从自身墓地选1只怪兽除外。
-- ●魔法·陷阱卡：这张卡送去墓地，对方选自身场上1只怪兽送去墓地。
-- ②：这张卡被除外的场合，下个回合的结束阶段才能发动。除外的这张卡特殊召唤。
function c83116692.initial_effect(c)
	-- ①：这张卡特殊召唤成功的场合发动。对方墓地的以下的卡之内数量较多方的效果适用。●怪兽卡：这张卡除外，对方从自身墓地选1只怪兽除外。●魔法·陷阱卡：这张卡送去墓地，对方选自身场上1只怪兽送去墓地。（注：e1漏写了CATEGORY_TOGRAVE，详见id 14诊断说明）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(83116692,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,83116692)
	e1:SetTarget(c83116692.rmtg)
	e1:SetOperation(c83116692.rmop)
	c:RegisterEffect(e1)
	-- ②：这张卡被除外的场合，下个回合的结束阶段才能发动。除外的这张卡特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(83116692,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetRange(LOCATION_REMOVED)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetCountLimit(1,83116693)
	e3:SetCondition(c83116692.spcon)
	e3:SetTarget(c83116692.sptg)
	e3:SetOperation(c83116692.spop)
	c:RegisterEffect(e3)
	-- 注册被除外时触发的不入连锁永续效果e4，用于在自身被除外时登记持续至下回合结束阶段的标记，以支持②效果的发动条件判断。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetCode(EVENT_REMOVE)
	e4:SetOperation(c83116692.regop)
	c:RegisterEffect(e4)
end
-- 定义过滤函数rmfilter：筛选属于怪兽卡且可以被除外的卡片。
function c83116692.rmfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- 定义过滤函数tgfilter：筛选属于怪兽卡且可以被送去墓地的卡片。
function c83116692.tgfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- 定义①效果的检查函数rmtg：由于①效果为必发效果，检查阶段直接返回true。
function c83116692.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
end
-- 定义①效果的处理函数rmop：统计对方墓地怪兽卡与魔法·陷阱卡数量，怪兽多时执行除外分支，魔陷多时执行送墓分支，数量相等时不适用任何效果。
function c83116692.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 统计对方墓地中怪兽卡的数量mc。
	local mc=Duel.GetMatchingGroupCount(Card.IsType,tp,0,LOCATION_GRAVE,nil,TYPE_MONSTER)
	-- 统计对方墓地中魔法卡与陷阱卡的总数量sc。
	local sc=Duel.GetMatchingGroupCount(Card.IsType,tp,0,LOCATION_GRAVE,nil,TYPE_SPELL+TYPE_TRAP)
	if mc>sc then
		-- 怪兽卡数量较多时：若这张卡仍与效果相关联，则以效果原因表侧除外自身，并确认除外成功。
		if c:IsRelateToEffect(e) and Duel.Remove(c,POS_FACEUP,REASON_EFFECT)~=0 then
			-- 获取对方墓地中满足rmfilter且不受王家长眠之谷影响的怪兽卡组。
			local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c83116692.rmfilter),tp,0,LOCATION_GRAVE,nil)
			if g:GetCount()>0 then
				-- 向对方玩家1-tp发送提示消息：“请选择要除外的卡”。
				Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
				local sg=g:Select(1-tp,1,1,nil)
				-- 以效果原因表侧除外对方选择的怪兽sg。
				Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
			end
		end
	elseif mc<sc then
		-- 【真实脚本缺陷 / YGO402】魔法·陷阱卡数量较多时：若自身仍与效果相关联，则以效果原因将自身送去墓地（后续第64行还会将对方场上1只怪兽送去墓地）。但效果e1的SetCategory仅写了CATEGORY_REMOVE+CATEGORY_GRAVE_ACTION，漏写了CATEGORY_TOGRAVE。由于该分支是①效果必发结算的核心分支之一，漏写会导致依赖IsHasCategory(CATEGORY_TOGRAVE)的检测或AI无法识别e1包含送墓处理。正确写法：e1:SetCategory(CATEGORY_REMOVE+CATEGORY_TOGRAVE+CATEGORY_GRAVE_ACTION)。
		if c:IsRelateToEffect(e) and Duel.SendtoGrave(c,REASON_EFFECT)~=0 then
			-- 获取对方怪兽区中满足tgfilter的可送墓怪兽组。
			local g=Duel.GetMatchingGroup(c83116692.tgfilter,tp,0,LOCATION_MZONE,nil)
			if g:GetCount()>0 then
				-- 向对方玩家1-tp发送提示消息：“请选择要送去墓地的卡”。
				Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
				local sg=g:Select(1-tp,1,1,nil)
				-- 以效果原因将对方选择的怪兽sg送去墓地。
				Duel.SendtoGrave(sg,REASON_EFFECT)
			end
		end
	end
end
-- 定义被除外标记登记函数regop：在自身登记持续2个结束阶段的FlagEffect（83116692），覆盖被除外的当回合与下回合。
function c83116692.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(83116692,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,2)
end
-- 定义②效果的发动条件函数spcon：必须不是被除外的当回合且仍保有FlagEffect(83116692)标记（即下个回合的结束阶段）。
function c83116692.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断当前回合数不等于自身被除外的回合ID，且仍存在标志效果83116692。
	return c:GetTurnID()~=Duel.GetTurnCount() and c:GetFlagEffect(83116692)>0
end
-- 定义②效果的对象/处理检查函数sptg：检查自己怪兽区有空位且除外的自身可以被此效果特殊召唤。
function c83116692.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查条件：自己主要怪兽区有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的操作信息：预计特殊召唤效果持有者自身（1张）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义②效果的处理函数spop：若自身仍与效果相关联，则将除外的自身以表侧表示特殊召唤。
function c83116692.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
