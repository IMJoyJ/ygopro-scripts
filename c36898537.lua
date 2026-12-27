--メタファイズ・ホルス・ドラゴン
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- ①：这张卡同调召唤成功的场合，那些作为同调素材的除调整以外的怪兽种类的以下效果各能发动。
-- ●通常怪兽：这个回合这张卡不受自身以外的卡的效果影响。
-- ●效果怪兽：以这张卡以外的场上1张表侧表示的卡为对象才能发动。那个效果无效。
-- ●灵摆怪兽：对方场上1只怪兽由对方选出，自己得到那个控制权。这个回合那只怪兽不能攻击。
function c36898537.initial_effect(c)
	-- 注册同调召唤手续：调整怪兽（无额外限制）＋调整以外的怪兽1只以上。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- 记录作为这张卡同调召唤素材的除调整以外的怪兽种类（供后续①效果各分支判定）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_MATERIAL_CHECK)
	e1:SetValue(c36898537.valcheck)
	c:RegisterEffect(e1)
	-- ①：这张卡同调召唤成功的场合，那些作为同调素材的除调整以外的怪兽种类的以下效果各能发动。●通常怪兽：这个回合这张卡不受自身以外的卡的效果影响。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(36898537,0))  --"效果耐性"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(c36898537.immcon)
	e2:SetOperation(c36898537.immop)
	e2:SetLabelObject(e1)
	c:RegisterEffect(e2)
	-- ①：这张卡同调召唤成功的场合，那些作为同调素材的除调整以外的怪兽种类的以下效果各能发动。●效果怪兽：以这张卡以外的场上1张表侧表示的卡为对象才能发动。那个效果无效。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(36898537,1))  --"效果无效"
	e3:SetCategory(CATEGORY_DISABLE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCondition(c36898537.negcon)
	e3:SetTarget(c36898537.negtg)
	e3:SetOperation(c36898537.negop)
	e3:SetLabelObject(e1)
	c:RegisterEffect(e3)
	-- ①：这张卡同调召唤成功的场合，那些作为同调素材的除调整以外的怪兽种类的以下效果各能发动。●灵摆怪兽：对方场上1只怪兽由对方选出，自己得到那个控制权。这个回合那只怪兽不能攻击。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(36898537,2))  --"得到控制权"
	e4:SetCategory(CATEGORY_CONTROL)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(c36898537.ctcon)
	e4:SetTarget(c36898537.cttg)
	e4:SetOperation(c36898537.ctop)
	e4:SetLabelObject(e1)
	c:RegisterEffect(e4)
end
-- 素材检查回调：遍历本卡的同调素材，跳过调整怪兽，用按位或汇总所有非调整素材在同调意义上的怪兽种类并存入e的Label。
function c36898537.valcheck(e,c)
	local g=c:GetMaterial()
	local tpe=0
	local tc=g:GetFirst()
	while tc do
		if not tc:IsSynchroType(TYPE_TUNER) then
			tpe=bit.bor(tpe,tc:GetSynchroType())
		end
		tc=g:GetNext()
	end
	e:SetLabel(tpe)
end
-- 通常怪兽分支的发动条件：确认本卡是同调召唤出场，且记录的非调整素材种类包含通常怪兽（TYPE_NORMAL）。
function c36898537.immcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
		and bit.band(e:GetLabelObject():GetLabel(),TYPE_NORMAL)~=0
end
-- 通常怪兽分支的处理函数：若本卡仍表侧表示且与效果有联系，则为其附加直到回合结束时不受自身以外的卡的效果影响的耐性。
function c36898537.immop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这个回合这张卡不受自身以外的卡的效果影响。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
		e1:SetRange(LOCATION_MZONE)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetValue(c36898537.efilter)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 免疫效果过滤函数：仅免疫Owner不是本卡自身的卡的效果（即不受自身以外的卡的效果影响）。
function c36898537.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end
-- 效果怪兽分支的发动条件：确认本卡是同调召唤出场，且记录的非调整素材种类包含效果怪兽（TYPE_EFFECT）。
function c36898537.negcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
		and bit.band(e:GetLabelObject():GetLabel(),TYPE_EFFECT)~=0
