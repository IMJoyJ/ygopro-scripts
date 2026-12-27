--超重忍者シノビ－A・C
-- 效果：
-- 机械族调整＋调整以外的机械族怪兽1只以上
-- 这张卡在规则上也当作「超重武者」卡使用。
-- ①：这张卡可以用表侧守备表示的状态作出攻击。那个场合，这张卡用守备力当作攻击力使用进行伤害计算。
-- ②：自己墓地没有魔法·陷阱卡存在的场合才能发动。这张卡的原本守备力直到回合结束时变成一半，这个回合这张卡可以直接攻击。
-- ③：这张卡被效果破坏送去墓地的场合，下次的准备阶段才能发动。这张卡从墓地特殊召唤。
function c50065971.initial_effect(c)
	-- 指定同调召唤素材为1只机械族调整与1只以上的机械族非调整怪兽。
	aux.AddSynchroProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_MACHINE),aux.NonTuner(Card.IsRace,RACE_MACHINE),1)
	c:EnableReviveLimit()
	-- ①：这张卡可以用表侧守备表示的状态作出攻击。那个场合，这张卡用守备力当作攻击力使用进行伤害计算。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_DEFENSE_ATTACK)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ②：自己墓地没有魔法·陷阱卡存在的场合才能发动。这张卡的原本守备力直到回合结束时变成一半，这个回合这张卡可以直接攻击。（缺陷：dircon多加了aux.bpcon，违背官方FAQ cid=12779；dirop内e1缺少RESET_DISABLE，违背FAQ 18191）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(50065971,0))
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c50065971.dircon)
	e2:SetOperation(c50065971.dirop)
	c:RegisterEffect(e2)
	-- ③：这张卡被效果破坏送去墓地的场合（辅助监听送墓并记录是否满足条件及所在回合）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetOperation(c50065971.spreg)
	c:RegisterEffect(e3)
	-- ③：这张卡被效果破坏送去墓地的场合，下次的准备阶段才能发动。这张卡从墓地特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(50065971,1))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetRange(LOCATION_GRAVE)
	e4:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e4:SetCountLimit(1)
	e4:SetCondition(c50065971.spcon)
	e4:SetTarget(c50065971.sptg)
	e4:SetOperation(c50065971.spop)
	e4:SetLabelObject(e3)
	c:RegisterEffect(e4)
end
-- ②效果发动条件函数：检查墓地无魔陷、未持有直接攻击效果及能否进入战斗阶段。（缺陷：官方FAQ cid=12779明确指出无论本回合能否进入战阶或此卡能否攻击都能发动，此处误加aux.bpcon导致先攻第1回合或受限不能进战阶时无法发动）
function c50065971.dircon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己墓地不存在魔法·陷阱卡。
	return not Duel.IsExistingMatchingCard(Card.IsType,tp,LOCATION_GRAVE,0,1,nil,TYPE_SPELL+TYPE_TRAP)
		-- 检查自身未获得直接攻击效果且当前满足aux.bpcon。（缺陷：aux.bpcon违背官方FAQ cid=12779，应移除；另“能否攻击”也不应限制发动）
		and not e:GetHandler():IsHasEffect(EFFECT_DIRECT_ATTACK) and aux.bpcon(e,tp,eg,ep,ev,re,r,rp)
end
-- ②效果处理函数：若自身仍表侧在场且与效果相关，将原本守备力减半并赋予直接攻击直到回合结束。（缺陷：e1缺少RESET_DISABLE）
function c50065971.dirop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的原本守备力直到回合结束时变成一半（向上取整）。（缺陷：未包含RESET_DISABLE，见ID 11）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_BASE_DEFENSE)
		-- 【真缺陷/YGO401】仅作用于自身的原本守备力变更效果e1未在SetReset中加入RESET_DISABLE（RESETS_STANDARD不含RESET_DISABLE，且e1未设EFFECT_FLAG_CANNOT_DISABLE）。按官方OCG FAQ 18191与ocgcore(card.cpp:1750/effect.cpp:629)，受无限泡影/效果遮蒙者等临时无效时e1不会永久失效，无效解除后守备力会错误回弹；应改为RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		e1:SetValue(math.ceil(c:GetBaseDefense()/2))
		c:RegisterEffect(e1)
		-- 这个回合这张卡可以直接攻击（注：脚本为e2设置了EFFECT_FLAG_CANNOT_DISABLE，使直接攻击不受效果无效影响）。
		local e2=Effect.CreateEffect(c)
		e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e2:SetType(EFFECT_TYPE_SINGLE)
		e2:SetCode(EFFECT_DIRECT_ATTACK)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e2)
	end
end
-- ③效果的送墓登记辅助函数：仅在被效果破坏送墓时设置标记与回合记录，以区分是否在准备阶段被破坏。
function c50065971.spreg(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if bit.band(r,REASON_EFFECT+REASON_DESTROY)~=REASON_EFFECT+REASON_DESTROY then return end
	-- 判断是否在准备阶段被效果破坏送墓，若是则将标记持续计次设为2以跳过当前准备阶段。
	if Duel.GetCurrentPhase()==PHASE_STANDBY then
		-- 在准备阶段被破坏时记录当前回合数，供spcon排除同一准备阶段发动。
		e:SetLabel(Duel.GetTurnCount())
		c:RegisterFlagEffect(50065971,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,0,2)
	else
		e:SetLabel(0)
		c:RegisterFlagEffect(50065971,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_STANDBY,0,1)
	end
end
-- ③效果发动条件函数：校验当前回合不同于记录回合且自身带有③效果的待苏生标记。
function c50065971.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认不是被破坏的那个准备阶段所在的回合，并且自身FlagEffect仍存在。
	return e:GetLabelObject():GetLabel()~=Duel.GetTurnCount() and e:GetHandler():GetFlagEffect(50065971)>0
end
-- ③效果目标函数：检测自身能否特召、登记操作信息并重置标记。（注：chk==0未检查Duel.GetLocationCount(tp,LOCATION_MZONE)>0，怪兽区满时仍可发动导致处理失败）
function c50065971.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记特殊召唤自身的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
	c:ResetFlagEffect(50065971)
end
-- ③效果处理函数：若自身仍与效果相关，则将其从墓地特殊召唤。
function c50065971.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将自身以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
