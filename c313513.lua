--魔法の歯車
-- 效果：
-- ①：把自己场上3张表侧表示的「古代的机械」卡送去墓地才能发动。从手卡以及卡组各把最多1只「古代的机械巨人」无视召唤条件特殊召唤。那之后，自己场上有「古代的机械巨人」以外的怪兽存在的场合，那些怪兽全部破坏。这个效果的发动后，用自己回合计算的2回合内，自己不能通常召唤。
function c313513.initial_effect(c)
	-- 在卡片上记录关联卡号「古代的机械巨人」(83104731)
	aux.AddCodeList(c,83104731)
	-- ①：把自己场上3张表侧表示的「古代的机械」卡送去墓地才能发动。从手卡以及卡组各把最多1只「古代的机械巨人」无视召唤条件特殊召唤。那之后，自己场上有「古代的机械巨人」以外的怪兽存在的场合，那些怪兽全部破坏。这个效果的发动后，用自己回合计算的2回合内，自己不能通常召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c313513.cost)
	e1:SetTarget(c313513.target)
	e1:SetOperation(c313513.activate)
	c:RegisterEffect(e1)
end
-- cost过滤器：自己场上表侧表示的「古代的机械」卡(0x7)且能作为cost送去墓地
function c313513.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x7) and c:IsAbleToGraveAsCost()
end
-- ①效果的发动cost：从自己场上选择3张表侧表示的「古代的机械」卡送去墓地，并保证送墓后自己场上仍有可用怪兽格
function c313513.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己场上所有满足cost条件的表侧「古代的机械」卡
	local tg=Duel.GetMatchingGroup(c313513.cfilter,tp,LOCATION_ONFIELD,0,nil)
	if chk==0 then
		e:SetLabel(1)
		-- 检查能否从tg中选出3张卡作为cost送去墓地，且送墓后自己场上仍有至少1个可用怪兽格(aux.mzctcheck)
		return tg:CheckSubGroup(aux.mzctcheck,3,3,tp)
	end
	-- 提示玩家选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从tg中不可取消地选出3张满足腾格要求的卡
	local g=tg:SelectSubGroup(tp,aux.mzctcheck,false,3,3,tp)
	-- 将选中的3张卡以cost原因送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 特召目标过滤器：卡号为「古代的机械巨人」(83104731)且能被本效果无视召唤条件特殊召唤
function c313513.filter(c,e,tp)
	return c:IsCode(83104731) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ①效果的发动检查与操作信息设置：校验可用怪兽格及手卡/卡组是否存在可特召的「古代的机械巨人」，并声明特召信息
function c313513.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 若未走cost标记(如复制效果发动)且自己场上没有空余怪兽格，则返回false禁止发动
		if e:GetLabel()==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return false end
		e:SetLabel(0)
		-- 检查自己手卡或卡组中是否存在至少1只可特殊召唤的「古代的机械巨人」
		return Duel.IsExistingMatchingCard(c313513.filter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp)
	end
	-- 设置当前连锁的特殊召唤操作信息（至少1只，范围手卡和卡组）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 破坏对象过滤器：自己场上里侧表示的怪兽或卡名不是「古代的机械巨人」(83104731)的怪兽
function c313513.dfilter(c)
	return c:IsFacedown() or not c:IsCode(83104731)
end
-- 选卡分组检查：所选怪兽必须各自来自不同区域（即手卡最多1只、卡组最多1只）
function c313513.fselect(g)
	return g:GetClassCount(Card.GetLocation)==g:GetCount()
end
-- ①效果的处理函数：从手卡和卡组各特召最多1只「古代的机械巨人」；若成功特召且自己场上有其以外的怪兽则全部破坏；最后施加用自己回合计算的2回合内不能通常召唤的自肃
function c313513.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 计算本次最多可特殊召唤的数量（可用怪兽格数与2取较小值）
	local ft=math.min((Duel.GetLocationCount(tp,LOCATION_MZONE)),2)
	-- 获取手卡和卡组中所有可特殊召唤的「古代的机械巨人」
	local g=Duel.GetMatchingGroup(c313513.filter,tp,LOCATION_HAND+LOCATION_DECK,0,nil,e,tp)
	if ft>0 and g:GetCount()>0 then
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		-- 提示玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:SelectSubGroup(tp,c313513.fselect,false,1,ft)
		-- 将选中的「古代的机械巨人」无视召唤条件特殊召唤到自己场上，并检查是否至少成功1只
		if sg and Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEUP)>0 then
			-- 获取自己场上所有里侧表示或卡名不为「古代的机械巨人」的怪兽
			local dg=Duel.GetMatchingGroup(c313513.dfilter,tp,LOCATION_MZONE,0,nil)
			if dg:GetCount()>0 then
				-- 中断效果处理，使后续破坏与之前的特殊召唤视为不同时处理（会影响时点判定）
				Duel.BreakEffect()
				-- [真实脚本缺陷 / YGO402] 将自己场上「古代的机械巨人」以外的怪兽全部以效果破坏，但e1:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏掉了CATEGORY_DESTROY。按卡文与脚本实际行为，本效果明确包含效果破坏处理，漏标会导致依赖IsHasCategory(CATEGORY_DESTROY)的判定（如部分破坏无效/连锁检测）识别不到本卡含有破坏效果；正确写法应改为e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)，并在target中按需补充破坏相关的OperationInfo。
				Duel.Destroy(dg,REASON_EFFECT)
			end
		end
	end
	-- 这个效果的发动后，用自己回合计算的2回合内，自己不能通常召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetReset(RESET_SELF_TURN+RESET_PHASE+PHASE_END,2)
	e1:SetTargetRange(1,0)
	-- 向玩家tp注册持续至自己第2个回合结束阶段结束前不能召唤(EFFECT_CANNOT_SUMMON)的自肃效果
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_CANNOT_MSET)
	-- 向玩家tp注册持续至自己第2个回合结束阶段结束前不能覆盖怪兽(EFFECT_CANNOT_MSET)的自肃效果
	Duel.RegisterEffect(e2,tp)
end
