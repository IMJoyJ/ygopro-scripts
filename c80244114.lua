--スターダスト・ファントム
-- 效果：
-- 自己场上存在的这张卡被对方破坏送去墓地时，可以选择自己墓地存在的1只「星尘龙」表侧守备表示特殊召唤。此外，把墓地存在的这张卡从游戏中除外，选择自己场上表侧表示存在的1只龙族的同调怪兽才能发动。选择的怪兽1回合只有1次不会被战斗破坏，这个效果适用的伤害步骤结束时攻击力·守备力下降800。
function c80244114.initial_effect(c)
	-- 将「星尘龙」（44508094）记录到这张卡的关联卡名列表中，以便支持按卡名记载进行检索或关联判定
	aux.AddCodeList(c,44508094)
	-- 自己场上存在的这张卡被对方破坏送去墓地时，可以选择自己墓地存在的1只「星尘龙」表侧守备表示特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(80244114,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c80244114.spcon)
	e1:SetTarget(c80244114.sptg)
	e1:SetOperation(c80244114.spop)
	c:RegisterEffect(e1)
	-- 此外，把墓地存在的这张卡从游戏中除外，选择自己场上表侧表示存在的1只龙族的同调怪兽才能发动。选择的怪兽1回合只有1次不会被战斗破坏，这个效果适用的伤害步骤结束时攻击力·守备力下降800。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(80244114,1))  --"战斗破坏耐性"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCost(c80244114.indcost)
	e2:SetTarget(c80244114.indtg)
	e2:SetOperation(c80244114.indop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：判定是由对方（rp==1-tp）引起、且这张卡送墓前在场上并因破坏（REASON_DESTROY）送去墓地
function c80244114.spcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD) and e:GetHandler():IsReason(REASON_DESTROY)
end
-- ①效果的过滤函数：筛选卡号为「星尘龙」（44508094）且可由自己以表侧守备表示特殊召唤（含苏生限制检查）的怪兽
function c80244114.spfilter(c,e,tp)
	return c:IsCode(44508094) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ①效果的目标函数：取对象校验及发动前确认自己墓地存在符合条件的「星尘龙」，选择1只作为对象并登记特殊召唤操作信息
function c80244114.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c80244114.spfilter(chkc,e,tp) end
	-- 发动前检查（chk==0）：确认自己墓地是否存在至少1只可作为效果对象的符合条件的「星尘龙」
	if chk==0 then return Duel.IsExistingTarget(c80244114.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动者tp发送「请选择要特殊召唤的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让发动者tp从自己墓地选择1只符合spfilter条件的「星尘龙」作为当前连锁的效果对象
	local g=Duel.SelectTarget(tp,c80244114.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记CATEGORY_SPECIAL_SUMMON操作信息，目标为所选的1只「星尘龙」
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：取得效果对象并确认其仍与效果有联系后，以表侧守备表示特殊召唤到自己场上
function c80244114.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取①效果在发动时指定的第1个对象（即选中的「星尘龙」）
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象「星尘龙」以表侧守备表示特殊召唤到自己场上（不无视召唤条件与苏生限制）
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
-- ②效果的代价函数：确认墓地中的这张卡可以作为代价除外，实际支付时将其表侧除外
function c80244114.indcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemoveAsCost() end
	-- 将墓地中的这张卡以表侧表示作为代价（REASON_COST）从游戏中除外
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_COST)
end
-- ②效果的过滤函数：筛选表侧表示的龙族同调怪兽
function c80244114.indfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsType(TYPE_SYNCHRO)
end
-- ②效果的目标函数：取对象校验及发动前确认自己怪兽区存在符合条件的龙族同调怪兽，并选择1只作为效果对象
function c80244114.indtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c80244114.indfilter(chkc) end
	-- 发动前检查（chk==0）：确认自己怪兽区是否存在至少1只符合indfilter条件的可选对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c80244114.indfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 向发动者tp发送「请选择效果的对象」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动者tp从自己怪兽区选择1只符合indfilter条件的龙族同调怪兽作为当前连锁的效果对象
	local g=Duel.SelectTarget(tp,c80244114.indfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ②效果的处理函数：若目标仍在场上表侧表示且与效果有联系，则赋予其1回合1次战破耐性效果e1以及在适用战破耐性的伤害步骤结束时攻守下降800的不入连锁诱发效果e2
function c80244114.indop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果在发动时指定的第1个对象（即选中的龙族同调怪兽）
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 选择的怪兽1回合只有1次不会被战斗破坏（通过EFFECT_INDESTRUCTABLE_COUNT与CountLimit(1)实现，触发战破保护时为自身登记仅持续到伤害阶段结束的标记80244114）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EFFECT_INDESTRUCTABLE_COUNT)
		e1:SetCountLimit(1)
		e1:SetValue(c80244114.valcon)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这个效果适用的伤害步骤结束时攻击力·守备力下降800。（通过不入连锁的EVENT_DAMAGE_STEP_END效果在检测到标记80244114时创建攻守各降800的效果并赋予自身，owner保持为星尘幻影）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
		e2:SetCode(EVENT_DAMAGE_STEP_END)
		e2:SetOperation(c80244114.addown)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
-- 战破耐性的Value回调：若破坏原因包含战斗破坏（REASON_BATTLE），则为持有者登记持续到伤害阶段结束的标记80244114并返回true阻止破坏，否则返回false
function c80244114.valcon(e,re,r,rp)
	if bit.band(r,REASON_BATTLE)~=0 then
		e:GetHandler():RegisterFlagEffect(80244114,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_DAMAGE,0,1)
		return true
	else return false end
end
-- 伤害步骤结束时的处理函数：若存在标记80244114（说明本场战斗适用了战破耐性），则以e:GetOwner()（星尘幻影）为owner创建攻击力与守备力各下降800的效果并注册给e:GetHandler()（目标龙族同调怪兽）
function c80244114.addown(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():GetFlagEffect(80244114)==0 then return end
	-- 这个效果适用的伤害步骤结束时攻击力·守备力下降800。（以星尘幻影为owner创建的攻击力下降800效果）
	local e1=Effect.CreateEffect(e:GetOwner())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(-800)
	-- 【误报 / YGO401】此处e1在第86行以Effect.CreateEffect(e:GetOwner())创建，owner是除外区的「星尘幻影」（c80244114），而handler是场上的龙族同调怪兽（tc），即owner!=handler且未设EFFECT_FLAG_OWNER_RELATE。查阅ocgcore（effect.cpp:76与635-636），STATUS_DISABLED仅对owner==handler生效，且RESET_DISABLE在owner!=handler时会被引擎直接屏蔽（reset_level &= ~RESET_DISABLE）。因此目标怪兽被无限泡影/效果遮蒙者无效时e1既不会失效也不会回弹，不适用FAQ 18191，无需添加RESET_DISABLE。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e:GetHandler():RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_UPDATE_DEFENSE)
	e:GetHandler():RegisterEffect(e2)
end
