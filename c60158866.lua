--不朽の七皇
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：可以以自己场上1只「No.101」～「No.107」其中任意种的「No.」超量怪兽或者有那怪兽在作为超量素材中的超量怪兽为对象，从以下效果选择1个发动。
-- ●选持有作为对象的怪兽的攻击力以下的攻击力的对方场上1只怪兽，那个效果直到回合结束时无效。
-- ●作为对象的怪兽的超量素材全部取除。那之后，可以从自己墓地选1只「No.」超量怪兽特殊召唤。
function c60158866.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：可以以自己场上1只「No.101」～「No.107」其中任意种的「No.」超量怪兽或者有那怪兽在作为超量素材中的超量怪兽为对象，从以下效果选择1个发动。●选持有作为对象的怪兽的攻击力以下的攻击力的对方场上1只怪兽，那个效果直到回合结束时无效。●作为对象的怪兽的超量素材全部取除。那之后，可以从自己墓地选1只「No.」超量怪兽特殊召唤。（含卡名1回合1次的使用次数限制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,60158866)
	e2:SetTarget(c60158866.target)
	e2:SetOperation(c60158866.operation)
	c:RegisterEffect(e2)
end
-- 定义过滤函数：判断卡片是否为编号在 101～107 之间的「No.」（0x48）超量怪兽。
function c60158866.filter(c)
	-- 调用 aux.GetXyzNumber 获取该卡的「No.」编号（非「No.」卡返回 nil）。
	local no=aux.GetXyzNumber(c)
	return no and no>=101 and no<=107 and c:IsSetCard(0x48) and c:IsType(TYPE_XYZ)
end
-- 定义对象怪兽过滤函数：要求卡片本身是超量怪兽，且自身满足 No.101～107 条件，或其超量素材中包含满足该条件的怪兽。
function c60158866.cfilter(c)
	if not c:IsType(TYPE_XYZ) then return false end
	if c60158866.filter(c) then return true end
	local g=c:GetOverlayGroup()
	return g:IsExists(c60158866.filter,1,nil)
end
-- 定义无效目标过滤函数：要求卡片为表侧表示且未被无效的效果怪兽，并且攻击力在指定值（对象怪兽的攻击力）以下。
function c60158866.disfilter(c,atk)
	-- 结合 aux.NegateMonsterFilter 与 c:IsAttackBelow(atk)，筛选可被无效且攻击力不超过对象怪兽的怪兽。
	return aux.NegateMonsterFilter(c) and c:IsAttackBelow(atk)
