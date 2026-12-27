--アマゾネス転生術
-- 效果：
-- 自己场上表侧表示存在的名字带有「亚马逊」的怪兽全部破坏。那之后，可以把最多和破坏数量相同数量的自己墓地存在的4星以下的名字带有「亚马逊」的怪兽表侧守备表示特殊召唤。
function c6459419.initial_effect(c)
	-- 自己场上表侧表示存在的名字带有「亚马逊」的怪兽全部破坏。那之后，可以把最多和破坏数量相同数量的自己墓地存在的4星以下的名字带有「亚马逊」的怪兽表侧守备表示特殊召唤。（【脚本缺陷/YGO265】e1未声明CATEGORY_GRAVE_SPSUMMON且target未标注LOCATION_GRAVE，会导致《屋敷童》等无法连锁）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(c6459419.target)
	e1:SetOperation(c6459419.activate)
	c:RegisterEffect(e1)
end
-- 破坏对象过滤函数：筛选表侧表示且卡名含有「亚马逊」(0x4)的怪兽。
function c6459419.dfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x4)
end
-- 墓地特召过滤函数：筛选等级4以下、卡名含有「亚马逊」(0x4)且能以表侧守备表示特殊召唤的怪兽。
function c6459419.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsSetCard(0x4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- 发动检查与操作信息设置函数：确认自己场上有表侧表示「亚马逊」怪兽并设置破坏操作信息。（注：未为后续墓地特召设置SetOperationInfo）
function c6459419.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区域是否存在至少1只表侧表示的「亚马逊」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c6459419.dfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 获取自己怪兽区域中所有表侧表示的「亚马逊」怪兽组。
	local g=Duel.GetMatchingGroup(c6459419.dfilter,tp,LOCATION_MZONE,0,nil)
	-- 设置当前连锁的破坏操作信息（对象为g中的所有怪兽，数量为其总数）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 卡片处理函数：先破坏自己场上全部表侧表示「亚马逊」怪兽，再按破坏数量与空位数上限（受青眼精灵龙限制）询问是否从墓地特殊召唤最多同数量的4星以下「亚马逊」怪兽。（注：第36行sg:Select(tp,ft,ft,nil)写死最少也选ft只，与卡文「最多」不符，应允许少选即1到ft）
function c6459419.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取处理时自己怪兽区域中所有表侧表示的「亚马逊」怪兽组。
	local g=Duel.GetMatchingGroup(c6459419.dfilter,tp,LOCATION_MZONE,0,nil)
	-- 以效果原因破坏这些怪兽并记录实际被破坏的数量ct。
	local ct=Duel.Destroy(g,REASON_EFFECT)
	-- 获取自己怪兽区域当前的可用空位数ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft>ct then ft=ct end
	if ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 获取自己墓地中满足条件且不受「王家长眠之谷」影响的4星以下「亚马逊」怪兽组。
	local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c6459419.spfilter),tp,LOCATION_GRAVE,0,nil,e,tp)
	-- 判断墓地中存在符合条件的怪兽，并询问玩家是否进行特殊召唤。
	if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(6459419,0)) then  --"是否要特殊召唤？"
		-- 中断当前效果，使之后的特殊召唤处理与前面的破坏处理视为不同时处理。
		Duel.BreakEffect()
		-- 向玩家发送“请选择要特殊召唤的卡”的选卡提示消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local fg=sg:Select(tp,ft,ft,nil)
		-- 将所选的「亚马逊」怪兽表侧守备表示特殊召唤到自己场上。【真实脚本缺陷/YGO265】本效果处理中包含非取对象从墓地特殊召唤怪兽，但e1未声明CATEGORY_GRAVE_SPSUMMON，且target中未调用Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)标注墓地特召信息；实际影响是《屋敷童》《闭锁世界的冥神》等无法正常连锁；正确做法是在e1:SetCategory中加入CATEGORY_GRAVE_SPSUMMON，并在target中补充对应SetOperationInfo。
		Duel.SpecialSummon(fg,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
