--剣闘海戦
-- 效果：
-- ①：只要这张卡在魔法与陷阱区域存在并在自己场上有「剑斗兽」怪兽存在，可以攻击的对方怪兽必须作出攻击。
-- ②：1回合1次，从自己的手卡·墓地让1只「剑斗兽」怪兽回到卡组，以自己场上1只「剑斗兽」怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升原本守备力数值。
-- ③：魔法与陷阱区域的这张卡被效果破坏的场合才能发动。这个回合，自己的「剑斗兽」怪兽不会被战斗破坏。
function c52394047.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在并在自己场上有「剑斗兽」怪兽存在，可以攻击的对方怪兽必须作出攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_MUST_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(0,LOCATION_MZONE)
	e2:SetCondition(c52394047.macon)
	c:RegisterEffect(e2)
	-- ②：1回合1次，从自己的手卡·墓地让1只「剑斗兽」怪兽回到卡组，以自己场上1只「剑斗兽」怪兽为对象才能发动。那只怪兽的攻击力直到回合结束时上升原本守备力数值。（注：脚本第20行多标了无用的 CATEGORY_DEFCHANGE，且第51行提示常量误写为 HINTMSG_TOGRAVE）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 限制②效果在伤害步骤中仅可在伤害计算前发动（伤害步骤以外不受限）。
	e3:SetCondition(aux.dscon)
	e3:SetCost(c52394047.atkcost)
	e3:SetTarget(c52394047.atktg)
	e3:SetOperation(c52394047.atkop)
	c:RegisterEffect(e3)
	-- ③：魔法与陷阱区域的这张卡被效果破坏的场合才能发动。这个回合，自己的「剑斗兽」怪兽不会被战斗破坏。（ocgcore 中 EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O 天然允许在伤害步骤发动，与官方 FAQ cid=14699 一致）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(c52394047.indcon)
	e4:SetOperation(c52394047.indop)
	-- 【存疑/需核对/YGO400】静态分析提示该可选诱发效果未检测能否进入战斗阶段（aux.bpcon / Duel.IsAbleToEnterBP）。经查官方 Konami FAQ（cid=14699、fid=22725），未明文禁止在先攻第1回合、无法进战阶回合或主要阶段2/结束阶段发动③，仅说明该效果对本回合之后登场的「剑斗兽」同样适用且伤害步骤也可发动；因此该 Info 属于需结合具体空发裁定核实的提示，暂不能直接判定为脚本缺陷。另③未写 EFFECT_FLAG_DAMAGE_STEP 但 ocgcore（effect.cpp:314）对 EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O 默认豁免检查，伤害步骤可正常发动。
	c:RegisterEffect(e4)
end
-- ①效果的适用条件过滤函数：筛选表侧表示的「剑斗兽」（0x1019）怪兽。
function c52394047.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x1019)
end
-- ①效果的生效条件函数：只要自己场上存在表侧表示的「剑斗兽」怪兽，强制攻击效果即生效。
function c52394047.macon(e)
	-- 判断自己怪兽区是否存在至少1只表侧表示的「剑斗兽」怪兽。
	return Duel.IsExistingMatchingCard(c52394047.filter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- ②效果的代价过滤函数：筛选属于「剑斗兽」（0x1019）、属于怪兽卡且可作为代价回到卡组的卡。
function c52394047.cfilter(c)
	return c:IsSetCard(0x1019) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeckAsCost()
end
-- ②效果的发动代价函数：从自己手卡·墓地选择1只「剑斗兽」怪兽向对方确认后洗回卡组（注：第51行提示常量误用了 HINTMSG_TOGRAVE）。
function c52394047.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡或墓地是否存在至少1只可作为代价回到卡组的「剑斗兽」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c52394047.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil) end
	-- 【小瑕疵】此处向发动方玩家 tp 发送了“请选择要送去墓地的卡”（HINTMSG_TOGRAVE）提示，但第54行实际执行的是 SendtoDeck 回到卡组，提示常量应改为 HINTMSG_TODECK。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让发动方玩家 tp 从手卡或墓地选择1只「剑斗兽」怪兽作为回到卡组的代价。
	local g=Duel.SelectMatchingCard(tp,c52394047.cfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil)
	-- 将选出的「剑斗兽」怪兽展示给对方玩家（1-tp）确认。
	Duel.ConfirmCards(1-tp,g)
	-- 将所选怪兽作为发动代价（REASON_COST）洗回卡组。
	Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
-- ②效果的对象过滤函数：筛选自己场上表侧表示、属于「剑斗兽」（0x1019）且原本守备力大于0的怪兽。
function c52394047.atkfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1019) and c:GetBaseDefense()>0
end
-- ②效果的取对象函数：选择自己怪兽区1只符合条件的表侧表示「剑斗兽」怪兽作为对象。
function c52394047.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c52394047.atkfilter(chkc) end
	-- 检查自己怪兽区是否存在至少1只原本守备力大于0的表侧表示「剑斗兽」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c52394047.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方玩家 tp 发送“请选择表侧表示的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让发动方玩家 tp 选择自己怪兽区1只符合条件的表侧表示「剑斗兽」怪兽作为本次连锁对象。
	Duel.SelectTarget(tp,c52394047.atkfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果的处理函数：令目标怪兽的攻击力直到回合结束时上升其原本守备力数值。
function c52394047.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那只怪兽的攻击力直到回合结束时上升原本守备力数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetBaseDefense())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- ③效果的发动条件函数：确认这张卡是因效果破坏且破坏前位于魔法与陷阱区域。
function c52394047.indcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_EFFECT) and c:IsPreviousLocation(LOCATION_SZONE)
end
-- ③效果的处理函数：直到回合结束时注册“自己的「剑斗兽」怪兽不会被战斗破坏”的场地效果。
function c52394047.indop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，自己的「剑斗兽」怪兽不会被战斗破坏。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c52394047.target)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetValue(1)
	-- 将“自己的「剑斗兽」怪兽不会被战斗破坏”的场地效果注册到发动方玩家 tp 上，持续至回合结束。
	Duel.RegisterEffect(e1,tp)
end
-- 战斗破坏耐性的适用对象过滤函数：判定怪兽是否属于「剑斗兽」（0x1019）字段。
function c52394047.target(e,c)
	return c:IsSetCard(0x1019)
end
