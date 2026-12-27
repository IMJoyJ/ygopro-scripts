--ロリポー★ヤミーウェイ
-- 效果：
-- 调整＋调整以外的怪兽1只
-- 这张卡同调召唤的场合，可以把自己场上1只连接1怪兽当作1星调整使用。这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡同调召唤的场合才能发动。从自己墓地把2只「味美喵」怪兽效果无效特殊召唤。
-- ②：对方把魔法·陷阱·怪兽的效果发动时，让这张卡回到额外卡组才能发动。从自己墓地把最多2只「味美喵」怪兽特殊召唤。
local s,id,o=GetID()
-- 初始化「棒棒糖猫★味美喵奖品」的苏生限制、同调召唤手续以及固有效果与①②效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 设置同调召唤手续：1只满足s.matfilter1的调整（或连接1怪兽）＋1只满足s.matfilter2的非调整、非连接怪兽。
	aux.AddSynchroMixProcedure(c,s.matfilter1,nil,nil,s.matfilter2,1,1)
	-- 这张卡同调召唤的场合，可以把自己场上1只连接1怪兽当作1星调整使用。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_FIELD)
	e0:SetCode(EFFECT_SYNCHRO_LEVEL_EX)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_IGNORE_IMMUNE)
	e0:SetRange(LOCATION_EXTRA)
	e0:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e0:SetTarget(s.syntg)
	e0:SetValue(s.synval)
	c:RegisterEffect(e0)
	-- ①：这张卡同调召唤的场合才能发动。从自己墓地把2只「味美喵」怪兽效果无效特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"从墓地特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.gspcon)
	e1:SetTarget(s.gsptg)
	e1:SetOperation(s.gspop)
	c:RegisterEffect(e1)
	-- ②：对方把魔法·陷阱·怪兽的效果发动时，让这张卡回到额外卡组才能发动。从自己墓地把最多2只「味美喵」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 同调素材1的过滤函数：匹配调整怪兽，或者连接值为1的连接怪兽。
function s.matfilter1(c,syncard)
	return c:IsTuner(syncard) or c:IsType(TYPE_LINK) and c:IsLink(1)
end
-- 同调素材2的过滤函数：匹配调整以外且不是连接怪兽的怪兽。
function s.matfilter2(c,syncard)
	return c:IsNotTuner(syncard) and not c:IsType(TYPE_LINK)
end
-- EFFECT_SYNCHRO_LEVEL_EX的影响范围过滤函数：仅作用于连接值为1的连接怪兽。
function s.syntg(e,c)
	return c:IsType(TYPE_LINK) and c:IsLink(1)
end
-- 同调等级覆盖值：若目标同调怪兽是这张卡自身则将其视为1星，否则返回0。
function s.synval(e,syncard)
	if e:GetHandler()==syncard then
		return 1
	else
		return 0
	end
end
-- ①效果的发动条件：自身必须是以同调召唤的方式特殊召唤成功的。
function s.gspcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果的苏生过滤函数：筛选自己墓地中可以表侧表示特殊召唤的「味美喵」怪兽。
function s.gspfilter(c,e,tp)
	return c:IsSetCard(0x1ca) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- ①效果的发动合法性检查：确认自己怪兽区至少有2个空位、未受「青眼精灵龙」限制且墓地至少有2只可特召的「味美喵」怪兽。
function s.gsptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上可用的主要/额外怪兽区域空位是否不少于2格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己墓地是否存在至少2只满足s.gspfilter条件的「味美喵」怪兽。
		and Duel.IsExistingMatchingCard(s.gspfilter,tp,LOCATION_GRAVE,0,2,nil,e,tp) end
	-- 向系统声明本次效果处理将从自己墓地特殊召唤2只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_GRAVE)
end
-- ①效果的处理函数：满足空位与限制条件时，从自己墓地选择2只「味美喵」怪兽效果无效特殊召唤。
function s.gspop(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 获取自己墓地中满足s.gspfilter且不受「王家长眠之谷」影响的怪兽组。
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.gspfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
	if g:GetCount()>=2 then
		-- 向自己玩家发送“请选择要特殊召唤的卡”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,2,2,nil)
		-- 遍历选中的2只「味美喵」怪兽，依次执行特殊召唤与效果无效化。
		for tc in aux.Next(sg) do
			-- 以分解步骤的方式将当前怪兽表侧表示特殊召唤到自己场上。
			Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP)
			-- 从自己墓地把2只「味美喵」怪兽效果无效特殊召唤。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			-- [缺陷/YGO307] 克隆e1并改为EFFECT_DISABLE_EFFECT时漏写e2:SetValue(RESET_TURN_SET)。虽然e1/e2的SetReset(RESET_EVENT+RESETS_STANDARD)已含RESET_TURN_SET，但ocgcore在processor.cpp:2068/4115为该怪兽已发动的效果生成EFFECT_DISABLE_CHAIN时读取的是deffect->get_value()，未设置时为0，导致怪兽发动效果后变为里侧表示时，已生成的连锁无效状态缺少RESET_TURN_SET重置标记而可能无法正确解除。应在register前补充e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			tc:RegisterEffect(e2)
		end
		-- 结束SpecialSummonStep分解流程，统一结算特殊召唤完成并触发相关时点。
		Duel.SpecialSummonComplete()
	end
end
-- ②效果的发动条件：确认当前连锁的发动玩家rp为对方（1-tp）。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- ②效果的代价函数：检查自身能否作为代价返回额外卡组，并支付代价将自身送回额外卡组。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToExtraAsCost() end
	-- 作为发动代价将这张卡自身返回持有者的额外卡组。
	Duel.SendtoDeck(e:GetHandler(),nil,0,REASON_COST)
end
-- ②效果的苏生过滤函数：筛选自己墓地中可以特殊召唤的「味美喵」怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x1ca) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标检查：确认自身离开后自己怪兽区至少有1个空位，且墓地至少有1只可特召的「味美喵」怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查这张卡离场（回额外）后自己怪兽区是否至少有1个空位，且墓地存在至少1只符合条件的「味美喵」怪兽。
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler(),tp)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向系统声明本次效果处理将从自己墓地特殊召唤怪兽（至少1只）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果的处理函数：结合怪兽区空位与「青眼精灵龙」限制确定最多可特召数（1~2只），从自己墓地选择并特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 计算实际最多可特殊召唤的数量：取2与自己怪兽区当前空位数的较小值。
	local ft=math.min(2,Duel.GetLocationCount(tp,LOCATION_MZONE))
	if ft==0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 向自己玩家发送“请选择要特殊召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1至ft只满足s.spfilter且不受「王家长眠之谷」影响的「味美喵」怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,ft,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的「味美喵」怪兽表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
