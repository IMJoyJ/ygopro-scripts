--燃え上がる大海
-- 效果：
-- 自己场上有7星以上的水属性或者炎属性的怪兽存在的场合才能发动。自己场上的怪兽属性的以下效果适用。
-- ●水属性：把这个回合为让效果怪兽的效果发动而被送去自己墓地的水属性怪兽尽可能特殊召唤。那之后，选自己场上1只怪兽破坏。
-- ●炎属性：选场上1只怪兽破坏。那之后，自己手卡有1张以上的场合，选1张丢弃去墓地。
function c32542011.initial_effect(c)
	-- 自己场上有7星以上的水属性或者炎属性的怪兽存在的场合才能发动。自己场上的怪兽属性的以下效果适用。 ●水属性：把这个回合为让效果怪兽的效果发动而被送去自己墓地的水属性怪兽尽可能特殊召唤。那之后，选自己场上1只怪兽破坏。 ●炎属性：选场上1只怪兽破坏。那之后，自己手卡有1张以上的场合，选1张丢弃去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCondition(c32542011.condition)
	e1:SetTarget(c32542011.target)
	e1:SetOperation(c32542011.activate)
	c:RegisterEffect(e1)
end
-- 筛选表侧表示、等级7以上且属性为水或炎的怪兽。
function c32542011.cfilter(c)
	return c:IsFaceup() and c:IsLevelAbove(7) and c:IsAttribute(ATTRIBUTE_WATER+ATTRIBUTE_FIRE)
end
-- 发动条件函数：检查自己怪兽区是否存在7星以上的水属性或炎属性表侧怪兽。
function c32542011.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区（LOCATION_MZONE）是否有至少1只满足cfilter条件的怪兽。
	return Duel.IsExistingMatchingCard(c32542011.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 筛选自己怪兽区表侧表示且具有指定属性att的怪兽。
function c32542011.cfilter2(c,att)
	return c:IsFaceup() and c:IsAttribute(att)
end
-- 筛选本回合为让已发动的怪兽效果发动作为COST送去墓地、属性为水且可被特殊召唤的怪兽。
function c32542011.spfilter(c,tid,e,tp)
	local re=c:GetReasonEffect()
	return c:GetTurnID()==tid and c:IsReason(REASON_COST) and re and re:IsActivated() and re:IsActiveType(TYPE_MONSTER)
		and c:IsAttribute(ATTRIBUTE_WATER) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- target函数：检查炎属性分支b1或水属性分支b2至少有一个可发动，并分别设置对应的OperationInfo。
function c32542011.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己怪兽区当前的可用空格数ft。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 判定自己怪兽区是否有表侧炎属性怪兽。
	local b1=Duel.IsExistingMatchingCard(c32542011.cfilter2,tp,LOCATION_MZONE,0,1,nil,ATTRIBUTE_FIRE)
		-- 结合判定场上是否存在至少1只可供破坏的怪兽。
		and Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
	-- 判定自己怪兽区是否有表侧水属性怪兽。
	local b2=Duel.IsExistingMatchingCard(c32542011.cfilter2,tp,LOCATION_MZONE,0,1,nil,ATTRIBUTE_WATER)
		-- 结合判定自己怪兽区有空位且墓地有满足spfilter条件的水属性怪兽。
		and ft>0 and Duel.IsExistingMatchingCard(c32542011.spfilter,tp,LOCATION_GRAVE,0,1,nil,Duel.GetTurnCount(),e,tp)
	if chk==0 then return b1 or b2 end
	if b1 then
		-- 获取场上全部怪兽组g（作为炎属性分支破坏效果的预计对象）。
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		-- 向引擎声明炎属性分支将破坏场上1只怪兽的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	end
	if b2 then
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		-- 获取墓地中所有满足spfilter条件的水属性怪兽组g（作为水属性分支预计特召的对象）。
		local g=Duel.GetMatchingGroup(c32542011.spfilter,tp,LOCATION_GRAVE,0,nil,Duel.GetTurnCount(),e,tp)
		-- 向引擎声明水属性分支将特殊召唤墓地水属性怪兽的操作信息（隐患：未传入tp与LOCATION_GRAVE参数，不利于依赖location字段的墓地离墓检测）。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,ft,0,0)
		-- 获取自己怪兽区全部怪兽组dg（作为水属性分支后续自毁效果的预计对象）。
		local dg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,nil)
		-- 向引擎声明水属性分支将破坏自己场上1只怪兽的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,dg,1,0,0)
	end
