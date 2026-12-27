--スカーレッド・コクーン
-- 效果：
-- ①：以自己场上1只龙族同调怪兽为对象才能把这张卡发动。这张卡当作装备卡使用给那只怪兽装备。
-- ②：用这张卡的效果把这张卡装备的怪兽和对方怪兽进行战斗的场合，直到那次伤害步骤结束时对方场上的全部表侧表示怪兽的效果无效化。
-- ③：这张卡被送去墓地的回合的结束阶段，以自己墓地1只「红莲魔龙」为对象才能发动。那只怪兽特殊召唤。
function c2542230.initial_effect(c)
	-- 注册卡片记载的卡名列表：记录「红莲魔龙」（70902743）
	aux.AddCodeList(c,70902743)
	-- ①：以自己场上1只龙族同调怪兽为对象才能把这张卡发动。这张卡当作装备卡使用给那只怪兽装备。（并附加②装备期间的效果无效化）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCost(c2542230.cost)
	e1:SetTarget(c2542230.target)
	e1:SetOperation(c2542230.activate)
	c:RegisterEffect(e1)
	-- 记录这张卡被送去墓地的回合信息，供③效果在结束阶段判定发动条件
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetOperation(c2542230.regop)
	c:RegisterEffect(e2)
	-- ③：这张卡被送去墓地的回合的结束阶段，以自己墓地1只「红莲魔龙」为对象才能发动。那只怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(2542230,0))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetHintTiming(TIMING_END_PHASE)
	e3:SetCountLimit(1)
	e3:SetCondition(c2542230.spcon)
	e3:SetTarget(c2542230.sptg)
	e3:SetOperation(c2542230.spop)
	c:RegisterEffect(e3)
end
-- 陷阱卡当作装备卡使用的发动准备：记录连锁ID，注册本连锁内留场效果及连锁被无效时取消留场的监听效果
function c2542230.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 获取当前连锁的唯一ID
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	-- 给这张卡注册单卡留场效果（EFFECT_REMAIN_FIELD），使其在发动处理期间留在场上不直接送墓
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_REMAIN_FIELD)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetReset(RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 注册连锁被无效时的监听效果：若本卡发动的连锁被无效，则调用CancelToGrave(false)使这张卡正常送墓
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_DISABLED)
	e2:SetOperation(c2542230.tgop)
	e2:SetLabel(cid)
	e2:SetReset(RESET_CHAIN)
	-- 向当前玩家注册连锁监听效果e2
	Duel.RegisterEffect(e2,tp)
end
-- 连锁无效监听的处理函数：若被无效的连锁ID与本卡发动时记录的ID一致且本卡仍与该连锁相关联，则取消留场
function c2542230.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取被无效连锁ev的连锁ID
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid~=e:GetLabel() then return end
	if e:GetOwner():IsRelateToChain(ev) then
		e:GetOwner():CancelToGrave(false)
	end
