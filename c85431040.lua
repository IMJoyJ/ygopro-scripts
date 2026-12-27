--イービル・ソーン
-- 效果：
-- ①：把这张卡解放才能发动。给与对方300伤害，可以从卡组把最多2只「邪恶之棘」攻击表示特殊召唤。这个效果特殊召唤的怪兽不能把效果发动。
function c85431040.initial_effect(c)
	-- ①：把这张卡解放才能发动。给与对方300伤害，可以从卡组把最多2只「邪恶之棘」攻击表示特殊召唤。这个效果特殊召唤的怪兽不能把效果发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(85431040,0))  --"伤害"
	e1:SetCategory(CATEGORY_DAMAGE+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCost(c85431040.cost)
	e1:SetTarget(c85431040.target)
	e1:SetOperation(c85431040.operation)
	c:RegisterEffect(e1)
end
-- 定义①效果的发动代价：检查自身能否被解放，并在发动时将其作为代价解放。
function c85431040.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将发动此效果的这张卡作为代价解放。
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 定义①效果的对象/处理检查：无额外发动前提，登记给与对方300伤害的操作信息（未登记可选特殊召唤的操作信息）。
function c85431040.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记对对方玩家造成300点伤害的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,300)
end
-- 过滤条件：卡号为「邪恶之棘」（85431040）且能够以表侧攻击表示特殊召唤的怪兽。
function c85431040.filter(c,e,tp)
	return c:IsCode(85431040) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK)
end
-- ①效果处理：先给与对方300伤害，若实际造成伤害则计算己方怪兽区空位（上限2，受青眼精灵龙影响时为1），可选从卡组特召最多该数量的「邪恶之棘」并赋予其不能发动效果的限制。
function c85431040.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 给与对方300点效果伤害；若伤害被变为0（如转为回复等）则终止后续处理，不再进行特殊召唤。
	if Duel.Damage(1-tp,300,REASON_EFFECT)==0 then return end
	-- 获取自己怪兽区域当前可用的空格数量。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	if ft>2 then ft=2 end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 从自己卡组获取满足过滤条件、可表侧攻击表示特殊召唤的「邪恶之棘」怪兽组。
	local g=Duel.GetMatchingGroup(c85431040.filter,tp,LOCATION_DECK,0,nil,e,tp)
	if g:GetCount()==0 then return end
	-- 询问控制者是否要从卡组特殊召唤「邪恶之棘」。
	if Duel.SelectYesNo(tp,aux.Stringid(85431040,1)) then  --"是否要特殊召唤「邪恶之棘」？"
		-- 向控制者发送选择要特殊召唤的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,1,ft,nil)
		local tc=sg:GetFirst()
		while tc do
			-- 分步将选中的「邪恶之棘」以表侧攻击表示特殊召唤到自己场上。
			if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_ATTACK) then
				-- 这个效果特殊召唤的怪兽不能把效果发动。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_CANNOT_TRIGGER)
				-- 【真实缺陷 / YGO302】单卡永续效果 e1（EFFECT_TYPE_SINGLE + EFFECT_CANNOT_TRIGGER）调用了 SetRange(LOCATION_MZONE)，但未设置 EFFECT_FLAG_SINGLE_RANGE。在 ocgcore（effect.cpp）中，只有带有 EFFECT_FLAG_SINGLE_RANGE 时才会检查 in_range(phandler)，因此此处 SetRange 实际不生效；虽然搭配了 RESET_EVENT+RESETS_STANDARD 通常会在离场/盖放时重置，但仍建议补上 e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE) 或直接移除多余的 SetRange。
				e1:SetRange(LOCATION_MZONE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
			end
			tc=sg:GetNext()
		end
		-- 完成本次分步特殊召唤流程，统一触发召唤成功相关时点。
		Duel.SpecialSummonComplete()
	end
end
