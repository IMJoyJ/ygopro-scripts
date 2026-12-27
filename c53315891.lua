--合神竜ティマイオス
-- 效果：
-- 「传说的骑士 克里底亚」＋「传说的骑士 赫谟」＋「传说的骑士 蒂迈欧」
-- 把自己场上的上记卡送去墓地的场合才能特殊召唤（不需要「融合」）。
-- ①：这张卡不受其他卡的效果影响。
-- ②：这张卡进行战斗的伤害计算时才能发动。这张卡的攻击力·守备力变成和场上的怪兽的最高攻击力相同。
-- ③：这张卡被战斗破坏时才能发动。选自己的手卡·卡组·墓地3只「传说的骑士」怪兽无视召唤条件特殊召唤。
function c53315891.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加融合素材定义：「传说的骑士 克里底亚」(80019195)＋「传说的骑士 赫谟」(85800949)＋「传说的骑士 蒂迈欧」(84565800)，允许替代素材与简易融合（后续被 e1 限制只能接触融合）
	aux.AddFusionProcCode3(c,80019195,85800949,84565800,true,true)
	-- 添加接触融合召唤手续：将自己场上上述素材卡送去墓地作为代价特殊召唤（不需要「融合」）
	aux.AddContactFusionProcedure(c,Card.IsAbleToGraveAsCost,LOCATION_ONFIELD,0,Duel.SendtoGrave,REASON_COST)
	-- 把自己场上的上记卡送去墓地的场合才能特殊召唤（不需要「融合」）。（通过未设置 value 的 EFFECT_SPSUMMON_CONDITION 禁止融合召唤等其他方式特殊召唤，且该限制不可无效、不可复制）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	c:RegisterEffect(e1)
	-- ①：这张卡不受其他卡的效果影响。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetValue(c53315891.efilter)
	c:RegisterEffect(e3)
	-- ②：这张卡进行战斗的伤害计算时才能发动。这张卡的攻击力·守备力变成和场上的怪兽的最高攻击力相同。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e4:SetCondition(c53315891.atkcon)
	e4:SetTarget(c53315891.atktg)
	e4:SetOperation(c53315891.atkop)
	c:RegisterEffect(e4)
	-- ③：这张卡被战斗破坏时才能发动。选自己的手卡·卡组·墓地3只「传说的骑士」怪兽无视召唤条件特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_BATTLE_DESTROYED)
	e5:SetTarget(c53315891.sptg)
	e5:SetOperation(c53315891.spop)
	c:RegisterEffect(e5)
end
-- ①效果免疫过滤函数：仅排除本卡自身效果（即不受其他任何卡的效果影响）
function c53315891.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end
-- ②效果发动条件函数：判断这张卡是否正在进行战斗（攻击怪兽或攻击对象）
function c53315891.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查本卡是否为当前战斗的攻击方或被攻击方
	return c==Duel.GetAttacker() or c==Duel.GetAttackTarget()
end
-- ②效果发动检测函数：筛选场上除自身外的表侧怪兽并取最高攻击力，确认与自身当前攻击力不同（注：脚本排除了自身且未判断守备力差异）
function c53315891.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then
		-- 获取双方怪兽区除本卡外所有表侧表示怪兽组成的卡片组
		local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,c)
		if g:GetCount()==0 then return false end
		local g1,atk=g:GetMaxGroup(Card.GetAttack)
		return not c:IsAttack(atk)
	end
end
-- ②效果处理函数：取场上除自身外表侧怪兽的最高攻击力，若大于0且自身仍在场上表侧关联，将自身攻守变成该数值
function c53315891.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 重新获取双方怪兽区除本卡外所有表侧表示怪兽组成的卡片组
	local g=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,c)
	if g:GetCount()==0 then return end
	local g1,atk=g:GetMaxGroup(Card.GetAttack)
	if c:IsRelateToEffect(e) and c:IsFaceup() and atk>0 then
		-- 这张卡的攻击力·守备力变成和场上的怪兽的最高攻击力相同。（注：SetReset 缺少 RESET_DISABLE，详见第67行诊断；且因 atk>0 判断，最高攻为0时不会适用）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_SET_ATTACK_FINAL)
		-- 规范缺陷/低风险潜在缺陷（YGO401）：e1（以及 Clone 的 e2）为 owner==handler==c 的自身攻守变更发动效果，未在 SetReset 中包含 +RESET_DISABLE。按官方 FAQ 18191，自身攻守变更效果在自身被无效时应永久失去适用（尤其明确注明原本攻击力「?」的怪兽归零），临时无效结束后不应回弹。由于本卡①具有全抗（不受其他卡效果影响），常规对局中后发泡影/效遮/技抽无法无效它、先发技抽则会直接阻止②结算注册 e1/e2，实战极少触发回弹；但为严格对齐 FAQ 18191 并防边界情形（如失去抗性后被无效），建议改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)（e2 自动继承）
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(atk)
		c:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_SET_DEFENSE_FINAL)
		c:RegisterEffect(e2)
	end
end
-- ③效果过滤函数：筛选卡名带有「传说的骑士」(0xa0)且可无视召唤条件（不无视苏生限制）特殊召唤的怪兽
function c53315891.spfilter(c,e,tp)
	return c:IsSetCard(0xa0) and c:IsCanBeSpecialSummoned(e,0,tp,true,false)
end
-- ③效果发动检测函数：检查不受「青眼精灵龙」限制、自己怪兽区至少有3个空位，且手卡·卡组·墓地合计有至少3只满足条件的「传说的骑士」怪兽
function c53315891.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区空位是否至少有3个
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=3
		-- 检查手卡·卡组·墓地(0x13)中是否存在至少3只可无视召唤条件特殊召唤的「传说的骑士」怪兽
		and Duel.IsExistingMatchingCard(c53315891.spfilter,tp,0x13,0,3,nil,e,tp) end
	-- 登记特殊召唤操作信息：预计从手卡·卡组·墓地特殊召唤3只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,3,tp,0x13)
end
-- ③效果处理函数：再次检查「青眼精灵龙」限制与3个空位，选出受王家长眠之谷过滤后的3只「传说的骑士」怪兽无视召唤条件表侧特殊召唤
function c53315891.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	-- 检查自己主要怪兽区空位不足3个则中断处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<3 then return end
	-- 获取手卡·卡组·墓地(0x13)中受王家长眠之谷检查过滤后可特殊召唤的「传说的骑士」怪兽组
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c53315891.spfilter),tp,0x13,0,nil,e,tp)
	if g:GetCount()>2 then
		-- 提示玩家选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local sg=g:Select(tp,3,3,nil)
		-- 将选出的3只怪兽无视召唤条件（不无视苏生限制）表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(sg,0,tp,tp,true,false,POS_FACEUP)
	end
end
