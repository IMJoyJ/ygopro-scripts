--キ－Ai－
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己墓地1只「@火灵天星」怪兽为对象才能发动。那只怪兽特殊召唤。
-- ②：自己场上的攻击力2300以上的「@火灵天星」怪兽被效果破坏的场合，可以作为代替把墓地的这张卡除外。
-- ③：这张卡被除外的场合才能发动。这个回合，自己的攻击力2300以上的「@火灵天星」怪兽不会被战斗破坏。
function c28270534.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己墓地1只「@火灵天星」怪兽为对象才能发动。那只怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,28270534+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c28270534.target)
	e1:SetOperation(c28270534.activate)
	c:RegisterEffect(e1)
	-- ②：自己场上的攻击力2300以上的「@火灵天星」怪兽被效果破坏的场合，可以作为代替把墓地的这张卡除外。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(c28270534.reptg)
	e2:SetValue(c28270534.repval)
	e2:SetOperation(c28270534.repop)
	c:RegisterEffect(e2)
	-- ③：这张卡被除外的场合才能发动。这个回合，自己的攻击力2300以上的「@火灵天星」怪兽不会被战斗破坏。（另注：官方FAQ cid=16435明确③在伤害步骤也可发动，但e3漏写了EFFECT_FLAG_DAMAGE_STEP，详见第31行。）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(28270534,0))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_REMOVE)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetOperation(c28270534.indesop)
	-- 【YGO400 误报 + 额外真实缺陷】静态分析提示YGO400建议补aux.bpcon，但这属于误报：③是「这张卡被除外的场合」被动诱发的选发效果，官方FAQ（cid=16435）并未限定必须在可进战阶时发动，强加aux.bpcon反而在先攻第1回合、主要阶段2或无法进战阶回合被除外时错误屏蔽合法发动。【但e3存在另一真实缺陷】：官方FAQ明确③可在伤害步骤发动（如②在伤害步骤内代替破坏将自身除外），但e3:SetProperty(EFFECT_FLAG_DELAY)漏写了+EFFECT_FLAG_DAMAGE_STEP，按ocgcore/effect.cpp:256,315及processor.cpp:4126，伤害步骤内被除外时将无法正常诱发！
	c:RegisterEffect(e3)
end
-- ①效果的对象过滤函数：筛选可被本效果常规特殊召唤的「@火灵天星」（0x135）怪兽。
function c28270534.filter(c,e,tp)
	return c:IsSetCard(0x135) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标函数：校验自己怪兽区有空位且墓地存在满足filter的「@火灵天星」怪兽，让玩家选1只为对象并登记特殊召唤操作信息。
function c28270534.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c28270534.filter(chkc,e,tp) end
	-- 发动前确认自己场上至少有1个可用怪兽格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只可成为对象且可特殊召唤的「@火灵天星」怪兽。
		and Duel.IsExistingTarget(c28270534.filter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向玩家tp发送HINTMSG_SPSUMMON提示，指示选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家tp从自己墓地选择1只符合条件的「@火灵天星」怪兽作为当前连锁对象。
	local g=Duel.SelectTarget(tp,c28270534.filter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：预计特殊召唤已确定的1只对象怪兽g。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：确认对象怪兽tc仍与本效果有联系后，以表侧表示将其特殊召唤到自己场上。
function c28270534.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本连锁选择的墓地对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽tc以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②代替破坏过滤函数：筛选自己怪兽区表侧表示、攻击力2300以上、因效果原因（REASON_EFFECT）且非因其他代替破坏（not REASON_REPLACE）而被破坏的「@火灵天星」（0x135）怪兽。
function c28270534.repfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x135) and c:IsAttackAbove(2300)
		and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp) and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
-- ②代替破坏目标函数：检查墓地的这张卡可被除外且破坏事件eg中存在至少1只符合条件的怪兽；询问玩家是否适用代替破坏。
function c28270534.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(c28270534.repfilter,1,nil,tp) end
	-- 向玩家tp弹窗询问是否除外墓地的这张卡来代替破坏（提示编号96为代替破坏标准提示）。
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),96)
end
-- ②代替破坏Value判定函数：对即将被破坏的每只卡c调用repfilter，使本次所有符合条件的攻击力2300以上「@火灵天星」怪兽一并受到保护（符合官方FAQ fid=19352）。
function c28270534.repval(e,c)
	return c28270534.repfilter(c,e:GetHandlerPlayer())
end
-- ②代替破坏处理函数：将墓地的这张卡以表侧表示、效果原因（REASON_EFFECT）除外。
function c28270534.repop(e,tp,eg,ep,ev,re,r,rp)
	-- 把墓地的这张卡正面除外以执行代替破坏（同时会触发③效果的EVENT_REMOVE时点）。
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT)
end
-- ③效果的处理函数：在玩家tp下注册持续至回合结束的全局场效果e1，使自己怪兽区表侧表示、攻击力2300以上的「@火灵天星」怪兽（含后续新出场的）均不会被战斗破坏。
function c28270534.indesop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，自己的攻击力2300以上的「@火灵天星」怪兽不会被战斗破坏。（通过全局EFFECT_TYPE_FIELD实现，符合FAQ「适用后新出场的怪兽同样受保护」。）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c28270534.indestg)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 在玩家tp下注册持续至本回合结束的全局战斗破坏免疫效果e1。
	Duel.RegisterEffect(e1,tp)
end
-- e1（战破免疫）的适用目标函数：限定为表侧表示、字段为「@火灵天星」（0x135）且攻击力2300以上的己方怪兽。
function c28270534.indestg(e,c)
	return c:IsFaceup() and c:IsSetCard(0x135) and c:IsAttackAbove(2300)
end
