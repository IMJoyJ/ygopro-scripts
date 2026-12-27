--七皇再生
-- 效果：
-- ①：把自己场上的超量怪兽全部解放，以除外的1只自己的超量怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以从自己墓地的怪兽以及除外的自己怪兽之中选最多有解放的怪兽数量＋1只的「No.101」～「No.107」其中任意种的「No.」超量怪兽在那只特殊召唤的怪兽下面重叠作为超量素材。这张卡发动的回合的结束阶段，双方各自受到自身手卡数量×300伤害。
-- 初始化「七皇再生」的卡片效果。静态诊断 YGO259 为误报：本卡未直接写 0x48（「No.」），但在 c83888009.ovfilter 中通过 aux.GetXyzNumber(c) 封装了「No.」字段判定并筛选 101～107 的编号，逻辑正确。
function c83888009.initial_effect(c)
	-- ①：把自己场上的超量怪兽全部解放，以除外的1只自己的超量怪兽为对象才能发动。那只怪兽特殊召唤。那之后，可以从自己墓地的怪兽以及除外的自己怪兽之中选最多有解放的怪兽数量＋1只的「No.101」～「No.107」其中任意种的「No.」超量怪兽在那只特殊召唤的怪兽下面重叠作为超量素材。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(c83888009.cost)
	e1:SetTarget(c83888009.target)
	e1:SetOperation(c83888009.activate)
	c:RegisterEffect(e1)
end
-- 筛选发动代价所需的表侧表示超量怪兽。
function c83888009.costfilter(c)
	return c:IsType(TYPE_XYZ) and c:IsFaceup()
end
-- 检查怪兽是否可被解放且未处于战斗破坏确定的待离场状态。
function c83888009.filter(c)
	return c:IsReleasable() and not c:IsStatus(STATUS_BATTLE_DESTROYED)
end
-- 发动代价函数：检查自己场上所有表侧表示超量怪兽是否均可解放且解放后有空位，满足时记录数量并全部解放。
function c83888009.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	-- 获取自己怪兽区所有表侧表示的超量怪兽。
	local g=Duel.GetMatchingGroup(c83888009.costfilter,tp,LOCATION_MZONE,0,nil)
	-- 发动合法性检查：确认自己场上存在至少1只表侧表示超量怪兽、这些怪兽全部可解放，且全部解放后怪兽区至少有1个空位。
	if chk==0 then return g:GetCount()>0 and g:FilterCount(c83888009.filter,nil)==g:GetCount() and Duel.GetMZoneCount(tp,g)>0 end
	e:SetLabel(g:GetCount())
	-- 将自己场上的表侧表示超量怪兽全部作为代价解放。
	Duel.Release(g,REASON_COST)
end
-- 筛选除外区可作为对象特殊召唤的自己表侧表示超量怪兽。
function c83888009.spfilter(c,e,tp)
	return c:IsType(TYPE_XYZ) and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 发动目标函数：验证 cost 已通过标签置位后，选择除外区1只自己的表侧表示超量怪兽为对象并登记特殊召唤操作信息。
function c83888009.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsControler(tp) and c83888009.spfilter(chkc,e,tp) end
	if chk==0 then
		if e:GetLabel()==100 then
			e:SetLabel(0)
			-- 检查自己除外区是否存在至少1只可作为对象的表侧表示超量怪兽。
			return Duel.IsExistingTarget(c83888009.spfilter,tp,LOCATION_REMOVED,0,1,nil,e,tp)
		else
			return false
		end
	end
	-- 向己方发送提示信息：请选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己除外区选择1只表侧表示超量怪兽作为本效果的对象。
	local g=Duel.SelectTarget(tp,c83888009.spfilter,tp,LOCATION_REMOVED,0,1,1,nil,e,tp)
	-- 登记本次效果将对所选对象执行特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果处理函数：特殊召唤对象超量怪兽，若成功且墓地或除外区有符合条件的「No.101」～「No.107」超量怪兽，可选择最多解放数量＋1只重叠在其下方作为超量素材。
function c83888009.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否还有空位，若无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 收集自己墓地与除外区中（排除对象自身）不受王家长眠之谷影响且满足条件的「No.101」～「No.107」超量怪兽。
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c83888009.ovfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,tc)
	-- 若对象仍与本效果保持关联，则将其以表侧表示特殊召唤到自己场上。
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)>0
		-- 若特殊召唤成功且存在可重叠的候选怪兽，则询问玩家是否将其重叠为超量素材。
		and g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(83888009,0)) then  --"是否重叠超量素材？"
		-- 插入中断点，使后续重叠超量素材的处理视为与特殊召唤不同时进行。
		Duel.BreakEffect()
		-- 向己方发送提示信息：请选择要作为超量素材的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)  --"请选择要作为超量素材的卡"
		local sg=g:Select(tp,1,e:GetLabel()+1,nil)
		-- 将选中的「No.101」～「No.107」超量怪兽重叠在特殊召唤的怪兽下方作为超量素材。
		Duel.Overlay(tc,sg)
	end
	if e:IsHasType(EFFECT_TYPE_ACTIVATE) then
		-- 这张卡发动的回合的结束阶段，双方各自受到自身手卡数量×300伤害。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetReset(RESET_PHASE+PHASE_END)
		e1:SetOperation(c83888009.damop)
		-- 为发动者注册持续至本回合结束阶段的场地永续触发效果，在结束阶段执行双方伤害处理。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 筛选可作为超量素材的自己墓地或表侧表示除外区的「No.101」～「No.107」超量怪兽。
function c83888009.ovfilter(c)
	-- 调用 aux.GetXyzNumber(c) 获取卡片的「No.」编号（非「No.」卡返回 nil，内部已包含 0x48 字段判定）。
	local no=aux.GetXyzNumber(c)
	return no and no>=101 and no<=107 and c:IsType(TYPE_XYZ) and (c:IsLocation(LOCATION_GRAVE) or c:IsFaceup()) and c:IsCanOverlay()
end
-- 结束阶段伤害处理函数：提示卡片效果后，双方各自受到自身手卡数量×300的效果伤害。
function c83888009.damop(e,tp,eg,ep,ev,re,r,rp)
	-- 播放「七皇再生」的效果发动提示动画（不入连锁）。
	Duel.Hint(HINT_CARD,0,83888009)
	-- 给予自己自身手卡数量×300的效果伤害。
	Duel.Damage(tp,Duel.GetFieldGroupCount(tp,LOCATION_HAND,0)*300,REASON_EFFECT)
	-- 给予对方对方手卡数量×300的效果伤害。
	Duel.Damage(1-tp,Duel.GetFieldGroupCount(1-tp,LOCATION_HAND,0)*300,REASON_EFFECT)
end
