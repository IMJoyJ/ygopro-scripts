--BF－極光のアウロラ
-- 效果：
-- 这张卡不能通常召唤。把自己场上表侧表示存在的1只名字带有「黑羽」的调整和1只调整以外的怪兽从游戏中除外的场合才能特殊召唤。1回合1次，可以从自己的额外卡组把1只名字带有「黑羽」的同调怪兽从游戏中除外，直到结束阶段时当作和那只怪兽同名卡使用，得到相同的攻击力和效果。
function c4068622.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。把自己场上表侧表示存在的1只名字带有「黑羽」的调整和1只调整以外的怪兽从游戏中除外的场合才能特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c4068622.spcon)
	e1:SetTarget(c4068622.sptg)
	e1:SetOperation(c4068622.spop)
	c:RegisterEffect(e1)
	-- 1回合1次，可以从自己的额外卡组把1只名字带有「黑羽」的同调怪兽从游戏中除外，直到结束阶段时当作和那只怪兽同名卡使用，得到相同的攻击力和效果。（注：filter漏检TYPE_SYNCHRO，SetOperationInfo数量误填0）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(4068622,0))  --"获得怪物效果"
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c4068622.target)
	e2:SetOperation(c4068622.operation)
	c:RegisterEffect(e2)
	-- 这张卡不能通常召唤，且只能通过自身记载的特殊召唤方式特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e3:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为永远返回false，禁止通过自身手续以外的方式特殊召唤。
	e3:SetValue(aux.FALSE)
	c:RegisterEffect(e3)
end
-- 定义特殊召唤手续素材的基础过滤函数：要求卡片为表侧表示且可作为代价除外。
function c4068622.spfilter(c)
	return c:IsFaceup() and c:IsAbleToRemoveAsCost()
end
-- 定义第一种素材过滤函数：要求卡片名带有「黑羽」(0x33)且为调整怪兽。
function c4068622.spfilter1(c)
	return c:IsSetCard(0x33) and c:IsType(TYPE_TUNER)
end
-- 定义第二种素材过滤函数：要求是调整以外的怪兽。
function c4068622.spfilter2(c)
	return not c:IsType(TYPE_TUNER)
end
-- 定义2只素材组合的合法性校验函数：校验除外后是否有可用怪兽区空位，并满足1只「黑羽」调整和1只非调整的组合。
function c4068622.fselect(g,tp)
	-- 检查卡片组g离场除外后我方仍有可用怪兽区空位，且g中的2张卡分别满足spfilter1与spfilter2。
	return aux.mzctcheck(g,tp) and aux.gffcheck(g,c4068622.spfilter1,nil,c4068622.spfilter2,nil)
end
-- 判断这张卡能否通过自身手续从手卡特殊召唤：检查自己怪兽区是否存在满足组合条件的2只素材。
function c4068622.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 获取自己怪兽区域中符合表侧表示且可作为代价除外条件的怪兽组。
	local g=Duel.GetMatchingGroup(c4068622.spfilter,tp,LOCATION_MZONE,0,nil)
	return g:CheckSubGroup(c4068622.fselect,2,2,tp)
end
-- 让控制者从可选素材中选择满足组合条件的2只怪兽并暂存至LabelObject，取消选择则返回false。
function c4068622.sptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
	-- 获取自己怪兽区域中符合表侧表示且可作为代价除外条件的怪兽组。
	local g=Duel.GetMatchingGroup(c4068622.spfilter,tp,LOCATION_MZONE,0,nil)
	-- 向控制者显示选择提示信息：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local sg=g:SelectSubGroup(tp,c4068622.fselect,true,2,2,tp)
	if sg then
		sg:KeepAlive()
		e:SetLabelObject(sg)
		return true
	else return false end
end
-- 将暂存的2只素材怪兽除外以完成特殊召唤手续，随后释放该卡片组。
function c4068622.spop(e,tp,eg,ep,ev,re,r,rp,c)
	local g=e:GetLabelObject()
	-- 以特殊召唤原因将所选的2只怪兽表侧除外。
	Duel.Remove(g,POS_FACEUP,REASON_SPSUMMON)
	g:DeleteGroup()