end
-- 对象筛选条件：表侧表示且不是通常怪兽的卡（即有效果的怪兽或表侧表示的魔陷）。
function c36898537.negfilter(c)
	return c:IsFaceup() and not c:IsType(TYPE_NORMAL)
end
-- 效果怪兽分支的目标函数：校验转对象合法性、发动条件并选择本卡以外的场上1张表侧表示的卡为对象，登记无效操作信息。
function c36898537.negtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】对象转移校验缺少自身排除（应写作 chkc~=e:GetHandler()），与卡文“以这张卡以外的……”及同函数 Duel.IsExistingTarget / Duel.SelectTarget 排除 e:GetHandler() 不一致；由于本卡自身是效果同调怪兽，完全满足 c36898537.negfilter，暗迁士等转移对象效果可合法将对象转移至本卡自身并无效自身效果。
	if chkc then return chkc:IsOnField() and c36898537.negfilter(chkc) end
	-- 发动前提校验：检查双方场上（排除本卡自身）是否至少存在1张满足c36898537.negfilter且可成为效果对象的卡。
	if chk==0 then return Duel.IsExistingTarget(c36898537.negfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,e:GetHandler()) end
	-- 向发动玩家发送选择提示：“请选择表侧表示的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 从双方场上（排除本卡自身）选择1张满足c36898537.negfilter的卡作为效果对象。
	local g=Duel.SelectTarget(tp,c36898537.negfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,e:GetHandler())
	-- 登记当前连锁的效果无效操作信息：确定目标为卡片组g中的1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
-- 效果怪兽分支的处理函数：取得对象卡，若仍为表侧表示且与本效果有联系，则为其附加持续到离场或盖放的效果无效状态。
function c36898537.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的第1张对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 那个效果无效（使对象卡在场上适用的效果无效，随离场/翻面等标准条件重置）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 那个效果无效（使对象卡发动的效果无效，随离场/翻面等标准条件重置）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷/YGO307】单卡 EFFECT_DISABLE_EFFECT 缺少 e2:SetValue(RESET_TURN_SET)。经核查 ocgcore（processor.cpp:2067/4115），受 EFFECT_DISABLE_EFFECT 影响的卡发动效果时，引擎会派生 EFFECT_DISABLE_CHAIN，其 reset_flag 取自 deffect->get_value()；缺少 SetValue(RESET_TURN_SET) 时该值为0，若对象怪兽在连锁处理前被盖成里侧表示，派生的无效效果不会因 RESET_TURN_SET 重置而仍会错误地无效其发动效果。建议补充 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
	end
end
-- 灵摆怪兽分支的发动条件：确认本卡是同调召唤出场，且记录的非调整素材种类包含灵摆怪兽（TYPE_PENDULUM）。
function c36898537.ctcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
		and bit.band(e:GetLabelObject():GetLabel(),TYPE_PENDULUM)~=0
end
-- 灵摆怪兽分支的目标函数：检查对方场上是否存在可改变控制权的怪兽，并登记夺取控制权的操作信息。
function c36898537.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提校验：检查对方怪兽区域是否至少存在1只控制权可以被改变的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsControlerCanBeChanged,tp,0,LOCATION_MZONE,1,nil) end
	-- 登记当前连锁的控制权改变操作信息：预计处理1只怪兽（不取对象）。
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,nil,1,0,0)
end
-- 灵摆怪兽分支的处理函数：由对方选择其怪兽区1只可转移控制权的怪兽，自己取得其控制权，并在成功后使其这个回合不能攻击。
function c36898537.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 向对方玩家发送选择提示：“请选择要改变控制权的怪兽”。
	Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
	-- 由对方（1-tp）从自己怪兽区域选择1只可以转移控制权的怪兽（不取对象）。
	local g=Duel.SelectMatchingCard(1-tp,Card.IsAbleToChangeControler,1-tp,LOCATION_MZONE,0,1,1,nil)
	local tc=g:GetFirst()
	if not tc then return end
	-- 将对方选出的怪兽的控制权转移给自己（tp），若转移成功则执行后续攻击限制。
	if Duel.GetControl(tc,tp)~=0 then
		-- 这个回合那只怪兽不能攻击。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CANNOT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1,true)
	end
end