end
-- 效果处理函数：按结算时自己场上的水/炎属性怪兽存在情况依次适用水属性分支与炎属性分支（两者都有时依次全部适用）。
function c32542011.activate(e,tp,eg,ep,ev,re,r,rp)
	local opt=0
	-- 若自己怪兽区存在表侧水属性怪兽，则将opt加1（标记需适用水属性分支）。
	if Duel.IsExistingMatchingCard(c32542011.cfilter2,tp,LOCATION_MZONE,0,1,nil,ATTRIBUTE_WATER) then opt=opt+1 end
	-- 若自己怪兽区存在表侧炎属性怪兽，则将opt加2（标记需适用炎属性分支）。
	if Duel.IsExistingMatchingCard(c32542011.cfilter2,tp,LOCATION_MZONE,0,1,nil,ATTRIBUTE_FIRE) then opt=opt+2 end
	if opt==1 or opt==3 then
		-- 在结算时重新获取自己怪兽区可用的空格数ft。
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft>0 then
			-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
			if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
			-- 提示玩家tp选择墓地中要特殊召唤的水属性怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 【真缺陷/YGO384】纯墓地非取对象特召结算中未使用aux.NecroValleyFilter(c32542011.spfilter)过滤（也未调用aux.NecroValleyNegateCheck），且SetTarget中第46行SetOperationInfo未指定target_player=tp与target_param=LOCATION_GRAVE；在王家长眠之谷（Necrovalley）等封锁墓地特召的效果生效时可能存在漏判/无效处理不规范问题。建议SetOperationInfo补充tp,LOCATION_GRAVE并在SelectMatchingCard处包裹aux.NecroValleyFilter。
			local g=Duel.SelectMatchingCard(tp,c32542011.spfilter,tp,LOCATION_GRAVE,0,1,ft,nil,Duel.GetTurnCount(),e,tp)
			if g:GetCount()>0 then
				-- 将选中的水属性怪兽组g全部以表侧表示特殊召唤到自己场上。
				Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
				-- 插入BreakEffect，使特殊召唤与随后的破坏处理视为不同时处理。
				Duel.BreakEffect()
				-- 提示玩家tp选择自己场上要破坏的1只怪兽。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
				-- 从自己怪兽区选择1只怪兽dg。
				local dg=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_MZONE,0,1,1,nil)
				-- 以效果原因破坏选中的自己场上怪兽dg。
				Duel.Destroy(dg,REASON_EFFECT)
			end
		end
	end
	if opt==2 or opt==3 then
		-- 插入BreakEffect，使炎属性分支的破坏处理与前面可能执行的水属性分支视为不同时处理。
		Duel.BreakEffect()
		-- 提示玩家tp选择场上要破坏的1只怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 从双方怪兽区选择1只怪兽g。
		local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		if g:GetCount()>0 then
			-- 为选中的怪兽显示被选中（广义对象）的动画提示。
			Duel.HintSelection(g)
			-- 以效果原因破坏选中的场上怪兽g。
			Duel.Destroy(g,REASON_EFFECT)
			-- 插入BreakEffect，使破坏怪兽与随后的丢弃手卡视为不同时处理。
			Duel.BreakEffect()
			-- 若自己手卡有1张以上，选1张以效果原因丢弃去墓地。
			Duel.DiscardHand(tp,nil,1,1,REASON_DISCARD+REASON_EFFECT)
		end
	end
end
