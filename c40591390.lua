--D-HERO ドレッドガイ
-- 效果：
-- 「幽狱之时计塔」的效果特殊召唤的场合，自己场上名字带有「命运英雄」的怪兽以外的自己怪兽全部破坏。那之后，可以从自己墓地把最多2只名字带有「命运英雄」的怪兽特殊召唤。这张卡特殊召唤的回合，自己场上的名字带有「命运英雄」的怪兽不会被破坏，对控制者的战斗伤害变成0。这张卡的攻击力·守备力变成自己场上除这张卡外的名字带有「命运英雄」的怪兽的原本攻击力合计数值。
function c40591390.initial_effect(c)
	-- 记录本卡效果文本中记载的卡名「幽狱之时计塔」（75041269）。
	aux.AddCodeList(c,75041269)
	-- ①：这张卡用「幽狱之时计塔」的效果特殊召唤的场合发动。以下适用。●除「命运英雄」怪兽外的自己场上的怪兽全部破坏。●可以从自己墓地把最多2只「命运英雄」怪兽特殊召唤。（注意：spop 结算墓地苏生时漏用 aux.NecroValleyFilter，存在真实缺陷 YGO384）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(40591390,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c40591390.spcon)
	e1:SetTarget(c40591390.sptg)
	e1:SetOperation(c40591390.spop)
	c:RegisterEffect(e1)
	-- ②：这张卡的特殊召唤时适用。这个回合中，自己场上的「命运英雄」怪兽不会被破坏，那些怪兽的战斗发生的对自己的战斗伤害变成0。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetOperation(c40591390.indop)
	c:RegisterEffect(e2)
	-- ③：这张卡的攻击力·守备力变成自己场上的其他的「命运英雄」怪兽的原本攻击力的合计值。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EFFECT_SET_ATTACK)
	e3:SetValue(c40591390.val)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_SET_DEFENSE)
	c:RegisterEffect(e4)
end
-- ①效果的发动条件：判定特殊召唤本卡的原因效果是否为「幽狱之时计塔」（75041269）。
function c40591390.spcon(e,tp,eg,ep,ev,re,r,rp)
	return re and re:GetHandler():IsCode(75041269)
end
-- 定义①效果前半段破坏处理的筛选条件：里侧表示怪兽，或不是「命运英雄」字段的怪兽。
function c40591390.desfilter(c)
	return c:IsFacedown() or not c:IsSetCard(0xc008)
end
-- ①效果的目标设置：获取自己场上非「命运英雄」或里侧表示的怪兽并登记破坏操作信息。
function c40591390.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取自己怪兽区所有里侧表示或非「命运英雄」字段的怪兽。
	local g=Duel.GetMatchingGroup(c40591390.desfilter,tp,LOCATION_MZONE,0,nil)
	-- 登记破坏效果的操作信息，目标为待破坏的自己场上怪兽。（补充提示：此处未同时登记墓地特召的 SetOperationInfo，但注意因本效果为前半段破坏＋后半段可选苏生的复合效果，若直接按王谷规则使整个连锁无效反而会误伤破坏部分，因此关键修复点在于 spop 内使用 aux.NecroValleyFilter）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 定义①效果后半段墓地苏生的筛选条件：字段为「命运英雄」（0xc008）且可以被特殊召唤。
function c40591390.spfilter(c,e,tp)
	return c:IsSetCard(0xc008) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的处理：先破坏自己场上除「命运英雄」外的所有怪兽，再在有空位时可选从自己墓地特殊召唤最多2只「命运英雄」怪兽。（缺陷提示：YGO384，第53行漏用 aux.NecroValleyFilter）
function c40591390.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时获取自己场上所有里侧表示或非「命运英雄」的怪兽。
	local g=Duel.GetMatchingGroup(c40591390.desfilter,tp,LOCATION_MZONE,0,nil)
	-- 以效果原因破坏自己场上所有里侧表示或非「命运英雄」的怪兽。
	Duel.Destroy(g,REASON_EFFECT)
	-- 破坏完成后获取自己怪兽区当前的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	if ft>2 then ft=2 end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 【真实缺陷 / YGO384】从自己墓地获取可特殊召唤的「命运英雄」怪兽时，未用 aux.NecroValleyFilter(c40591390.spfilter) 包裹过滤条件，且 sptg 未设置可触发王家长眠之谷自动无效的墓地 SetOperationInfo。实际影响：场上存在表侧表示「王家长眠之谷」时，本卡仍会非法从墓地特殊召唤「命运英雄」怪兽。正确思路：因①效果包含「破坏」与「墓地苏生」两段处理，应将此处改为 aux.NecroValleyFilter(c40591390.spfilter) 以在不误伤破坏部分的前提下正确拦截墓地苏生。
	g=Duel.GetMatchingGroup(c40591390.spfilter,tp,LOCATION_GRAVE,0,nil,e,tp)
	-- 若墓地存在可特殊召唤的「命运英雄」怪兽，询问玩家是否要特殊召唤。
	if g:GetCount()~=0 and Duel.SelectYesNo(tp,aux.Stringid(40591390,1)) then  --"是否要特殊召唤？"
		-- 中断效果处理，使后面的特殊召唤与前面的破坏视为不同时处理。
		Duel.BreakEffect()
		-- 向自己玩家发送选择要特殊召唤的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,1,ft,nil)
		-- 以表侧表示将选中的1至 ft 只「命运英雄」怪兽特殊召唤到自己场上。
		Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义②效果保护范围的筛选条件：自己场上表侧表示的「命运英雄」怪兽。
function c40591390.filter(e,c)
	return c:IsFaceup() and c:IsSetCard(0xc008)
end
-- ②效果的处理：在特殊召唤成功时立刻注册持续至回合结束的全局效果，使自己场上的「命运英雄」怪兽不会被战斗·效果破坏，且其战斗对自己造成的战斗伤害变为0。
function c40591390.indop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 注册②效果的三个场地持续效果（战破抗性、效破抗性、免除战斗伤害），以及③效果的辅助筛选与攻击力合计计算函数。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(c40591390.filter)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 注册赋予自己场上「命运英雄」怪兽战斗破坏抗性的回合限定效果。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 注册赋予自己场上「命运英雄」怪兽效果破坏抗性的回合限定效果。
	Duel.RegisterEffect(e2,tp)
	local e3=e1:Clone()
	e3:SetCode(EFFECT_AVOID_BATTLE_DAMAGE)
	-- 注册免除自己场上「命运英雄」怪兽战斗所造成对自己的战斗伤害的回合限定效果。
	Duel.RegisterEffect(e3,tp)
end
-- 定义③效果统计对象的筛选条件：表侧表示的「命运英雄」怪兽。
function c40591390.vfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xc008)
end
-- ③效果的数值计算函数：获取自己场上除自身以外的其他表侧表示「命运英雄」怪兽，返回其原本攻击力合计值。
function c40591390.val(e,c)
	-- 获取自己怪兽区中除自身（c）以外的所有表侧表示「命运英雄」怪兽组。
	local g=Duel.GetMatchingGroup(c40591390.vfilter,c:GetControler(),LOCATION_MZONE,0,c)
	return g:GetSum(Card.GetBaseAttack)
end
