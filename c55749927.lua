--オリファンの角笛
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：可以从以下效果选择1个发动。
-- ●从自己的场上·墓地选1张装备魔法卡除外。那之后，可以选场上1张卡破坏。
-- ●选自己场上1只「罗兰」怪兽破坏。那之后，等级合计直到变成9星为止从卡组选最多3只战士族·炎属性怪兽效果无效守备表示特殊召唤。这个效果的发动后，直到下次的自己回合的结束时自己不是战士族怪兽不能特殊召唤。
function c55749927.initial_effect(c)
	-- ①：可以从以下效果选择1个发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,55749927+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c55749927.target)
	e1:SetOperation(c55749927.activate)
	c:RegisterEffect(e1)
end
-- 过滤可除外的自己场上·墓地的装备魔法卡（在墓地、表侧表示或有装备对象，且具备装备+魔法类型并可除外）
function c55749927.rmfilter(c)
	return (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup() or c:GetEquipTarget())
		and (c:GetType()&(TYPE_EQUIP+TYPE_SPELL))==TYPE_EQUIP+TYPE_SPELL
		and c:IsAbleToRemove()
end
-- 过滤可破坏的自己场上表侧表示「罗兰」怪兽，并校验其离场后可用怪兽格数能否满足卡组特召等级合计为9星
function c55749927.desfilter(c,tp,g)
	-- 计算目标怪兽离场后的可用怪兽区数量，最多取3格（对应最多特殊召唤3只）
	local ft=math.min((Duel.GetMZoneCount(tp,c)),3)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ft>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	return c:IsFaceup() and c:IsSetCard(0x148)
		and (not g or ft>0 and g:CheckWithSumEqual(Card.GetLevel,9,1,ft))
end
-- 过滤卡组中等级9以下、可特殊召唤的战士族·炎属性怪兽
function c55749927.spfilter(c,e,tp)
	return c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsLevelBelow(9)
		-- 【脚本缺陷/YGO311】关联效果e1在activate中仅以表侧守备表示(POS_FACEUP_DEFENSE)特殊召唤，但此处IsCanBeSpecialSummoned省略第6参数sumpos（默认POS_FACEUP，含攻击表示），在表示形式封锁（如禁止守备表示特召或仅禁止攻击表示特召）下会误判可特召性；虽IsLevelBelow(9)已排除连接怪兽，但仍建议补全为c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动时处理：检查两个分支的发动条件，让玩家选择其中1个效果分支并设置对应Category与操作信息
function c55749927.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取卡组中满足特召条件的战士族·炎属性怪兽组
	local g=Duel.GetMatchingGroup(c55749927.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
	-- 获取自己场上表侧表示的「罗兰」怪兽组用于设置操作信息
	local g1=Duel.GetMatchingGroup(c55749927.desfilter,tp,LOCATION_MZONE,0,nil,tp)
	-- 判断分支1（除外自己场上·墓地装备魔法卡）是否满足发动条件
	local b1=Duel.IsExistingMatchingCard(c55749927.rmfilter,tp,LOCATION_GRAVE+LOCATION_ONFIELD,0,1,nil)
	-- 判断分支2（破坏「罗兰」怪兽并从卡组特召）是否满足发动条件
	local b2=g:GetCount()>0 and Duel.IsExistingMatchingCard(c55749927.desfilter,tp,LOCATION_MZONE,0,1,nil,tp,g)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 两个分支均满足条件时，让玩家选择要发动的分支
		op=Duel.SelectOption(tp,aux.Stringid(55749927,0),aux.Stringid(55749927,1))  --"除外并破坏/破坏并特殊召唤"
	elseif b1 then
		-- 仅分支1满足条件时，弹出选项确认选择分支1
		op=Duel.SelectOption(tp,aux.Stringid(55749927,0))  --"除外并破坏"
	-- 仅分支2满足条件时，弹出选项确认选择分支2并将op设为1
	else op=Duel.SelectOption(tp,aux.Stringid(55749927,1))+1 end  --"破坏并特殊召唤"
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_REMOVE+CATEGORY_DESTROY)
		-- 登记分支1的除外操作信息（注：此处只写了LOCATION_GRAVE，未涵盖LOCATION_ONFIELD，属于小瑕疵）
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,1,tp,LOCATION_GRAVE)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)
		-- 登记分支2的破坏操作信息，目标数量1张
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g1,1,0,0)
		-- 登记分支2的卡组特殊召唤操作信息，数量至少1只
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	end
end
-- 校验所选怪兽组的等级合计是否恰好为9星
function c55749927.spcheck(g)
	return g:GetSum(Card.GetLevel)==9
