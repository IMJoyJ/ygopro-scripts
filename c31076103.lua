--第一の棺
-- 效果：
-- 在对方的每1个结束阶段时，按照「第二之棺」「第三之棺」的顺序将其中1张卡从自己的手卡·卡组以表侧表示放到自己场上。当其中任意1张离场时，将这些卡全部送去墓地。当自己场上凑齐所有卡时，将这些卡全部送去墓地，从自己的手卡·卡组特殊召唤1只「法老之灵」上场。
function c31076103.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	c:RegisterEffect(e1)
	-- 在对方的每1个结束阶段时，按照「第二之棺」「第三之棺」的顺序将其中1张卡从自己的手卡·卡组以表侧表示放到自己场上。【缺陷提示(YGO382)：operation中MoveToField前缺少not c:IsForbidden()校验，详见第59/65行】
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(31076103,0))  --"放置"
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetCountLimit(1)
	e2:SetCondition(c31076103.condition)
	e2:SetOperation(c31076103.operation)
	c:RegisterEffect(e2)
	-- 当自己场上凑齐所有卡时，将这些卡全部送去墓地，从自己的手卡·卡组特殊召唤1只「法老之灵」上场。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(31076103,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetCountLimit(1)
	e3:SetCondition(c31076103.condition)
	e3:SetCost(c31076103.spcost)
	e3:SetTarget(c31076103.sptg)
	e3:SetOperation(c31076103.spop)
	c:RegisterEffect(e3)
	-- 当「第一之棺」「第二之棺」「第三之棺」中任意1张离场时（此卡在场上期间监听），将自己场上的这些卡全部送去墓地。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetCondition(c31076103.tgcon)
	e4:SetOperation(c31076103.tgop)
	c:RegisterEffect(e4)
	-- 当这张卡「第一之棺」自身离场时，将自己场上的这些卡全部送去墓地。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetCode(EVENT_LEAVE_FIELD)
	e5:SetOperation(c31076103.tgop)
	c:RegisterEffect(e5)
end
-- 结束阶段触发效果的通用条件：当前是对方回合
function c31076103.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是自己（即处于对方回合）
	return Duel.GetTurnPlayer()~=tp
end
-- 定义过滤条件：表侧表示且卡号等于指定值的卡（用于检查「第二之棺」或「第三之棺」是否已在场上）
function c31076103.cfilter1(c,code)
	return c:IsFaceup() and c:IsCode(code)
end
-- 放置效果的处理函数：若魔陷区有空位，按「第二之棺」→「第三之棺」顺序从手卡·卡组选1张以表侧表示放到自己场上
function c31076103.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己魔法与陷阱区域是否还有空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 若自己魔陷区没有表侧表示的「第二之棺」(4081094)，则进入放置「第二之棺」的分支
	if not Duel.IsExistingMatchingCard(c31076103.cfilter1,tp,LOCATION_SZONE,0,1,nil,4081094) then
		-- 向自己弹出提示信息：请选择要表侧表示放到自己场上的卡
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(31076103,2))  --"请选择要表侧表示放到自己场上的卡"
		-- 从自己卡组或手卡中选择1张「第二之棺」(4081094)（注：未过滤not c:IsForbidden()）
		local g=Duel.SelectMatchingCard(tp,Card.IsCode,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,4081094)
		if g:GetCount()>0 then
			-- 【真实脚本缺陷/YGO382】将选中的「第二之棺」以表侧表示直接放到自己魔陷区并适用效果。但筛选和放置前均未校验not c:IsForbidden()，而ocgcore底层Duel.MoveToField不检查STATUS_FORBIDDEN。当受到「禁止令」等禁止宣言卡名的效果影响时，本脚本仍会违规将其置入场上，违背官方裁定（fid=10758）。应在选择过滤条件中加入not c:IsForbidden()。
			Duel.MoveToField(g:GetFirst(),tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		end
	-- 否则若自己魔陷区没有表侧表示的「第三之棺」(78697395)，则进入放置「第三之棺」的分支
	elseif not Duel.IsExistingMatchingCard(c31076103.cfilter1,tp,LOCATION_SZONE,0,1,nil,78697395) then
		-- 向自己弹出提示信息：请选择要表侧表示放到自己场上的卡
		Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(31076103,2))  --"请选择要表侧表示放到自己场上的卡"
		-- 从自己卡组或手卡中选择1张「第三之棺」(78697395)（注：未过滤not c:IsForbidden()）
		local g=Duel.SelectMatchingCard(tp,Card.IsCode,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,78697395)
		if g:GetCount()>0 then
			-- 【真实脚本缺陷/YGO382】将选中的「第三之棺」以表侧表示直接放到自己魔陷区并适用效果。但筛选和放置前均未校验not c:IsForbidden()，而ocgcore底层Duel.MoveToField不检查STATUS_FORBIDDEN。当受到「禁止令」等禁止宣言卡名的效果影响时，本脚本仍会违规将其置入场上，违背官方裁定（fid=10758）。应在选择过滤条件中加入not c:IsForbidden()。
			Duel.MoveToField(g:GetFirst(),tp,tp,LOCATION_SZONE,POS_FACEUP,true)
		end
	end