end
-- 定义①效果的 target 函数：取自己场上1只符合条件的超量怪兽为对象，并根据场上与素材情况让玩家选择第1个（效果无效）或第2个（取除素材并从墓地特召）选项，同时动态设置 Category。【真实脚本缺陷】选择第2个分支（s==1）时仅设置 e:SetCategory(CATEGORY_SPECIAL_SUMMON)，漏设 CATEGORY_GRAVE_SPSUMMON 且未调用 SetOperationInfo 标注 LOCATION_GRAVE，导致《屋敷童》《闭锁世界的冥神》等检测墓地特殊召唤的效果无法连锁（YGO265）；此外选择第1个分支（s==0）时将 Category 设为 0，未包含 CATEGORY_DISABLE。
function c60158866.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c60158866.cfilter(chkc) end
	-- 发动条件检查：确认自己怪兽区至少有1只符合条件的超量怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(c60158866.cfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向自己玩家发送提示消息：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 选择自己怪兽区1只符合 cfilter 条件的超量怪兽作为当前效果的对象。
	local g=Duel.SelectTarget(tp,c60158866.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g:GetFirst()
	local s=0
	-- 检查第1个选项是否满足发动前提：对方怪兽区是否存在攻击力在对象怪兽攻击力以下且可被无效的效果怪兽。
	local b1=Duel.IsExistingMatchingCard(c60158866.disfilter,tp,0,LOCATION_MZONE,1,nil,tc:GetAttack())
	local b2=tc:GetOverlayGroup():GetCount()>0
	if b1 and not b2 then
		-- 当仅第1个选项可用时，弹窗确认选择「效果无效」（s=0）。
		s=Duel.SelectOption(tp,aux.Stringid(60158866,0))  --"效果无效"
	end
	if not b1 and b2 then
		-- 当仅第2个选项可用时，弹窗确认选择「特殊召唤」（s=1，+1 偏移以统一分支编号）。
		s=Duel.SelectOption(tp,aux.Stringid(60158866,1))+1  --"特殊召唤"
	end
	if b1 and b2 then
		-- 当两个选项均可用时，让玩家在「效果无效」（s=0）与「特殊召唤」（s=1）之间选择其一。
		s=Duel.SelectOption(tp,aux.Stringid(60158866,0),aux.Stringid(60158866,1))  --"效果无效/特殊召唤"
	end
	e:SetLabel(s)
	if s==0 then
		e:SetCategory(0)
	else
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
	end
end
-- 定义①效果的 operation 函数：根据发动时记录的选项 s 执行对应处理；s==0 时对象若变成里侧则不处理（符合官方 FAQ fid=23425），否则选对方1只攻击力以下怪兽无效其效果至回合结束；s==1 时取除对象全部超量素材（对象变里侧仍可处理，符合 fid=23425），那之后可从自己墓地非取对象特殊召唤1只「No.」超量怪兽。
function c60158866.operation(e,tp,eg,ep,ev,re,r,rp)
	local s=e:GetLabel()
	-- 取得当前连锁中选定的对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if s==0 then
		if not tc:IsRelateToEffect(e) or tc:IsFacedown() then return end
		-- 收集对方怪兽区中所有攻击力在对象怪兽当前攻击力以下且可被无效的效果怪兽。
		local sg=Duel.GetMatchingGroup(c60158866.disfilter,tp,0,LOCATION_MZONE,nil,tc:GetAttack())
		if sg:GetCount()>0 then
			-- 向自己玩家发送提示消息：请选择要无效的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
			local sc=sg:Select(tp,1,1,nil):GetFirst()
			if sc and not sc:IsImmuneToEffect(e) then
				-- 无效与所选怪兽 sc 相关的连锁效果（在变里侧等重置条件发生前有效）。
				Duel.NegateRelatedChain(sc,RESET_TURN_SET)
				-- 选持有作为对象的怪兽的攻击力以下的攻击力的对方场上1只怪兽，那个效果直到回合结束时无效（赋予不可被无效的 EFFECT_DISABLE）。
				local e1=Effect.CreateEffect(e:GetHandler())
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				sc:RegisterEffect(e1)
				-- 选持有作为对象的怪兽的攻击力以下的攻击力的对方场上1只怪兽，那个效果直到回合结束时无效（赋予不可被无效的 EFFECT_DISABLE_EFFECT，含 RESET_TURN_SET）。
				local e2=Effect.CreateEffect(e:GetHandler())
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				sc:RegisterEffect(e2)
			end
		end
	end
	if s==1 then
		if tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
			local og=tc:GetOverlayGroup()
			-- 确认对象怪兽仍有超量素材，并以效果为原因将全部超量素材送去墓地（取除）。
			if og:GetCount()>0 and Duel.SendtoGrave(og,REASON_EFFECT)>0
				-- 检查自己主要怪兽区是否至少有1个空位可供特殊召唤。
				and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 检查自己墓地是否存在至少1只满足 spfilter 且不受王家长眠之谷影响的「No.」超量怪兽。
				and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(c60158866.spfilter),tp,LOCATION_GRAVE,0,1,nil,e,tp)
				-- 询问玩家是否要从自己墓地选1只「No.」超量怪兽特殊召唤。
				and Duel.SelectYesNo(tp,aux.Stringid(60158866,2)) then  --"是否从墓地选「No.」超量怪兽特殊召唤？"
				-- 向自己玩家发送提示消息：请选择要特殊召唤的卡。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				-- 从自己墓地非取对象选择1只不受王家长眠之谷影响的「No.」超量怪兽。
				local ng=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c60158866.spfilter),tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
				if ng:GetCount()>0 then
					-- 中断当前效果，使「取除超量素材」与「从墓地特殊召唤」视为不同时处理（符合「那之后」的文本及官方 FAQ）。
					Duel.BreakEffect()
					-- 【真实脚本缺陷 / YGO265】此处为发动型效果处理中的非取对象从墓地特殊召唤，但 c60158866.target 在 s==1 分支未声明 CATEGORY_GRAVE_SPSUMMON，也未调用 Duel.SetOperationInfo 标注 LOCATION_GRAVE（仅写了 e:SetCategory(CATEGORY_SPECIAL_SUMMON)）。实际影响：《屋敷童》《闭锁世界的冥神》等连锁墓地特殊召唤的效果无法对此发动进行连锁（参见官方 FAQ fid=23215）。正确思路：在 s==1 分支中设置 e:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON) 并补充 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)。
					Duel.SpecialSummon(ng,0,tp,tp,false,false,POS_FACEUP)
				end
			end
		end
	end
end
-- 定义墓地特召过滤函数：判断卡片是否为「No.」（0x48）超量怪兽且能够通过此效果正常特殊召唤。
function c60158866.spfilter(c,e,tp)
	return c:IsType(TYPE_XYZ) and c:IsSetCard(0x48) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
