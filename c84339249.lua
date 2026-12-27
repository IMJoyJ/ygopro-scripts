--守護天霊ロガエス
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上的天使族怪兽的效果发动的场合才能发动。这张卡从手卡特殊召唤。
-- ②：以对方场上1张表侧表示卡和自己场上1只攻击表示怪兽为对象才能发动。那张对方的卡除外，那只自己怪兽变成守备表示。
-- ③：场上的这张卡被战斗·效果破坏的场合，以场上1只怪兽为对象才能发动。这个回合，那只怪兽不会被战斗破坏。
function c84339249.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己场上的天使族怪兽的效果发动的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84339249,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_CUSTOM+84339249)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,84339249)
	e1:SetCondition(c84339249.spcon)
	e1:SetTarget(c84339249.sptg)
	e1:SetOperation(c84339249.spop)
	c:RegisterEffect(e1)
	-- ②：以对方场上1张表侧表示卡和自己场上1只攻击表示怪兽为对象才能发动。那张对方的卡除外，那只自己怪兽变成守备表示。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84339249,1))
	e2:SetCategory(CATEGORY_REMOVE+CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,84339250)
	e2:SetTarget(c84339249.rmtg)
	e2:SetOperation(c84339249.rmop)
	c:RegisterEffect(e2)
	-- ③：场上的这张卡被战斗·效果破坏的场合，以场上1只怪兽为对象才能发动。这个回合，那只怪兽不会被战斗破坏。（注：YGO400提示见第38行诊断）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(84339249,2))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCondition(c84339249.indcon)
	e3:SetTarget(c84339249.indtg)
	e3:SetOperation(c84339249.indop)
	-- 【潜在缺陷/待核实裁定/YGO400】e3为仅施加本回合战阶相关临时效果（EFFECT_INDESTRUCTABLE_BATTLE至回合结束）的可选诱发效果，但indcon/indtg未校验能否进入战斗阶段；官方数据库补充信息(cid=16214)未单独明示③在先攻第1回合/无法进战阶回合/主要阶段2/结束阶段的可发否，按OCG同类纯战斗耐性效果（如《障壁共鸣者》）常见裁定通常不可空发。若核实需补充限制，因本效果可因战斗破坏在战阶内触发，切勿直接用Duel.IsAbleToEnterBP()（会误屏蔽战阶），应使用兼容战阶的aux.bpcon
	c:RegisterEffect(e3)
	if not c84339249.global_check then
		c84339249.global_check=true
		-- 全局注册不入连锁的持续监听效果ge1，用于在任意连锁处理完毕时检测怪兽区天使族怪兽效果的发动并抛出自定义事件EVENT_CUSTOM+84339249，以供①效果「自己场上的天使族怪兽的效果发动的场合」触发
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
		ge1:SetCode(EVENT_CHAIN_SOLVED)
		ge1:SetCondition(c84339249.regcon)
		ge1:SetOperation(c84339249.regop)
		-- 以玩家0身份在全局注册该监听效果
		Duel.RegisterEffect(ge1,0)
	end
end
-- 全局监听的条件函数：获取该连锁的发动位置与种族，确认是怪兽区域发动的天使族怪兽效果
function c84339249.regcon(e,tp,eg,ep,ev,re,r,rp)
	-- 读取连锁ev的发动位置与发动时的种族信息
	local loc,race=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_RACE)
	return re:IsActiveType(TYPE_MONSTER) and loc&LOCATION_MZONE~=0 and race&RACE_FAIRY~=0
end
-- 全局监听的处理函数：以原连锁信息抛出自定义事件EVENT_CUSTOM+84339249
function c84339249.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 将引发连锁的卡及连锁上下文作为自定义事件广播触发
	Duel.RaiseEvent(re:GetHandler(),EVENT_CUSTOM+84339249,re,r,rp,ep,ev)
end
-- ①效果的发动条件函数：确认发动天使族怪兽效果的玩家是自己
function c84339249.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==tp
end
-- ①效果的目标函数：检查自己怪兽区空位及自身能否特殊召唤，并登记特召操作信息
function c84339249.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置将自身特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若自身仍在手卡且与效果关联，则表侧特殊召唤到自己场上
function c84339249.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将自身以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的对方对象过滤函数：判定对方场上卡片为表侧表示且可被除外
function c84339249.rmfilter(c)
	return c:IsFaceup() and c:IsAbleToRemove()
end
-- ②效果的己方对象过滤函数：判定自己怪兽为攻击表示且可改变表示形式（自动排除连接怪兽）
function c84339249.posfilter(c)
	return c:IsAttackPos() and c:IsCanChangePosition()
end
-- ②效果的目标函数：先选择对方1张表侧卡除外对象（存入LabelObject），再选择自己1只攻击表示怪兽，并分别登记除外与变更表示形式操作信息
function c84339249.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 检查对方场上是否存在可除外的表侧表示卡
	if chk==0 then return Duel.IsExistingTarget(c84339249.rmfilter,tp,0,LOCATION_ONFIELD,1,nil)
		-- 检查自己怪兽区是否存在可变更表示形式的攻击表示怪兽
		and Duel.IsExistingTarget(c84339249.posfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家选择对方场上要除外的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 选择对方场上1张表侧表示可除外卡作为对象
	local g1=Duel.SelectTarget(tp,c84339249.rmfilter,tp,0,LOCATION_ONFIELD,1,1,nil)
	e:SetLabelObject(g1:GetFirst())
	-- 选择自己场上1只可改变表示形式的攻击表示怪兽作为对象
	local g2=Duel.SelectTarget(tp,c84339249.posfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置除外对方对象卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g1,1,0,0)
	-- 设置改变己方对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g2,1,0,0)
end
-- ②效果的处理函数：区分两个对象后，先确认对方卡仍与效果关联并除外成功且位于除外区，再将自己那只怪兽变为守备表示
function c84339249.rmop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=e:GetLabelObject()
	-- 获取当前连锁的全部对象卡组（共2张）
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	local lc=tg:GetFirst()
	if lc==tc then lc=tg:GetNext() end
	if tc:IsRelateToEffect(e) and tc:IsControler(1-tp)
		-- 执行除外对方对象卡并确认实际除外成功且当前位于除外区
		and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_REMOVED)
		and lc:IsRelateToEffect(e) and lc:IsControler(tp) then
		-- 将己方对象怪兽变为守备表示（表侧转表侧守备、里侧转里侧守备）
		Duel.ChangePosition(lc,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE)
	end
end
-- ③效果的发动条件函数：确认这张卡从场上被战斗或效果破坏
function c84339249.indcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsReason(REASON_BATTLE+REASON_EFFECT)
end
-- ③效果的目标函数：选择场上任意1只怪兽作为对象
function c84339249.indtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) end
	-- 检查双方场上是否存在至少1只怪兽
	if chk==0 then return Duel.IsExistingTarget(nil,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 提示玩家选择效果的对象怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从双方场上选择1只怪兽作为对象
	Duel.SelectTarget(tp,nil,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- ③效果的处理函数：若对象仍在场且关联，则赋予其直到回合结束时不会被战斗破坏的自身持续效果
function c84339249.indop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果的唯一对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 这个回合，那只怪兽不会被战斗破坏。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(1)
		tc:RegisterEffect(e1)
	end
end
