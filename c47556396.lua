--サブテラーマリス・エルガウスト
-- 效果：
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：自己场上的表侧表示怪兽变成里侧表示时，自己场上没有表侧表示怪兽存在的场合才能发动。这张卡从手卡守备表示特殊召唤。
-- ②：自己主要阶段才能发动。这张卡变成里侧守备表示（1回合只有1次）。
-- ③：这张卡反转的场合，以场上1只怪兽为对象才能发动。那只怪兽是守备表示的场合，变成表侧攻击表示。那只怪兽的攻击力变成0。
function c47556396.initial_effect(c)
	-- ③：这张卡反转的场合，以场上1只怪兽为对象才能发动。那只怪兽是守备表示的场合，变成表侧攻击表示。那只怪兽的攻击力变成0。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47556396,0))
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_FLIP+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,47556396)
	e1:SetTarget(c47556396.target)
	e1:SetOperation(c47556396.operation)
	c:RegisterEffect(e1)
	-- ①：自己场上的表侧表示怪兽变成里侧表示时，自己场上没有表侧表示怪兽存在的场合才能发动。这张卡从手卡守备表示特殊召唤（注意sptg中IsCanBeSpecialSummoned漏传POS_FACEUP_DEFENSE，见id 19）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47556396,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_HAND)
	e2:SetCode(EVENT_CHANGE_POS)
	e2:SetCondition(c47556396.spcon)
	e2:SetTarget(c47556396.sptg)
	e2:SetOperation(c47556396.spop)
	c:RegisterEffect(e2)
	-- ②：自己主要阶段才能发动。这张卡变成里侧守备表示（1回合只有1次）。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(47556396,2))
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c47556396.postg)
	e3:SetOperation(c47556396.posop)
	c:RegisterEffect(e3)
end
-- ③效果目标过滤函数：要求目标怪兽当前为守备表示或当前攻击力大于0（确保效果有可处理内容）。
function c47556396.filter(c)
	return c:IsDefensePos() or c:GetAttack()>0
end
-- ③效果的target函数：校验转对象合法性并检查场上是否存在满足filter条件的怪兽，选择1只作为对象。
function c47556396.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c47556396.filter(chkc) end
	-- 检查双方怪兽区是否存在至少1只满足filter条件的怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(c47556396.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向玩家tp发送选择提示消息：请选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家tp从双方怪兽区选择1只满足filter条件的怪兽作为本次效果的对象。
	Duel.SelectTarget(tp,c47556396.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
end
-- ③效果的operation函数：若对象tc仍与效果关联，则当其为守备表示时转为表侧攻击表示，随后若为表侧表示则将其攻击力变为0。
function c47556396.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次效果发动时选取的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	if tc:IsDefensePos() then
		-- 若对象怪兽tc为守备表示，则将其表示形式变更为表侧攻击表示。
		Duel.ChangePosition(tc,POS_FACEUP_ATTACK)
	end
	if tc:IsFaceup() then
		-- 创建一个将tc攻击力永久（在场上维持，RESET_EVENT+RESETS_STANDARD）变为0的单体效果e1并注册给tc。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(0)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	end
end
-- ①效果触发卡过滤函数：判断卡片变化前为表侧表示、当前为里侧表示且控制者为玩家tp。
function c47556396.cfilter(c,tp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsFacedown() and c:IsControler(tp)
end
-- ①效果的condition函数：确认表示形式变更事件组eg中存在己方由表侧变为里侧的怪兽，且目前己方怪兽区没有表侧表示怪兽。
function c47556396.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c47556396.cfilter,1,nil,tp)
		-- 检查己方怪兽区不存在任何表侧表示怪兽。
		and not Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的target函数：检查己方怪兽区有空位、无表侧怪兽且本卡可被特殊召唤，并登记操作信息（缺陷：未指定POS_FACEUP_DEFENSE，见id 19）。
function c47556396.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 再次检查己方怪兽区不存在任何表侧表示怪兽。
		and not Duel.IsExistingMatchingCard(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil)
		-- 【真实缺陷/YGO311】spop仅以表侧守备表示（POS_FACEUP_DEFENSE）特殊召唤本卡，但此处IsCanBeSpecialSummoned省略了第6参数sumpos（默认POS_FACEUP，含攻击表示）；在守备表示特召被封锁等场合可能误判为可发动，发动后却无法正常特召。正确写法应显式传入POS_FACEUP_DEFENSE：e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记本次连锁的操作信息：特殊召唤分类，目标为本卡自身1张。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的operation函数：若本卡仍与效果关联，则从手卡以表侧守备表示特殊召唤。
function c47556396.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧守备表示特殊召唤到玩家tp场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果的target函数：检查本卡能否转为里侧表示且本回合未使用过该效果，注册防重复flag（排除RESET_TURN_SET以免翻面后重置）并登记操作信息。
function c47556396.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanTurnSet() and c:GetFlagEffect(47556396)==0 end
	c:RegisterFlagEffect(47556396,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
	-- 登记本次连锁的操作信息：改变表示形式分类，目标为本卡自身1张。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,c,1,0,0)
end
-- ②效果的operation函数：若本卡仍与效果关联且为表侧表示，则将其转为里侧守备表示。
function c47556396.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 将本卡的表示形式变更为里侧守备表示。
		Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE)
	end
end