end
-- 筛选函数：判定怪兽是否为表侧表示的龙族同调怪兽
function c2542230.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO)
end
-- ①效果的目标函数：检查代价已校验且自己怪兽区存在可成为对象的龙族同调怪兽
function c2542230.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c2542230.filter(chkc) end
	if chk==0 then return e:IsCostChecked()
		-- 发动前检测自己怪兽区是否存在至少1只满足filter条件且可取对象的龙族同调怪兽
		and Duel.IsExistingTarget(c2542230.filter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动玩家发送提示信息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 选择自己怪兽区1只龙族同调怪兽作为装备对象
	Duel.SelectTarget(tp,c2542230.filter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置当前连锁的操作信息为装备效果，对象为本卡自身
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：将本卡装备给对象怪兽，动态注册装备对象限制与战斗时无效对方怪兽的②效果；若对象失效则取消留场送墓
function c2542230.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsLocation(LOCATION_SZONE) then return end
	if not c:IsRelateToEffect(e) or c:IsStatus(STATUS_LEAVE_CONFIRMED) then return end
	-- 获取当前连锁的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将本卡作为装备卡装备给对象怪兽tc
		Duel.Equip(tp,c,tc)
		-- 限定这张卡只能装备给当前装备对象或自己场上的龙族同调怪兽
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(c2542230.eqlimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		-- ②：用这张卡的效果把这张卡装备的怪兽和对方怪兽进行战斗的场合，直到那次伤害步骤结束时对方场上的全部表侧表示怪兽的效果无效化。【脚本缺陷/YGO398】discon未检查攻击对象是否为对方怪兽，直接攻击时也会误触发
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetRange(LOCATION_SZONE)
		e2:SetTargetRange(0,LOCATION_MZONE)
		e2:SetCondition(c2542230.discon)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e2)
		-- 手动刷新场上受到本卡影响的卡片的无效状态
		Duel.AdjustInstantly(c)
	else
		c:CancelToGrave(false)
	end
end
-- 装备对象限制函数：允许继续装备当前对象，或装备给控制者场上其他龙族同调怪兽
function c2542230.eqlimit(e,c)
	return e:GetHandler():GetEquipTarget()==c
		or c:IsControler(e:GetHandlerPlayer()) and c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO)
end
-- ②效果的适用条件函数：判定装备怪兽是否正在进行战斗。【脚本缺陷/YGO398+YGO330】缺少攻击对象非空判断与ec判空，直接攻击时误触发无效效果
function c2542230.discon(e)
	local ec=e:GetHandler():GetEquipTarget()
	-- 判定当前攻击或被攻击的怪兽是否为装备对象ec。【脚本缺陷/YGO398】卡文要求「和对方怪兽进行战斗」，此处仅判断Duel.GetAttacker()==ec or Duel.GetAttackTarget()==ec，未检查Duel.GetAttackTarget()~=nil（或ec:GetBattleTarget()），导致装备怪兽直接攻击时（攻击对象为nil）也会误触发并无效对方场上全部表侧表示怪兽效果；【防御性提醒/YGO330】ec未判空直接与GetAttackTarget()比较，若ec为nil且直接攻击，Lua求值nil==nil恒为true（虽本卡装备后动态注册通常不触发，仍建议改写为ec and (ec==Duel.GetAttacker() and Duel.GetAttackTarget()~=nil or ec==Duel.GetAttackTarget())）
	return Duel.GetAttacker()==ec or Duel.GetAttackTarget()==ec
end
-- 送墓监听处理函数：为本卡注册持续到本回合结束阶段的FlagEffect，标记本回合已被送去墓地
function c2542230.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:RegisterFlagEffect(2542230,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- ③效果的发动条件函数：判定本卡是否带有本回合送墓标记且当前处于结束阶段
function c2542230.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查本卡存在送墓标记（2542230）且当前阶段为结束阶段
	return c:GetFlagEffect(2542230)~=0 and Duel.GetCurrentPhase()==PHASE_END
end
-- ③效果的筛选函数：判定墓地怪兽是否为「红莲魔龙」（70902743）且可特殊召唤
function c2542230.spfilter(c,e,tp)
	return c:IsCode(70902743) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标函数：检查怪兽区有空位且自己墓地存在可取对象的「红莲魔龙」
function c2542230.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c2542230.spfilter(chkc,e,tp) end
	-- 检查自己怪兽区域是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检测自己墓地是否存在至少1只满足spfilter条件且可取对象的「红莲魔龙」
		and Duel.IsExistingTarget(c2542230.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家发送提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 选择自己墓地1只「红莲魔龙」作为特殊召唤对象
	local g=Duel.SelectTarget(tp,c2542230.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息为特殊召唤，对象为所选卡片组g，数量为1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的处理函数：若对象怪兽仍与效果保持联系，将其特殊召唤到自己场上
function c2542230.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
