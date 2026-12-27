--ブリザード・サンダーバード
-- 效果：
-- 丢弃1张手卡才能发动。「雪暴雷鸟」以外的鸟兽族·水属性怪兽从自己的手卡·墓地各选1只特殊召唤。那之后，场上的这张卡回到持有者手卡。「雪暴雷鸟」的效果1回合只能使用1次。
function c50920465.initial_effect(c)
	-- 丢弃1张手卡才能发动。「雪暴雷鸟」以外的鸟兽族·水属性怪兽从自己的手卡·墓地各选1只特殊召唤。那之后，场上的这张卡回到持有者手卡。「雪暴雷鸟」的效果1回合只能使用1次。【真实脚本缺陷 YGO402】e1:SetCategory 漏写了 +CATEGORY_TOHAND，与结算中 Duel.SendtoHand 回手处理不一致。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(50920465,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,50920465)
	e1:SetCost(c50920465.cost)
	e1:SetTarget(c50920465.target)
	e1:SetOperation(c50920465.operation)
	c:RegisterEffect(e1)
end
-- cost手卡过滤函数：确认该卡可作为代价丢弃，且手卡中除该卡外还存在至少1只符合条件可供特召的怪兽。
function c50920465.cfilter(c,e,tp)
	-- 检查手卡c可被丢弃且丢弃后手卡仍至少有1只满足filter的怪兽。
	return c:IsDiscardable() and Duel.IsExistingMatchingCard(c50920465.filter,tp,LOCATION_HAND,0,1,c,e,tp)
end
-- 发动代价函数：检查手卡是否存在满足cfilter的卡，发动时选择并丢弃1张作为代价。
function c50920465.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡是否存在至少1张满足cfilter的卡以支付代价。
	if chk==0 then return Duel.IsExistingMatchingCard(c50920465.cfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 让自己从手卡选择1张满足cfilter的卡以代价丢弃（REASON_COST+REASON_DISCARD）。
	Duel.DiscardHand(tp,c50920465.cfilter,1,1,REASON_COST+REASON_DISCARD,nil,e,tp)
end
-- 特召怪兽过滤函数：筛选「雪暴雷鸟」(50920465)以外、鸟兽族·水属性且可被该效果特殊召唤的怪兽。
function c50920465.filter(c,e,tp)
	return c:IsRace(RACE_WINDBEAST) and c:IsAttribute(ATTRIBUTE_WATER)
		and not c:IsCode(50920465) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动校验与操作信息设置函数：确认不存在青眼精灵龙(59822133)禁止同时特召2只以上的限制、自己怪兽区至少有2个空位且墓地有可选怪兽，并设置特殊召唤的操作信息（未设置回手相关的 CATEGORY_TOHAND 操作信息）。
function c50920465.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区域是否存在至少2个可用空格。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		-- 检查自己墓地是否存在至少1只满足filter的怪兽可供特殊召唤。
		and Duel.IsExistingMatchingCard(c50920465.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息：预计从手卡与墓地特殊召唤共2只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND+LOCATION_GRAVE)
end
-- 效果结算函数：再次校验青眼精灵龙限制与2个以上空位，分别从手卡和墓地（受王家长眠之谷过滤）各选1只满足条件的怪兽同时特殊召唤；若自身仍与该效果关联，则中断处理后将自身返回持有者手卡。
function c50920465.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 若结算时自己主要怪兽区域的空位不足2个，则终止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 then return end
	-- 获取自己手卡中满足filter的所有可特殊召唤怪兽。
	local g1=Duel.GetMatchingGroup(c50920465.filter,tp,LOCATION_HAND,0,nil,e,tp)
	-- 获取自己墓地中满足filter且不受王家长眠之谷影响的怪兽。
	local g2=Duel.GetMatchingGroup(aux.NecroValleyFilter(c50920465.filter),tp,LOCATION_GRAVE,0,nil,e,tp)
	if g1:GetCount()==0 or g2:GetCount()==0 then return end
	-- 向自己玩家发送选择提示（手卡）：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg1=g1:Select(tp,1,1,nil)
	-- 向自己玩家发送选择提示（墓地）：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg2=g2:Select(tp,1,1,nil)
	sg1:Merge(sg2)
	-- 将选定的手卡与墓地2只怪兽合并后同时以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(sg1,0,tp,tp,false,false,POS_FACEUP)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 中断当前效果处理，使之后的自身回手与前面的特殊召唤视为不同时处理。
		Duel.BreakEffect()
		-- 将场上的这张卡以效果（REASON_EFFECT）返回持有者手卡。【真实脚本缺陷 YGO402】发动型效果 e1 的 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写 +CATEGORY_TOHAND（且 target 中亦未设置 CATEGORY_TOHAND 的 SetOperationInfo）；依赖回手分类或操作信息判定的卡片/效果将无法正确识别本效果包含回手处理，应补充 +CATEGORY_TOHAND。
		Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
	end
end
