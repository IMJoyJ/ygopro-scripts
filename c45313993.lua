--レッド・ウルフ
-- 效果：
-- ①：自己把「共鸣者」怪兽召唤时才能发动。这张卡从手卡特殊召唤。这个效果特殊召唤的这张卡的攻击力变成一半。
function c45313993.initial_effect(c)
	-- ①：自己把「共鸣者」怪兽召唤时才能发动。这张卡从手卡特殊召唤。这个效果特殊召唤的这张卡的攻击力变成一半。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(45313993,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(c45313993.spcon)
	e1:SetTarget(c45313993.sptg)
	e1:SetOperation(c45313993.spop)
	c:RegisterEffect(e1)
end
-- 发动条件：召唤玩家为自己，且被召唤的怪兽属于「共鸣者」字段（0x57）
function c45313993.spcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and eg:GetFirst():IsSetCard(0x57)
end
-- 发动检测：检查自己怪兽区是否有空位且这张卡可以从手卡被正常特殊召唤
function c45313993.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查自己怪兽区是否至少有 1 个可用格子
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：预计将这张卡本身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果处理：若自身与效果仍有联系，则以表侧表示分步特殊召唤自身，在完成召唤前给自身注册攻击力减半的永续单体效果（注：e1 缺少 RESET_DISABLE 见第 34 行诊断），最后调用 SpecialSummonComplete 完成召唤结算
function c45313993.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 分步将自身以表侧表示特殊召唤到自己怪兽区，若成功则进入攻击力减半处理
	if Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		local atk=c:GetAttack()
		-- 这个效果特殊召唤的这张卡的攻击力变成一半。（注：e1 第 34 行缺少 RESET_DISABLE，存在真实裁定缺陷）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		e1:SetValue(math.ceil(atk/2))
		-- 【真实缺陷 / YGO401】此处 e1 是自身效果仅作用于自身的永久性攻击力减半效果（无 RESET_PHASE，且未带 EFFECT_FLAG_CANNOT_DISABLE），SetReset 缺少 RESET_DISABLE。官方 FAQ 18191 明确点名「レッド・ウルフ（红莲狼）」属于「怪兽效果被无效（如无限泡影/效果遮蒙者）时，自身攻守变化效果的适用永久消失，回合结束无效解除后也不会恢复减半」的卡片。ocgcore（field.cpp:2066）在 STATUS_DISABLED 时调用 reset(RESET_DISABLE, RESET_EVENT)，因缺少 RESET_DISABLE，无限泡影等临时无效结束后攻击力会错误回弹为一半。正确做法：改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1,true)
	end
	-- 结束分步特殊召唤流程，统一结算召唤成功时点与相关事件
	Duel.SpecialSummonComplete()
end
