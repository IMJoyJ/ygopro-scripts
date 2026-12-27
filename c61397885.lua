--幻煌龍の浸渦
-- 效果：
-- 场上有「海」存在的场合，这张卡的发动从手卡也能用。
-- ①：自己场上的怪兽只有通常怪兽的场合，以对方场上1只效果怪兽为对象才能发动。那只怪兽直到回合结束时攻击力·守备力下降1000，效果无效化。
-- ②：把墓地的这张卡除外，以自己场上1只通常怪兽为对象才能发动。从自己的手卡·墓地选1张「幻煌龙」装备魔法卡给那只通常怪兽装备。
function c61397885.initial_effect(c)
	-- 在卡片信息中记录这张卡卡文记载了「海」（22702055）。
	aux.AddCodeList(c,22702055)
	-- ①：自己场上的怪兽只有通常怪兽的场合，以对方场上1只效果怪兽为对象才能发动。那只怪兽直到回合结束时攻击力·守备力下降1000，效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE+CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetHintTiming(TIMING_DAMAGE_STEP,TIMING_DAMAGE_STEP+TIMINGS_CHECK_MONSTER)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c61397885.condition)
	e1:SetTarget(c61397885.target)
	e1:SetOperation(c61397885.activate)
	c:RegisterEffect(e1)
	-- 场上有「海」存在的场合，这张卡的发动从手卡也能用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(61397885,1))  --"适用「幻煌龙的浸涡」的效果来发动"
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
	e2:SetCondition(c61397885.handcon)
	c:RegisterEffect(e2)
	-- ②：把墓地的这张卡除外，以自己场上1只通常怪兽为对象才能发动。从自己的手卡·墓地选1张「幻煌龙」装备魔法卡给那只通常怪兽装备。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(61397885,0))
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_GRAVE)
	-- 将墓地的这张卡除外作为②效果发动的代价。
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(c61397885.eqtg)
	e3:SetOperation(c61397885.eqop)
	c:RegisterEffect(e3)
end
-- 过滤非表侧表示或非通常怪兽的怪兽，用于确认自己场上是否只有通常怪兽。
function c61397885.cfilter(c)
	return c:IsFacedown() or not c:IsType(TYPE_NORMAL)
end
-- ①效果的发动条件判断函数。
function c61397885.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 确认自己怪兽区至少有1只怪兽。
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)>0
		-- 确认自己怪兽区不存在里侧表示或非通常怪兽的怪兽。
		and not Duel.IsExistingMatchingCard(c61397885.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 调用 aux.dscon 限制伤害步骤中只能在伤害计算前发动。
		and aux.dscon(e,tp,eg,ep,ev,re,r,rp)
end
-- 过滤表侧表示的效果怪兽，作为①效果的取对象条件。
function c61397885.mfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- ①效果的对象选择与操作信息设置函数。
function c61397885.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and c61397885.mfilter(chkc) end
	-- 检查对方怪兽区是否存在可成为对象的表侧表示效果怪兽。
	if chk==0 then return Duel.IsExistingTarget(c61397885.mfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择对方场上1只表侧表示效果怪兽作为对象。
	local g=Duel.SelectTarget(tp,c61397885.mfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置本次发动的操作信息为使目标怪兽效果无效化。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- ①效果的处理函数：若目标怪兽仍与本效果相关联且为表侧表示，则直到回合结束时下降其攻守各1000并无效其效果。
function c61397885.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取①效果选择的对方怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 使与该目标怪兽相关的连锁（在变里侧前）无效化。
		Duel.NegateRelatedChain(tc,RESET_TURN_SET)
		-- 那只怪兽直到回合结束时攻击力下降1000（并由下方克隆效果使守备力同样下降1000）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(-1000)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
		-- 那只怪兽直到回合结束时效果无效化（注册 EFFECT_DISABLE）。
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_SINGLE)
		e3:SetCode(EFFECT_DISABLE)
		e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e3)
		-- 那只怪兽直到回合结束时效果无效化（注册 EFFECT_DISABLE_EFFECT，盖放后重置）。
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_SINGLE)
		e4:SetCode(EFFECT_DISABLE_EFFECT)
		e4:SetValue(RESET_TURN_SET)
		e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e4)
	end
end
-- 判断这张卡能否从手卡发动的条件函数。
function c61397885.handcon(e)
	-- 检查场上的场地环境是否为「海」（22702055）。
	return Duel.IsEnvironment(22702055)
end
-- 过滤自己场上符合②效果条件的通常怪兽：必须为表侧表示通常怪兽，且手卡·墓地存在可装备给它的「幻煌龙」装备魔法卡。
function c61397885.efilter(c,tp)
	return c:IsFaceup() and c:IsType(TYPE_NORMAL)
		-- 检查自己手卡或墓地是否存在可装备给该怪兽的「幻煌龙」装备魔法卡。
		and Duel.IsExistingMatchingCard(c61397885.eqfilter,tp,LOCATION_GRAVE+LOCATION_HAND,0,1,nil,c)
end
-- 过滤手卡或墓地中可装备给指定怪兽的「幻煌龙」（0xfa）装备魔法卡。
function c61397885.eqfilter(c,tc)
	return c:IsType(TYPE_EQUIP) and c:IsSetCard(0xfa) and c:CheckEquipTarget(tc)
end
-- ②效果的对象合法性与空位检查函数。
function c61397885.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c61397885.efilter(chkc,tp) end
	-- 检查自己魔法与陷阱区域是否有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区是否存在可成为对象的表侧表示通常怪兽。
		and Duel.IsExistingTarget(c61397885.efilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 提示玩家选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家选择自己场上1只表侧表示通常怪兽作为对象。
	Duel.SelectTarget(tp,c61397885.efilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
end
-- ②效果的处理函数：从自己手卡·墓地选1张「幻煌龙」装备魔法卡装备给对象通常怪兽。
function c61397885.eqop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次检查自己魔法与陷阱区域是否有可用空位，无空位则中止。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	-- 获取②效果选择的通常怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsFacedown() or not tc:IsRelateToEffect(e) then return end
	-- 提示玩家选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己墓地或手卡选择1张满足条件（并经王家长眠之谷过滤）的「幻煌龙」装备魔法卡。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c61397885.eqfilter),tp,LOCATION_GRAVE+LOCATION_HAND,0,1,1,nil,tc)
	local eq=g:GetFirst()
	if eq then
		-- 将选中的「幻煌龙」装备魔法卡装备给对象通常怪兽。【脚本缺陷（YGO382）】eqfilter 缺少 and not c:IsForbidden() 校验；ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，会导致可能从手卡·墓地选中并装备被「禁止令」等禁止的装备魔法卡（违背裁定 fid=14185/14310），应在 eqfilter 中补充 not c:IsForbidden()。
		Duel.Equip(tp,eq,tc)
	end
end
