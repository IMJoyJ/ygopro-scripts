--サンドモス
-- 效果：
-- 里侧守备表示的这张卡被战斗以外的方式破坏送去墓地时，原本的攻击力·守备力交换并在自己场上特殊召唤。
function c73648243.initial_effect(c)
	-- 里侧守备表示的这张卡被战斗以外的方式破坏送去墓地时，原本的攻击力·守备力交换并在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(73648243,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c73648243.spcon)
	e1:SetTarget(c73648243.sptg)
	e1:SetOperation(c73648243.spop)
	c:RegisterEffect(e1)
end
-- 定义触发条件函数：判断这张卡的位置变化原因是否同时包含破坏（0x1）与效果等非战斗原因（0x40，合计0x41即REASON_EFFECT+REASON_DESTROY，排除战斗破坏），且送墓前位于怪兽区域并处于里侧守备表示。
function c73648243.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return bit.band(c:GetReason(),0x41)==0x41 and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsPreviousPosition(POS_FACEDOWN_DEFENSE)
end
-- 定义必发效果的校验与操作信息函数：校验始终返回true，并登记特殊召唤自身的操作信息。
function c73648243.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记当前连锁的预期操作信息为特殊召唤自身（1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义效果处理函数：读取这张卡当前的原本攻击力与原本守备力，若仍与效果有联系则分步将自身表侧特殊召唤，并把原本攻击力与原本守备力互换后注册到自身。
function c73648243.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local batk=c:GetBaseAttack()
	local bdef=c:GetBaseDefense()
	-- 确认这张卡仍与当前效果有联系，并分步将其以表侧表示特殊召唤到我方怪兽区。
	if c:IsRelateToEffect(e) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		-- 原本的攻击力·守备力交换并在自己场上特殊召唤。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_BASE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(bdef)
		-- 【误报 / YGO401 合法特例】按官方裁定与 wiki 记载，《沙沼怪》是在墓地发动的必发诱发效果，通过效果特殊召唤上场后交换得到的数值直接作为其“原本的攻击力·守备力”处理；此后即使在场上受到《技能抽取》《无限泡影》等效果无效化，该已完成的交换结果也不应被还原为1000/2000。这与 FAQ 18191 所指的“自身持续/临时增减攻守效果在被无效时归零”不同，因此此处保留 EFFECT_FLAG_CANNOT_DISABLE 且不添加 RESET_DISABLE 是正确的；若按 YGO401 提示移除 CANNOT_DISABLE 并补上 RESET_DISABLE，反而会导致被无效时错误还原原本攻守。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_BASE_DEFENSE)
		e2:SetValue(batk)
		c:RegisterEffect(e2)
	end
	-- 完成分步特殊召唤流程（结算召唤成功相关事件与状态）。
	Duel.SpecialSummonComplete()
end
