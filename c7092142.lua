--激流蘇生
-- 效果：
-- 自己场上的水属性怪兽被战斗或者卡的效果破坏送去墓地时才能发动。那个时候被破坏从场上送去自己墓地的怪兽全部特殊召唤，给与对方基本分特殊召唤的怪兽数量×500的数值的伤害。「激流苏生」在1回合只能发动1张。
function c7092142.initial_effect(c)
	-- 自己场上的水属性怪兽被战斗或者卡的效果破坏送去墓地时才能发动。那个时候被破坏从场上送去自己墓地的怪兽全部特殊召唤，给与对方基本分特殊召唤的怪兽数量×500的数值的伤害。「激流苏生」在1回合只能发动1张。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCountLimit(1,7092142+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c7092142.condition)
	e1:SetTarget(c7092142.target)
	e1:SetOperation(c7092142.operation)
	c:RegisterEffect(e1)
end
-- 过滤函数cfilter：检查卡片是否因破坏从自己怪兽区表侧表示送去墓地，且当前属性与离场前场上属性均包含水属性
function c7092142.cfilter(c,tp)
	return c:IsReason(REASON_DESTROY) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp) and c:IsPreviousPosition(POS_FACEUP)
		and c:IsAttribute(ATTRIBUTE_WATER) and bit.band(c:GetPreviousAttributeOnField(),ATTRIBUTE_WATER)~=0
end
-- 效果e1的发动条件：检查本次同时送去墓地的卡片组eg中是否至少有1张满足cfilter的水属性怪兽
function c7092142.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c7092142.cfilter,1,nil,tp)
end
-- 过滤函数spfilter：检查eg中的卡片是否之前位于怪兽区、当前在自己控制（墓地）下且可被当前效果特殊召唤
function c7092142.spfilter(c,e,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果e1的对象与操作信息函数：统计符合特召条件的怪兽数量ct，检查空位及是否受青眼精灵龙限制（不能同时特召2只以上），将eg设为关联卡并登记特殊召唤操作信息（未同时登记CATEGORY_DAMAGE操作信息）
function c7092142.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ct=eg:FilterCount(c7092142.spfilter,nil,e,tp)
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		return ct>0 and (ct==1 or not Duel.IsPlayerAffectedByEffect(tp,59822133))
			-- 检查自己主要怪兽区可用空位数是否不少于要特殊召唤的怪兽数量ct
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>=ct
	end
	-- 将本次送去墓地的卡片组eg设为广义连锁对象（用于效果处理时通过IsRelateToEffect判断联系）
	Duel.SetTargetCard(eg)
	local g=eg:Filter(c7092142.spfilter,nil,e,tp)
	-- 设置操作信息：预计特殊召唤卡片组g中的全部怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,g:GetCount(),0,0)
end
-- 过滤函数spfilter2：在效果处理时再次校验卡片是否之前位于怪兽区、当前在自己墓地、与效果e仍有联系且可被特殊召唤
function c7092142.spfilter2(c,e,tp)
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsRelateToEffect(e) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果e1的处理函数：检查空位与青眼精灵龙限制，满足条件时同时特殊召唤全部符合条件的怪兽，中断处理后给与对方特召数量×500的效果伤害
function c7092142.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己主要怪兽区的当前可用空位数ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	local sg=eg:Filter(c7092142.spfilter2,nil,e,tp)
	if ft<sg:GetCount() then return end
	-- 将sg中的全部怪兽以表侧表示特殊召唤到自己场上，实际特召成功数量存入ct
	local ct=Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	if ct==0 then return end
	-- 调用BreakEffect中断当前效果，使之后的伤害处理与前面的特殊召唤视为不同时处理
	Duel.BreakEffect()
	-- [真实缺陷/YGO402] 以效果伤害原因给与对方特召数量×500的伤害；但效果e1的SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏标了CATEGORY_DAMAGE（target中也未设置CATEGORY_DAMAGE的SetOperationInfo），可能导致依赖伤害分类的连锁/无效效果或AI无法识别本卡含效果伤害。正确做法是在SetCategory中补上+CATEGORY_DAMAGE并补充对应操作信息
	Duel.Damage(1-tp,ct*500,REASON_EFFECT)
end