end
-- 效果处理：根据发动时选择的op分支执行除外+可选破坏，或破坏「罗兰」+卡组特召+战士族特召自肃
function c55749927.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if e:GetLabel()==0 then
		-- 提示玩家选择要除外的装备魔法卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 从自己场上·墓地选择1张不受王家长眠之谷影响的装备魔法卡
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c55749927.rmfilter),tp,LOCATION_GRAVE+LOCATION_ONFIELD,0,1,1,nil)
		local exc=nil
		if e:IsHasType(EFFECT_TYPE_ACTIVATE) then exc=e:GetHandler() end
		-- 将所选装备魔法卡表侧除外，并确认除外成功
		if g:GetCount()>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT)~=0
			-- 检查场上是否存在除此卡自身以外可破坏的卡
			and Duel.IsExistingMatchingCard(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,exc)
			-- 询问玩家是否要选场上1张卡破坏
			and Duel.SelectYesNo(tp,aux.Stringid(55749927,2)) then  --"是否选卡破坏？"
			-- 中断当前效果，使之后的破坏处理与除外不同时发生
			Duel.BreakEffect()
			-- 提示玩家选择要破坏的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
			-- 从双方场上（排除正在发动的此卡自身）选择1张卡
			local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,exc)
			-- 高亮显示被选为破坏对象的卡
			Duel.HintSelection(g)
			-- 以效果破坏所选的场上1张卡
			Duel.Destroy(g,REASON_EFFECT)
		end
	else
		-- 重新获取卡组中满足条件的战士族·炎属性怪兽组
		local g=Duel.GetMatchingGroup(c55749927.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
		-- 提示玩家选择要破坏的「罗兰」怪兽
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 从自己怪兽区选择1只表侧表示的「罗兰」怪兽（校验其离场后可凑出9星）
		local dg=Duel.SelectMatchingCard(tp,c55749927.desfilter,tp,LOCATION_MZONE,0,1,1,nil,tp,g)
		if dg:GetCount()>0 then
			-- 高亮显示被选为破坏对象的「罗兰」怪兽
			Duel.HintSelection(dg)
			-- 以效果破坏所选的「罗兰」怪兽，并确认破坏成功
			if Duel.Destroy(dg,REASON_EFFECT)~=0 then
				-- 获取破坏后自己场上可用的怪兽区数量，最多取3格
				local ft=math.min((Duel.GetLocationCount(tp,LOCATION_MZONE)),3)
				-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
				if ft>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
				-- 再次获取卡组中满足条件的战士族·炎属性怪兽组
				g=Duel.GetMatchingGroup(c55749927.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
				if ft>0 and g:CheckWithSumEqual(Card.GetLevel,9,1,ft) then
					-- 中断当前效果，使之后的特殊召唤与破坏不同时发生
					Duel.BreakEffect()
					-- 提示玩家选择要特殊召唤的怪兽
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
					local sg=g:SelectSubGroup(tp,c55749927.spcheck,false,1,ft)
					if sg then
						local tc=sg:GetFirst()
						-- 遍历所选的卡组怪兽组逐一进行分解特殊召唤
						for tc in aux.Next(sg) do
							-- 以表侧守备表示分解特殊召唤当前怪兽（效果不完整，需配合SpecialSummonComplete）
							if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE) then
								-- 效果无效
								local e1=Effect.CreateEffect(c)
								e1:SetType(EFFECT_TYPE_SINGLE)
								e1:SetCode(EFFECT_DISABLE)
								e1:SetReset(RESET_EVENT+RESETS_STANDARD)
								tc:RegisterEffect(e1)
								-- 效果无效
								local e2=Effect.CreateEffect(c)
								e2:SetType(EFFECT_TYPE_SINGLE)
								e2:SetCode(EFFECT_DISABLE_EFFECT)
								e2:SetValue(RESET_TURN_SET)
								e2:SetReset(RESET_EVENT+RESETS_STANDARD)
								tc:RegisterEffect(e2)
							end
						end
						-- 完成所有分解特殊召唤步骤并统一触发召唤成功时点
						Duel.SpecialSummonComplete()
					end
				end
			end
		end
		-- 这个效果的发动后，直到下次的自己回合的结束时自己不是战士族怪兽不能特殊召唤。
		local e3=Effect.CreateEffect(e:GetHandler())
		e3:SetType(EFFECT_TYPE_FIELD)
		e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
		e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e3:SetTargetRange(1,0)
		e3:SetTarget(c55749927.splimit)
		-- 判断当前是否为自己回合，若是则自肃持续2次自己结束阶段，否则持续1次自己结束阶段
		if Duel.GetTurnPlayer()==tp then
			e3:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN,2)
		else
			e3:SetReset(RESET_PHASE+PHASE_END+RESET_SELF_TURN)
		end
		-- 对tp玩家注册战士族以外不能特殊召唤的自肃效果
		Duel.RegisterEffect(e3,tp)
	end
end
-- 自肃过滤函数：禁止特殊召唤非战士族怪兽
function c55749927.splimit(e,c)
	return not c:IsRace(RACE_WARRIOR)
end
