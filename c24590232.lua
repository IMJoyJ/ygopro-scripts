--王魂調和
-- 效果：
-- ①：对方怪兽的直接攻击宣言时才能发动。那次攻击无效。那之后，以下效果可以适用。
-- ●等级合计最多到8以下为止，从自己墓地选调整1只和调整以外的怪兽任意数量除外，把持有和除外的怪兽的等级合计相同等级的1只同调怪兽从额外卡组当作同调召唤作特殊召唤。
function c24590232.initial_effect(c)
	-- ①：对方怪兽的直接攻击宣言时才能发动。那次攻击无效。那之后，以下效果可以适用。●等级合计最多到8以下为止，从自己墓地选调整1只和调整以外的怪兽任意数量除外，把持有和除外的怪兽的等级合计相同等级的1只同调怪兽从额外卡组当作同调召唤作特殊召唤。【缺陷警告 YGO402】：e1:SetCategory 未包含 CATEGORY_REMOVE，遗漏了后续可选除外处理的分类标记。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c24590232.condition)
	e1:SetOperation(c24590232.activate)
	c:RegisterEffect(e1)
end
-- 发动条件函数：检查攻击怪兽是否属于对方且此次攻击为直接攻击。
function c24590232.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断攻击宣言的怪兽控制者是否为对方且攻击对象为空（即直接攻击）。
	return eg:GetFirst():IsControler(1-tp) and Duel.GetAttackTarget()==nil
end
-- 同调怪兽过滤函数：判定额外卡组中的卡是否为8星以下同调怪兽、能否当作同调召唤特召、是否有额外区空格，且墓地是否存在满足等级和的素材组合。
function c24590232.filter1(c,e,tp)
	local lv=c:GetLevel()
	return c:IsType(TYPE_SYNCHRO) and lv<9
		-- 检查该同调怪兽能否被当作同调召唤特殊召唤，以及自己场上是否有可供其从额外卡组出场的怪兽区空格。
		and c:IsCanBeSpecialSummoned(e,SUMMON_TYPE_SYNCHRO,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
		-- 检查自己墓地是否存在至少1只满足条件的调整怪兽（配合非调整怪兽凑出对应等级）。
		and Duel.IsExistingMatchingCard(c24590232.filter2,tp,LOCATION_GRAVE,0,1,nil,tp,lv)
end
-- 调整怪兽过滤函数：判定墓地卡片是否为可除外的调整怪兽，且剩余非调整怪兽中存在等级合计恰好等于 lv-调整等级 的组合。
function c24590232.filter2(c,tp,lv)
	local rlv=lv-c:GetLevel()
	-- 获取自己墓地中排除当前调整怪兽 c 后的所有可除外非调整怪兽组。
	local rg=Duel.GetMatchingGroup(c24590232.filter3,tp,LOCATION_GRAVE,0,c)
	return rlv>0 and c:IsType(TYPE_TUNER) and c:IsAbleToRemove()
		and rg:CheckWithSumEqual(Card.GetLevel,rlv,1,63)
end
-- 非调整怪兽过滤函数：判定墓地卡片是否具有等级（>0）、不是调整怪兽且可以被除外。
function c24590232.filter3(c)
	return c:GetLevel()>0 and not c:IsType(TYPE_TUNER) and c:IsAbleToRemove()
end
-- 效果处理函数：先无效对方直接攻击；若成功且额外卡组有符合条件同调怪兽，玩家可选择从墓地除外调整1只+非调整任意数量并将其当作同调召唤特殊召唤。
function c24590232.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试无效此次直接攻击，并检查当前玩家是否满足强制同调素材限制（EFFECT_MUST_BE_SMATERIAL）。
	if Duel.NegateAttack() and aux.MustMaterialCheck(nil,tp,EFFECT_MUST_BE_SMATERIAL)
		-- 检查自己额外卡组中是否存在符合 filter1 条件可召唤的同调怪兽。
		and Duel.IsExistingMatchingCard(c24590232.filter1,tp,LOCATION_EXTRA,0,1,nil,e,tp)
		-- 询问操作玩家是否要适用后续的除外墓地素材并同调召唤同调怪兽的效果。
		and Duel.SelectYesNo(tp,aux.Stringid(24590232,0)) then  --"是否要把同调怪兽特殊召唤？"
		-- 中断当前效果处理，使攻击无效与后续的除外/特召视为不同时处理。
		Duel.BreakEffect()
		-- 向操作玩家发出提示信息：请选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从额外卡组中选择1只符合条件的8星以下同调怪兽。
		local g1=Duel.SelectMatchingCard(tp,c24590232.filter1,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
		local lv=g1:GetFirst():GetLevel()
		-- 向操作玩家发出提示信息：请选择要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 让玩家从自己墓地中选择1只符合 filter2 的调整怪兽。
		local g2=Duel.SelectMatchingCard(tp,c24590232.filter2,tp,LOCATION_GRAVE,0,1,1,nil,tp,lv)
		local rlv=lv-g2:GetFirst():GetLevel()
		-- 获取自己墓地中排除已选调整怪兽后的所有可除外非调整怪兽组。
		local rg=Duel.GetMatchingGroup(c24590232.filter3,tp,LOCATION_GRAVE,0,g2:GetFirst())
		-- 向操作玩家发出提示信息：请选择要除外的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local g3=rg:SelectWithSumEqual(tp,Card.GetLevel,rlv,1,63)
		g2:Merge(g3)
		-- 将合并后的调整与非调整怪兽组以效果除外。【缺陷警告 YGO402】：e1 的 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，未包含 CATEGORY_REMOVE（且未设置 SetOperationInfo）；虽然“除外并同调召唤”是“那之后，以下效果可以适用”的可选追加处理，但建议在 SetCategory 中补上 CATEGORY_REMOVE 以准确反映效果分类，避免分类检测漏判。
		Duel.Remove(g2,POS_FACEUP,REASON_EFFECT)
		g1:GetFirst():SetMaterial(nil)
		-- 将选中的同调怪兽以当作同调召唤的方式表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g1,SUMMON_TYPE_SYNCHRO,tp,tp,false,false,POS_FACEUP)
		g1:GetFirst():CompleteProcedure()
	end
end
