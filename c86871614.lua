--クローン複製
-- 效果：
-- ①：对方对怪兽的召唤·反转召唤成功时，以那1只怪兽为对象才能发动。把持有那只表侧表示怪兽的原本的种族·属性·等级·攻击力·守备力的1只「克隆衍生物」在自己场上特殊召唤。那只表侧表示怪兽被破坏送去墓地时这衍生物破坏。
-- 【真实脚本缺陷 YGO256】卡文明文写明「以那1只怪兽为对象才能发动」（取对象效果），但脚本未给 e1（及克隆的 e2）设置 EFFECT_FLAG_CARD_TARGET，也未调用 Duel.SetTargetCard/SelectTarget，而是仅在 target 中使用 ec:CreateEffectRelation(e)。实际影响：ec:CreateEffectRelation 仅建立 IsRelateToEffect 关联，引擎不会将其判定为取对象效果（无视「不能成为效果对象」耐性、无法被取对象相关效果正确识别）。正确思路：补充 e1:SetProperty(EFFECT_FLAG_CARD_TARGET)，并在 chk==0 中检查 ec:IsCanBeEffectTarget(e) 后使用 Duel.SetTargetCard(ec)。
function c86871614.initial_effect(c)
	-- ①：对方对怪兽的召唤·反转召唤成功时，以那1只怪兽为对象才能发动。把持有那只表侧表示怪兽的原本的种族·属性·等级·攻击力·守备力的1只「克隆衍生物」在自己场上特殊召唤。（注：脚本遗漏 EFFECT_FLAG_CARD_TARGET 与取对象 API，详见 id 1 缺陷说明）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCondition(c86871614.condition)
	e1:SetTarget(c86871614.target)
	e1:SetOperation(c86871614.activate)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_FLIP_SUMMON_SUCCESS)
	c:RegisterEffect(e2)
end
-- 发动条件函数：确认召唤或反转召唤怪兽的玩家不是自己（即对方召唤·反转召唤）。
function c86871614.condition(e,tp,eg,ep,ev,re,r,rp)
	return ep~=tp
end
-- 发动目标函数：检查自己怪兽区有空位、召唤怪兽原本等级大于0且可特殊召唤对应属性的「克隆衍生物」；另注：此处仅用 CreateEffectRelation 未做取对象判定与登记，属真实脚本缺陷（详见 id 1）。
function c86871614.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local ec=eg:GetFirst()
	-- 检查自己怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and ec:GetOriginalLevel()>0
		-- 检查自己是否可以将具有对方那只怪兽原本攻守、等级、种族、属性的「克隆衍生物」特殊召唤。
		and Duel.IsPlayerCanSpecialSummonMonster(tp,86871615,0,TYPES_TOKEN_MONSTER,ec:GetBaseAttack(),ec:GetBaseDefense(),
			ec:GetOriginalLevel(),ec:GetOriginalRace(),ec:GetOriginalAttribute()) end
	ec:CreateEffectRelation(e)
	-- 登记本次效果包含生成1只衍生物的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记本次效果包含特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- 效果处理函数：确认那只怪兽仍与本效果关联且为表侧表示，并再次校验自己有空位且可特殊召唤对应数值的衍生物。
function c86871614.activate(e,tp,eg,ep,ev,re,r,rp)
	local ec=eg:GetFirst()
	if not ec:IsRelateToEffect(e) or ec:IsFacedown() then return end
	-- 检查自己怪兽区是否已无空位。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0
		-- 再次检查自己是否仍可特殊召唤具有目标原本数值的「克隆衍生物」。
		or not Duel.IsPlayerCanSpecialSummonMonster(tp,86871615,0,TYPES_TOKEN_MONSTER,ec:GetBaseAttack(),ec:GetBaseDefense(),
			ec:GetOriginalLevel(),ec:GetOriginalRace(),ec:GetOriginalAttribute()) then return end
	ec:RegisterFlagEffect(86871614,RESET_EVENT+0x17a0000,0,0)
	-- 创建1只「克隆衍生物」（86871615）。
	local token=Duel.CreateToken(tp,86871615)
	-- 为衍生物赋予对方那只怪兽的原本攻击力（后续 e2～e5 分别赋予原本守备力、等级、种族、属性）。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SET_BASE_ATTACK)
	e1:SetValue(ec:GetBaseAttack())
	e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
	token:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_SET_BASE_DEFENSE)
	e2:SetValue(ec:GetBaseDefense())
	token:RegisterEffect(e2)
	local e3=e1:Clone()
	e3:SetCode(EFFECT_CHANGE_LEVEL)
	e3:SetValue(ec:GetOriginalLevel())
	token:RegisterEffect(e3)
	local e4=e1:Clone()
	e4:SetCode(EFFECT_CHANGE_RACE)
	e4:SetValue(ec:GetOriginalRace())
	token:RegisterEffect(e4)
	local e5=e1:Clone()
	e5:SetCode(EFFECT_CHANGE_ATTRIBUTE)
	e5:SetValue(ec:GetOriginalAttribute())
	token:RegisterEffect(e5)
	-- 将赋予了原本数值的「克隆衍生物」以表侧表示特殊召唤到自己场上。
	Duel.SpecialSummon(token,0,tp,tp,false,false,POS_FACEUP)
	-- 那只表侧表示怪兽被破坏送去墓地时这衍生物破坏。（不入连锁的持续触发效果）
	local de=Effect.CreateEffect(e:GetHandler())
	de:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	de:SetRange(LOCATION_MZONE)
	de:SetCode(EVENT_TO_GRAVE)
	de:SetCondition(c86871614.descon)
	de:SetOperation(c86871614.desop)
	de:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
	token:RegisterEffect(de)
end
-- 筛选因破坏送去墓地且带有 86871614 标记的对应怪兽。
function c86871614.dfilter(c)
	return c:IsReason(REASON_DESTROY) and c:GetFlagEffect(86871614)~=0
end
-- 衍生物自毁条件函数：送去墓地的卡片组中存在带有标记且因破坏送墓的原怪兽。
function c86871614.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c86871614.dfilter,1,nil)
end
-- 衍生物自毁处理函数：将这只衍生物因效果破坏。
function c86871614.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 将本效果的持有者（「克隆衍生物」）以效果原因破坏。
	Duel.Destroy(e:GetHandler(),REASON_EFFECT)
end
