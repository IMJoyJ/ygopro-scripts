--サイバーダーク・インヴェイジョン
-- 效果：
-- ①：1回合1次，可以从以下效果选择1个发动。「电子暗黑侵略」的以下效果1回合各能选择1次。
-- ●以自己场上1只「电子暗黑」效果怪兽为对象才能发动。从自己·对方的墓地选1只龙族·机械族怪兽当作攻击力上升1000的装备卡使用给作为对象的怪兽装备。
-- ●把给机械族怪兽装备的自己场上1张装备卡送去墓地才能发动。选对方场上1张卡破坏。
function c1157683.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	-- ①（选项1）：以自己场上1只「电子暗黑」效果怪兽为对象才能发动。从自己·对方的墓地选1只龙族·机械族怪兽当作攻击力上升1000的装备卡使用给作为对象的怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(1157683,0))  --"装备"
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_SZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,EFFECT_COUNT_CODE_SINGLE)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetTarget(c1157683.eqtg)
	e1:SetOperation(c1157683.eqop)
	c:RegisterEffect(e1)
	-- ①（选项2）：把给机械族怪兽装备的自己场上1张装备卡送去墓地才能发动。选对方场上1张卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1157683,1))  --"破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_SINGLE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCost(c1157683.descost)
	e2:SetTarget(c1157683.destg)
	e2:SetOperation(c1157683.desop)
	c:RegisterEffect(e2)
end
-- 装备对象的过滤条件：自己场上表侧表示的「电子暗黑」（0x4093）效果怪兽，且双方墓地中存在可当作装备卡使用的龙族或机械族怪兽。
function c1157683.eqfilter(c,tp)
	return c:IsSetCard(0x4093) and c:IsFaceup() and c:IsType(TYPE_EFFECT)
		-- 检查自己或对方墓地中是否存在至少1只满足 eqfilter2 条件的龙族或机械族怪兽。
		and Duel.IsExistingMatchingCard(c1157683.eqfilter2,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil)
end
-- 装备卡的过滤条件：龙族或机械族怪兽，且未被禁止（not IsForbidden）。
function c1157683.eqfilter2(c)
	return c:IsRace(RACE_DRAGON+RACE_MACHINE) and not c:IsForbidden()
end
-- ①选项1的对象检查与发动判定：确认本回合未选择过此选项、自己魔陷区有空位且存在合法的「电子暗黑」效果怪兽对象（注意第44行 if chkc 缺少控制者限定）。
function c1157683.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验 if chkc 仅检查了 chkc:IsLocation(LOCATION_MZONE) 与 eqfilter，漏写了 chkc:IsControler(tp)。卡文规定仅限“自己场上”的「电子暗黑」效果怪兽，且同函数第46、50行均为单侧 (tp,LOCATION_MZONE,0)；在发生对象转移效果时，对方场上的表侧「电子暗黑」效果怪兽会被误判为合法对象。应补上 chkc:IsControler(tp)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c1157683.eqfilter(chkc,tp) end
	-- 发动前检查：确认本回合 tp 尚未选择过选项1（标识1157683为0），且自己魔陷区至少有1个空位用于放置装备卡。
	if chk==0 then return Duel.GetFlagEffect(tp,1157683)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认自己怪兽区存在至少1只满足 c1157683.eqfilter 条件的表侧「电子暗黑」效果怪兽可作为对象。
		and Duel.IsExistingTarget(c1157683.eqfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向对方玩家提示自己选择了哪一个选项效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 为玩家 tp 注册回合结束重置的标识效果（1157683），记录本回合已选择过选项1。
	Duel.RegisterFlagEffect(tp,1157683,RESET_PHASE+PHASE_END,0,1)
	-- 向玩家 tp 发出“请选择表侧表示的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家 tp 从自己怪兽区选择1只「电子暗黑」效果怪兽作为对象。
	Duel.SelectTarget(tp,c1157683.eqfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 【脚本缺陷/YGO384】此处调用 Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0) 将第6参数误写为 0 而非 LOCATION_GRAVE（且第5参数仅填 tp，而效果可从双方墓地选择）。全库仅王家长眠之谷（c47355498.discheck）读取 CATEGORY_LEAVE_GRAVE 且严格校验第6参数 v==LOCATION_GRAVE，因此该行属于不会生效的死代码（效果处理时仍靠第59行的 aux.NecroValleyFilter 拦截受王谷影响的卡）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- ①选项1的处理：若魔陷区仍有空位且对象怪兽仍相关联，则从双方墓地选1只龙族·机械族怪兽装备给它，并赋予装备限制与攻击力上升1000的效果。
function c1157683.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时玩家 tp 的魔陷区已没有空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local c=e:GetHandler()
	-- 获取当前连锁的对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 向玩家 tp 发出“请选择要装备的卡”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 让玩家 tp 从自己或对方墓地选择1只不受王家长眠之谷影响的龙族·机械族怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c1157683.eqfilter2),tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
		local ec=g:GetFirst()
		-- 若未选到卡或 Duel.Equip 装备失败，则直接返回不再赋予后续效果。
		if not ec or not Duel.Equip(tp,ec,tc) then return end
		-- 为作为装备卡的怪兽 ec 注册装备限制效果，限定其只能装备给目标怪兽 tc。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c1157683.eqlimit)
		e1:SetLabelObject(tc)
		ec:RegisterEffect(e1)
		-- 为作为装备卡的怪兽 ec 注册装备效果，使装备怪兽的攻击力上升1000。
		local e2=Effect.CreateEffect(ec)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(1000)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		ec:RegisterEffect(e2)
	end
