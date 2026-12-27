--ヌメロン・ウォール
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：「源数之壁」以外的卡不在自己场上存在的场合，把手卡·场上的这张卡送去墓地才能发动。从手卡·卡组选1张「源数网络」发动。这个效果在对方回合也能发动。
-- ②：自己受到战斗伤害时才能发动。这张卡从手卡特殊召唤，那次伤害步骤结束后战斗阶段结束。
function c42352091.initial_effect(c)
	-- 记录卡面记述的相关卡号：「源数之壁」（42352091）与「源数网络」（41418852）
	aux.AddCodeList(c,42352091,41418852)
	-- ①：「源数之壁」以外的卡不在自己场上存在的场合，把手卡·场上的这张卡送去墓地才能发动。从手卡·卡组选1张「源数网络」发动。这个效果在对方回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(42352091,0))
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,42352091)
	e1:SetCondition(c42352091.actcon)
	e1:SetCost(c42352091.actcost)
	e1:SetTarget(c42352091.acttg)
	e1:SetOperation(c42352091.actop)
	c:RegisterEffect(e1)
	-- ②：自己受到战斗伤害时才能发动。这张卡从手卡特殊召唤，那次伤害步骤结束后战斗阶段结束。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(42352091,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DAMAGE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e2:SetRange(LOCATION_HAND)
	e2:SetCondition(c42352091.spcon)
	e2:SetTarget(c42352091.sptg)
	e2:SetOperation(c42352091.spop)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选表侧表示的「源数之壁」
function c42352091.confilter(c)
	return c:IsFaceup() and c:IsCode(42352091)
end
-- ①效果的发动条件函数：确认自己场上不存在「源数之壁」以外的卡
function c42352091.actcon(e,tp,eg,ep,ev,re,r,rp)
	-- 统计自己场上表侧表示的「源数之壁」数量
	local ct1=Duel.GetMatchingGroupCount(c42352091.confilter,tp,LOCATION_ONFIELD,0,nil)
	-- 统计自己场上全部卡片的数量
	local ct2=Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)
	return ct1==ct2
end
-- ①效果的发动代价函数：把手卡或场上的这张卡送去墓地
function c42352091.actcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 将这张卡以代价原因送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤函数：筛选可发动的「源数网络」
function c42352091.actfilter(c,tp)
	return c:IsCode(41418852) and c:GetActivateEffect():IsActivatable(tp,true,true)
end
-- ①效果的发动检测函数：检查手卡·卡组是否存在可发动的「源数网络」，并记录当前阶段是否尚无操作
function c42352091.acttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡·卡组是否存在至少1张可发动的「源数网络」
	if chk==0 then return Duel.IsExistingMatchingCard(c42352091.actfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,tp) end
	-- 记录当前阶段是否尚未进行过操作，供后续处理时临时标记时点使用
	if not Duel.CheckPhaseActivity() then e:SetLabel(1) else e:SetLabel(0) end
end
-- ①效果的处理函数：从手卡·卡组选1张「源数网络」并作为场地魔法直接发动（必要时先按规则送墓原有场地）
function c42352091.actop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要操作的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 若处于阶段开始时且无操作，临时设置标识效果（15248873）以绕过部分场地发动限制检查
	if e:GetLabel()==1 then Duel.RegisterFlagEffect(tp,15248873,RESET_CHAIN,0,1) end
	-- 让玩家从手卡·卡组选择1张可发动的「源数网络」
	local g=Duel.SelectMatchingCard(tp,c42352091.actfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,tp)
	-- 重置临时标识效果（15248873）
	Duel.ResetFlagEffect(tp,15248873)
	local tc=g:GetFirst()
	if tc then
		local te=tc:GetActivateEffect()
		-- 若处于阶段开始时且无操作，再次临时设置标识效果（15248873）（注：紧接着下一行即被重置，属于冗余逻辑）
		if e:GetLabel()==1 then Duel.RegisterFlagEffect(tp,15248873,RESET_CHAIN,0,1) end
		-- 重置临时标识效果（15248873）
		Duel.ResetFlagEffect(tp,15248873)
		-- 获取自己场地区域当前存在的卡
		local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
		if fc then
			-- 按规则将自己场地区域原有的场地魔法送去墓地
			Duel.SendtoGrave(fc,REASON_RULE)
			-- 中断效果处理，使送墓原有场地与放置新场地视为不同时处理
			Duel.BreakEffect()
		end
		-- 将选中的「源数网络」以表侧表示移动到自己场地区域并立即适用其效果
		Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
		te:UseCountLimit(tp,1,true)
		local tep=tc:GetControler()
		local cost=te:GetCost()
		if cost then cost(te,tep,eg,ep,ev,re,r,rp,1) end
		-- 触发场地魔法发动事件（4179255）
		Duel.RaiseEvent(tc,4179255,te,0,tp,tp,Duel.GetCurrentChain())
	end
end
-- ②效果的发动条件函数：判断自己（ep==tp）是否受到了战斗伤害（REASON_BATTLE）
function c42352091.spcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and bit.band(r,REASON_BATTLE)~=0
end
-- ②效果的发动检测函数：检查自己主要怪兽区是否有空位且这张卡可以从手卡特殊召唤
function c42352091.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己主要怪兽区是否有空位，且这张卡可以从手卡特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记效果处理信息：将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end
-- ②效果的处理函数：将这张卡特殊召唤，并在伤害步骤结束时注册跳过剩余战斗阶段的全局效果
function c42352091.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上，若成功则注册后续效果
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 那次伤害步骤结束后战斗阶段结束。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_DAMAGE_STEP_END)
		e1:SetOperation(c42352091.skipop)
		-- 【脚本缺陷 YGO334】e1 是通过 Duel.RegisterEffect 注册的全局效果，其 SetReset 包含无效的 RESET_EVENT+RESETS_STANDARD。ocgcore 对全局效果仅响应 RESET_PHASE / RESET_CHAIN，RESET_EVENT 部分会被引擎直接忽略（此处仍会在 PHASE_DAMAGE 结束时正常重置，不会永久泄漏）。应精简为 e1:SetReset(RESET_PHASE+PHASE_DAMAGE)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE)
		-- 将结束战斗阶段的全局持续效果注册给当前玩家
		Duel.RegisterEffect(e1,tp)
	end
end
-- 跳过战斗阶段的操作函数
function c42352091.skipop(e,tp,eg,ep,ev,re,r,rp)
	-- 跳过回合玩家的战斗阶段，直至战斗步骤结束
	Duel.SkipPhase(Duel.GetTurnPlayer(),PHASE_BATTLE,RESET_PHASE+PHASE_BATTLE_STEP,1)
end
