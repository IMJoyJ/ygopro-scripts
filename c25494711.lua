--ブンボーグ009
-- 效果：
-- ①：1回合1次，自己主要阶段1才能发动。这张卡的攻击力直到对方回合结束时上升「文具电子人009」以外的自己场上的「文具电子人」怪兽的攻击力的合计数值。这个效果发动的回合，不用这张卡不能攻击。
-- ②：这张卡进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动。
-- ③：这张卡被战斗·效果破坏的场合，可以作为代替把自己场上1张「文具电子人」卡破坏。
function c25494711.initial_effect(c)
	-- ①：1回合1次，自己主要阶段1才能发动。这张卡的攻击力直到对方回合结束时上升「文具电子人009」以外的自己场上的「文具电子人」怪兽的攻击力的合计数值。这个效果发动的回合，不用这张卡不能攻击。（注：自身加攻效果e1缺少RESET_DISABLE，存在YGO401裁定缺陷，见id=14。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c25494711.atkcon)
	e1:SetTarget(c25494711.atktg)
	e1:SetOperation(c25494711.atkop)
	c:RegisterEffect(e1)
	-- ②：这张卡进行战斗的场合，对方直到伤害步骤结束时魔法·陷阱·怪兽的效果不能发动。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetCode(EFFECT_CANNOT_ACTIVATE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(0,1)
	e2:SetValue(1)
	e2:SetCondition(c25494711.actcon)
	c:RegisterEffect(e2)
	-- ③：这张卡被战斗·效果破坏的场合，可以作为代替把自己场上1张「文具电子人」卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	e3:SetTarget(c25494711.reptg)
	e3:SetOperation(c25494711.repop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件atkcon：仅在主要阶段1期间允许发动。
function c25494711.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前游戏阶段是否为主要阶段1（PHASE_MAIN1）。
	return Duel.GetCurrentPhase()==PHASE_MAIN1
end
-- 定义①效果的加攻参考过滤函数atkfilter：筛选表侧表示、「文具电子人」(0xab)字段且卡名不是「文具电子人009」(25494711)的怪兽。
function c25494711.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xab) and not c:IsCode(25494711)
end
-- ①效果的target函数atktg：检查自己怪兽区存在至少1只符合atkfilter条件的怪兽，并在发动时对玩家注册本回合仅允许这张卡攻击的誓约限制效果。
function c25494711.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测时，确认自己怪兽区存在至少1只「文具电子人009」以外的表侧「文具电子人」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c25494711.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 这个效果发动的回合，不用这张卡不能攻击。这张卡的攻击力直到对方回合结束时上升「文具电子人009」以外的自己场上的「文具电子人」怪兽的攻击力的合计数值。（注：atkop内的单卡加攻效果缺少RESET_DISABLE，见id=14。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_ATTACK)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_OATH)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c25494711.ftarget)
	e1:SetLabel(e:GetHandler():GetFieldID())
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将上述「其他怪兽不能攻击」的誓约限制效果注册到发动玩家tp上，持续到回合结束。
	Duel.RegisterEffect(e1,tp)
end
-- ①效果的operation函数atkop：确认自身表侧且关联后，合计自己场上符合atkfilter条件的怪兽的当前攻击力，并给自身注册直到对方回合结束时上升该数值的单卡效果（注：缺少RESET_DISABLE，见id=14）。
function c25494711.atkop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 获取自己怪兽区所有符合atkfilter条件的「文具电子人009」以外的表侧「文具电子人」怪兽。
		local g=Duel.GetMatchingGroup(c25494711.atkfilter,tp,LOCATION_MZONE,0,nil)
		local atk=g:GetSum(Card.GetAttack)
		-- 这张卡的攻击力直到对方回合结束时上升「文具电子人009」以外的自己场上的「文具电子人」怪兽的攻击力的合计数值。（注：SetReset缺少RESET_DISABLE，存在YGO401裁定缺陷，见id=14。）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真实缺陷 / YGO401】该效果是由①起动效果赋予且仅作用于自身的攻击力上升效果（EFFECT_TYPE_SINGLE + EFFECT_UPDATE_ATTACK），SetReset 却未包含 RESET_DISABLE。查阅官方「文具电子人009」(cid=12314) 补充裁定与 FAQ 18191 可知：自身效果被无效化时上升的攻击力不再适用（恢复原值），且在无限泡影/效果遮蒙者等临时无效结束后也不会回弹；当前缺少 RESET_DISABLE 会导致自身被无效时攻击力仍错误维持上升（临时无效结束后同样残留）。应在 SetReset 中补充 +RESET_DISABLE：RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END+RESET_OPPO_TURN。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END+RESET_OPPO_TURN)
		e1:SetValue(atk)
		tc:RegisterEffect(e1)
	end
end
-- 誓约限制的目标过滤函数ftarget：返回所有FieldID与这张卡不同的自己怪兽，使这些怪兽本回合不能攻击。
function c25494711.ftarget(e,c)
	return e:GetLabel()~=c:GetFieldID()
end
-- ②效果的适用条件actcon：确认当前攻击怪兽或攻击对象怪兽是这张卡。
function c25494711.actcon(e)
	-- 判断此次战斗中攻击者（Duel.GetAttacker）或被攻击目标（Duel.GetAttackTarget）是否为这张卡。
	return Duel.GetAttacker()==e:GetHandler() or Duel.GetAttackTarget()==e:GetHandler()
end
-- 定义③效果的代破过滤函数repfilter：筛选表侧表示、「文具电子人」(0xab)字段、可以被当前破坏原因破坏且尚未被标记为确定破坏（STATUS_DESTROY_CONFIRMED）的卡。
function c25494711.repfilter(c,e)
	return c:IsFaceup() and c:IsSetCard(0xab)
		and c:IsDestructable(e) and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
end
-- ③效果的代破判断函数reptg（检测分支）：确认这张卡是因战斗或效果破坏（且非代替破坏），并确认自己场上存在除自身外满足repfilter条件的「文具电子人」卡。
function c25494711.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReason(REASON_BATTLE+REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
		-- 确认自己场上（怪兽区+魔陷区）除这张卡自身以外，至少存在1张满足repfilter条件的卡可用于代替破坏。
		and Duel.IsExistingMatchingCard(c25494711.repfilter,tp,LOCATION_ONFIELD,0,1,c,e) end
	-- 询问玩家是否发动这张卡的代替破坏效果（提示文ID 96）。
	if Duel.SelectEffectYesNo(tp,c,96) then
		-- 向自己发送选择要代替破坏的卡片的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)  --"请选择要代替破坏的卡"
		-- 让玩家从自己场上除自身以外选择1张满足repfilter条件的「文具电子人」卡。
		local g=Duel.SelectMatchingCard(tp,c25494711.repfilter,tp,LOCATION_ONFIELD,0,1,1,c,e)
		-- 将选出的代替破坏卡片设置为当前处理的广义对象卡片组（供repop读取）。
		Duel.SetTargetCard(g)
		g:GetFirst():SetStatus(STATUS_DESTROY_CONFIRMED,true)
		return true
	else return false end
end
-- ③效果的代破执行函数repop：读取选定的代替破坏卡，取消其确定破坏状态标记后，以效果代替破坏将其破坏。
function c25494711.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 通过Duel.GetChainInfo获取reptg阶段设置的代替破坏卡片组。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
	g:GetFirst():SetStatus(STATUS_DESTROY_CONFIRMED,false)
	-- 以效果加代替破坏原因（REASON_EFFECT+REASON_REPLACE）将所选「文具电子人」卡破坏。
	Duel.Destroy(g,REASON_EFFECT+REASON_REPLACE)
end