end
-- 定义代价检查过滤条件：表侧表示、卡号等于指定值且能作为代价送去墓地的卡
function c31076103.cfilter2(c,code)
	return c:IsFaceup() and c:IsCode(code) and c:IsAbleToGraveAsCost()
end
-- 定义送墓代价过滤条件：表侧表示、「第一/第二/第三之棺」之一且能作为代价送去墓地的卡
function c31076103.cfilter3(c)
	return c:IsFaceup() and c:IsCode(31076103,4081094,78697395) and c:IsAbleToGraveAsCost()
end
-- 特殊召唤效果的代价检查：确认自己场上凑齐「第一之棺」「第二之棺」「第三之棺」且都能作为代价送去墓地
function c31076103.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost()
		-- 检查自己魔陷区是否存在表侧表示且能作为代价送去墓地的「第二之棺」(4081094)
		and Duel.IsExistingMatchingCard(c31076103.cfilter2,tp,LOCATION_SZONE,0,1,nil,4081094)
		-- 检查自己魔陷区是否存在表侧表示且能作为代价送去墓地的「第三之棺」(78697395)
		and Duel.IsExistingMatchingCard(c31076103.cfilter2,tp,LOCATION_SZONE,0,1,nil,78697395) end
	-- 获取自己魔陷区中所有表侧表示且可作为代价送墓的「第一/第二/第三之棺」
	local g=Duel.GetMatchingGroup(c31076103.cfilter3,tp,LOCATION_SZONE,0,nil)
	-- 将这些棺材卡全部送去墓地作为发动代价
	Duel.SendtoGrave(g,REASON_COST)
end
-- 特殊召唤效果的目标函数：登记从手卡·卡组特殊召唤1只怪兽的操作信息
function c31076103.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记特殊召唤操作信息：预计从自己手卡·卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- 定义特殊召唤过滤条件：「法老之灵」(25343280)且无视召唤条件可以被特殊召唤
function c31076103.spfilter(c,e,tp)
	return c:IsCode(25343280) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- 特殊召唤效果的处理函数：若有空位则从手卡·卡组特殊召唤1只「法老之灵」并标记完成正规召唤手续
function c31076103.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己主要怪兽区是否还有空位，没有则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己弹出提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组或手卡中选择1只符合条件的「法老之灵」(25343280)
	local g=Duel.SelectMatchingCard(tp,c31076103.spfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,e,tp)
	-- 若成功特殊召唤出该怪兽，则进入完成召唤手续的处理
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,true,false,POS_FACEUP)>0 then
		g:GetFirst():CompleteProcedure()
	end
end
-- 定义离场监听过滤条件：卡号为「第一之棺」「第二之棺」「第三之棺」之一的卡
function c31076103.cfilter4(c)
	return c:IsCode(31076103,4081094,78697395)
end
-- 定义连带送墓过滤条件：表侧表示的「第一之棺」「第二之棺」「第三之棺」之一
function c31076103.cfilter5(c)
	return c:IsFaceup() and c:IsCode(31076103,4081094,78697395)
end
-- 离场监听效果的触发条件：离开场上的卡片组中包含「第一/第二/第三之棺」中的至少1张
function c31076103.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c31076103.cfilter4,1,nil)
end
-- 离场连带送墓的处理函数：将自己魔陷区其余表侧表示的「第一/第二/第三之棺」全部送去墓地
function c31076103.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己魔陷区中所有表侧表示的「第一/第二/第三之棺」
	local g=Duel.GetMatchingGroup(c31076103.cfilter5,tp,LOCATION_SZONE,0,nil)
	-- 以效果原因将这些卡全部送去墓地
	Duel.SendtoGrave(g,REASON_EFFECT)
end
