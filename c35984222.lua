--超魔神イド
-- 效果：
-- 这张卡被卡的效果破坏送去墓地的场合，下个回合的准备阶段时这张卡从墓地特殊召唤，这张卡以外的自己场上存在的怪兽全部破坏。只要这张卡在自己场上表侧表示存在，自己不能把怪兽通常召唤·反转召唤·特殊召唤。「超魔神 本我」在自己场上只能有1张表侧表示存在。
function c35984222.initial_effect(c)
	c:SetUniqueOnField(1,0,35984222)
	-- 这张卡被卡的效果破坏送去墓地的场合（用e1在送墓时为下个回合准备阶段特召登记标记）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	-- 【脚本缺陷/YGO344】缺少EFFECT_FLAG_CANNOT_DISABLE：e1为SINGLE+CONTINUOUS的EVENT_TO_GRAVE延迟标记登记器，未设置EFFECT_FLAG_CANNOT_DISABLE。实战中若本卡在场上处于效果无效状态（如技能抽取、无限泡影）时被效果破坏送去墓地，e1会被视为无效而不执行spr，导致35984222标记漏注册、下回合准备阶段无法从墓地特召（与墓地诱发效果正常应能发动的规则不符）。应在e1上添加e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetOperation(c35984222.spr)
	c:RegisterEffect(e1)
	-- 下个回合的准备阶段时这张卡从墓地特殊召唤，这张卡以外的自己场上存在的怪兽全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(35984222,0))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCondition(c35984222.spcon)
	e2:SetTarget(c35984222.sptg)
	e2:SetOperation(c35984222.spop)
	c:RegisterEffect(e2)
	-- 只要这张卡在自己场上表侧表示存在，自己不能把怪兽通常召唤·反转召唤·特殊召唤。（e3禁止特召，后续克隆为e4/e5/e6禁止反转召唤、通常召唤和里侧覆盖）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetTargetRange(1,0)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_CANNOT_FLIP_SUMMON)
	c:RegisterEffect(e4)
	local e5=e3:Clone()
	e5:SetCode(EFFECT_CANNOT_SUMMON)
	c:RegisterEffect(e5)
	local e6=e3:Clone()
	e6:SetCode(EFFECT_CANNOT_MSET)
	c:RegisterEffect(e6)
end
-- 送墓标记登记函数：仅当以REASON_EFFECT+REASON_DESTROY（0x41）送墓且之前不在魔陷区时，登记持续至下回合结束阶段的35984222标记
function c35984222.spr(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if bit.band(r,0x41)~=0x41 or c:IsPreviousLocation(LOCATION_SZONE) then return end
	c:RegisterFlagEffect(35984222,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,2)
end
-- 墓地特殊召唤效果的发动条件函数（e2的Condition）
function c35984222.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认送墓回合数与当前回合数不同（即已进入下个回合及之后）且自身仍带有35984222标记
	return c:GetTurnID()~=Duel.GetTurnCount() and c:GetFlagEffect(35984222)>0
end
-- 墓地特殊召唤效果的目标与操作信息设置函数（e2的Target）
function c35984222.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取除这张卡以外自己场上存在的所有怪兽
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,e:GetHandler())
	-- 设置操作信息：预计破坏自己场上除本卡以外的所有怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 设置操作信息：预计从墓地特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 墓地特殊召唤效果的处理函数（e2的Operation）
function c35984222.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若本卡仍与效果相关联且成功从墓地表侧特殊召唤到自己场上，则继续执行破坏操作
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取特殊召唤后除本卡以外自己场上存在的所有怪兽
		local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,c)
		-- 【脚本缺陷/YGO402】分类漏标：e2的Operation实际执行了Duel.Destroy(g,REASON_EFFECT)且sptg中也设置了CATEGORY_DESTROY的OperationInfo，但第13行e2:SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏掉了CATEGORY_DESTROY。这会导致检测“破坏怪兽效果”的卡片无法正确识别e2的分类；应改为e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DESTROY)。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
