--いたずら風のフィードラン
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡召唤·特殊召唤成功的场合，以自己场上1只表侧表示怪兽为对象才能发动。这个回合，那只怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
-- ②：对方回合，以这张卡以外的场上1只表侧表示怪兽为对象才能发动。那只怪兽的表示形式变更。那之后，这张卡回到持有者手卡。
function c92597893.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡召唤·特殊召唤成功的场合，以自己场上1只表侧表示怪兽为对象才能发动。这个回合，那只怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。（注：e1及克隆的e2均未检测能否进入战斗阶段，详见id 2/3）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(92597893,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,92597893)
	e1:SetTarget(c92597893.pctg)
	e1:SetOperation(c92597893.pcop)
	-- 【待核实空发隐患/YGO400】e1（通常召唤成功触发）是仅赋予本回合贯穿伤害（EFFECT_PIERCE）的可选诱发效果，未在condition/target中检测能否进入战斗阶段（aux.bpcon / Duel.IsAbleToEnterBP），在先攻第1回合、无法进战阶回合、主要阶段2与结束阶段仍可发动空发；官方数据库目前无本卡专有Q&A（仅说明伤害步骤也可发动），但按OCG仅施加本回合战阶相关效果的常见空发裁定，建议核实是否需补充aux.bpcon。
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	-- 【待核实空发隐患/YGO400】e2是e1克隆出的特殊召唤成功触发效果，同样未检测能否进入战斗阶段（aux.bpcon / Duel.IsAbleToEnterBP），除先攻第1回合、无法进战阶回合、主要阶段2与结束阶段外，在对方回合特殊召唤时也会因自己无法攻击而无意义空发；官方数据库目前无本卡专有Q&A，建议核实是否需补充aux.bpcon。
	c:RegisterEffect(e2)
	-- 这个卡名的①②的效果1回合各能使用1次。②：对方回合，以这张卡以外的场上1只表侧表示怪兽为对象才能发动。那只怪兽的表示形式变更。那之后，这张卡回到持有者手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(92597893,1))
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_ATTACK+TIMING_END_PHASE)
	e3:SetCountLimit(1,92597894)
	e3:SetCondition(c92597893.poscon)
	e3:SetTarget(c92597893.postg)
	e3:SetOperation(c92597893.posop)
	c:RegisterEffect(e3)
end
-- ①效果的发动合法性检查与取对象：确认并选取自己场上1只表侧表示怪兽作为对象。
function c92597893.pctg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	-- 检查自己场上是否存在至少1只表侧表示怪兽可作为效果对象。
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动方提示选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动方从自己场上选择1只表侧表示怪兽作为贯穿伤害付与对象。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ①效果处理：若对象怪兽仍与效果关联，则赋予其直到回合结束时的贯穿伤害效果。
function c92597893.pcop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选取的自己场上表侧表示怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 这个回合，那只怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_PIERCE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- 定义②效果的发动条件：当前处于对方回合。
function c92597893.poscon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（1-tp）。
	return Duel.GetTurnPlayer()==1-tp
end
-- 过滤条件：筛选表侧表示且能够改变表示形式的怪兽。
function c92597893.posfilter(c)
	return c:IsFaceup() and c:IsCanChangePosition()
end
-- ②效果的发动合法性检查与取对象：确认场上存在除自身外可改变表示形式的表侧怪兽且自身可回手，选取对象并设置回手操作信息。
function c92597893.postg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c92597893.posfilter(chkc) and chkc~=c end
	-- 检查双方场上除这张卡外是否存在表侧表示且可改变表示形式的怪兽，并检查这张卡能否回到手卡。
	if chk==0 then return Duel.IsExistingTarget(c92597893.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,c) and c:IsAbleToHand() end
	-- 向发动方提示选择要改变表示形式的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 让发动方从双方场上除自身外选择1只表侧表示且可变更表示形式的怪兽作为对象。
	Duel.SelectTarget(tp,c92597893.posfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,c)
	-- 声明本效果会把这张卡自身送回持有者手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,c,1,0,0)
end
-- ②效果处理：变更对象怪兽的表示形式，若成功且自身仍与效果关联并可回手，则先中断时点再将自身回到持有者手卡。
function c92597893.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时选取的变更表示形式对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 变更对象怪兽的表示形式（表攻→表守、里攻→里守、表守/里守→表攻），确认变更成功且这张卡仍与效果关联并可回手。
	if tc:IsRelateToEffect(e) and Duel.ChangePosition(tc,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)~=0 and c:IsRelateToEffect(e) and c:IsAbleToHand() then
		-- 中断当前效果处理，使后续回到手卡与前面的表示形式变更视为不同时处理（与官方FAQ补充裁定一致）。
		Duel.BreakEffect()
		-- 以效果将这张卡自身送回持有者手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
	end
end