end
-- 定义②效果的除外过滤函数：检查卡名带有「黑羽」(0x33)且可除外。【真实缺陷】漏写了c:IsType(TYPE_SYNCHRO)校验，与卡文限定的「黑羽」同调怪兽不符，若额外卡组存在非同调「黑羽」怪兽会被错误允许除外。
function c4068622.filter(c)
	return c:IsSetCard(0x33) and c:IsAbleToRemove()
end
-- ②效果的发动条件校验与连锁操作信息设置：确认额外卡组有可选卡并登记除外信息。
function c4068622.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：确认自己额外卡组至少存在1张满足filter条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c4068622.filter,tp,LOCATION_EXTRA,0,1,nil) end
	-- 设置连锁操作信息：预计从自己额外卡组除外卡片。【轻微缺陷】第4参数预计数量写了0，实际必定除外1张，建议改为1。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_EXTRA)
end
-- ②效果处理：从自己额外卡组选1只符合条件的怪兽表侧除外，将自身卡名、原本攻击力和效果替换为该怪兽直至结束阶段，并注册结束阶段复位效果。
function c4068622.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向控制者显示选择提示信息：请选择要除外的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让控制者从自己额外卡组选择1张满足filter条件的卡（因filter漏检TYPE_SYNCHRO，非同调「黑羽」可能被误选）。
	local g=Duel.SelectMatchingCard(tp,c4068622.filter,tp,LOCATION_EXTRA,0,1,1,nil)
	local tc=g:GetFirst()
	local c=e:GetHandler()
	-- 确认已选到卡、自身表侧表示且仍与效果关联，并成功将所选怪兽表侧除外。
	if tc and c:IsFaceup() and c:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)>0 then
		local code=tc:GetOriginalCode()
		local ba=tc:GetBaseAttack()
		-- 直到结束阶段时当作和那只怪兽同名卡使用
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetCode(EFFECT_CHANGE_CODE)
		e1:SetValue(code)
		c:RegisterEffect(e1)
		-- 得到相同的攻击力（按官方裁定作为原本攻击力适用）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		-- 【误报】YGO401不成立：官方FAQ 23921（直接点名「BF－極光のアウロラ」）明确裁定，本卡获得除外怪兽的卡名、原本攻击力与效果后，即使自身效果被无效化，也不会丢失已获得的卡名、原本攻击力与效果（仅所获效果处于被无效状态），不适用FAQ 18191关于仅自身攻守增减的裁定；因此保留EFFECT_FLAG_CANNOT_DISABLE且不加RESET_DISABLE符合裁定。
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e2:SetLabelObject(e1)
		e2:SetCode(EFFECT_SET_BASE_ATTACK_FINAL)
		e2:SetValue(ba)
		c:RegisterEffect(e2)
		local cid=c:CopyEffect(code,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,1)
		-- 直到结束阶段时（在结束阶段重置复制得到的卡名、原本攻击力与效果）
		local e3=Effect.CreateEffect(c)
		e3:SetDescription(1162)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetCode(EVENT_PHASE+PHASE_END)
		e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e3:SetCountLimit(1)
		e3:SetRange(LOCATION_MZONE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e3:SetLabel(cid)
		e3:SetLabelObject(e2)
		e3:SetOperation(c4068622.rstop)
		c:RegisterEffect(e3)
	end
end
-- 结束阶段复位处理：移除CopyEffect复制的效果，手动重置e1(卡名)与e2(原本攻击力)并向对方提示。注：c:ResetEffect(RESET_DISABLE,RESET_EVENT)属旧版清理写法，可能误重置本卡上其他带RESET_DISABLE的临时效果。
function c4068622.rstop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local cid=e:GetLabel()
	c:ResetEffect(cid,RESET_COPY)
	c:ResetEffect(RESET_DISABLE,RESET_EVENT)
	local e2=e:GetLabelObject()
	local e1=e2:GetLabelObject()
	e1:Reset()
	e2:Reset()
	-- 为这张卡显示被选中的动画效果，提示被重置的对象。
	Duel.HintSelection(Group.FromCards(c))
	-- 向对方玩家提示触发了结束阶段的复位处理描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