end
-- 装备限制判定函数：仅当待装备对象 c 等于记录的 tc 时返回 true。
function c1157683.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 选项2的代价过滤条件：自己魔陷区表侧表示、正装备给机械族怪兽且能作为代价送去墓地的装备卡。
function c1157683.cfilter(c)
	return c:IsFaceup() and c:GetEquipTarget() and c:GetEquipTarget():IsRace(RACE_MACHINE) and c:IsAbleToGraveAsCost()
end
-- ①选项2的发动代价：选择并把自己场上1张装备给机械族怪兽的装备卡送去墓地。
function c1157683.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认自己魔陷区存在至少1张满足 c1157683.cfilter 条件的装备卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c1157683.cfilter,tp,LOCATION_SZONE,0,1,nil) end
	-- 向玩家 tp 发出“请选择要送去墓地的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家 tp 从自己魔陷区选择1张满足条件的装备卡。
	local g=Duel.SelectMatchingCard(tp,c1157683.cfilter,tp,LOCATION_SZONE,0,1,1,nil)
	-- 将选中的装备卡以代价原因送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①选项2的发动检查与信息设置：确认本回合未选择过选项2且对方场上有卡，并登记破坏操作信息。
function c1157683.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认本回合 tp 尚未选择过选项2（标识1157684为0）。
	if chk==0 then return Duel.GetFlagEffect(tp,1157684)==0
		-- 确认对方场上至少存在1张卡。
		and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向对方玩家提示自己选择了选项2（破坏）效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 为玩家 tp 注册回合结束重置的标识效果（1157684），记录本回合已选择过选项2。
	Duel.RegisterFlagEffect(tp,1157684,RESET_PHASE+PHASE_END,0,1)
	-- 获取对方场上所有的卡组成的卡片组 g，用于设置操作信息。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 设置当前连锁的破坏操作信息，潜在对象为对方场上全体卡 g，预计破坏数量为1。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ①选项2的处理：从对方场上选择1张卡提示对象后将其破坏。
function c1157683.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家 tp 发出“请选择要破坏的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家 tp 从对方场上选择1张卡。
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	if #g>0 then
		-- 向双方玩家展示被选中要破坏的那张卡。
		Duel.HintSelection(g)
		-- 以效果原因破坏选中的对方场上的卡。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
