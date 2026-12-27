--RR－ブルーム・ヴァルチャー
-- 效果：
-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个，这些效果发动的回合，自己不是暗属性怪兽不能特殊召唤。
-- ①：自己场上没有鸟兽族怪兽以外的表侧表示怪兽存在的场合才能发动。这张卡和1只「急袭猛禽」怪兽从手卡特殊召唤。
-- ②：自己场上没有怪兽存在的场合，以包含这张卡的自己墓地2只4星以下的「急袭猛禽」怪兽为对象才能发动。那些怪兽守备表示特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册手卡起动特召效果e1、墓地起动苏生效果e2（共用同一卡名1回合1次计数），并注册暗属性以外特殊召唤的自定义活动计数器
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合只能有1次使用其中任意1个，①：自己场上没有鸟兽族怪兽以外的表侧表示怪兽存在的场合才能发动。这张卡和1只「急袭猛禽」怪兽从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己场上没有怪兽存在的场合，以包含这张卡的自己墓地2只4星以下的「急袭猛禽」怪兽为对象才能发动。那些怪兽守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id)
	e2:SetCost(s.spcost)
	e2:SetCondition(s.spcon2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
	-- 注册特殊召唤活动计数器，用于检查本回合内是否已特殊召唤过暗属性以外的怪兽
	Duel.AddCustomActivityCounter(id,ACTIVITY_SPSUMMON,s.counterfilter)
end
-- 计数器过滤条件：仅当特殊召唤的怪兽为表侧表示的暗属性怪兽时不计入违例次数
function s.counterfilter(c)
	return c:IsAttribute(ATTRIBUTE_DARK) and c:IsFaceup()
end
-- ①效果场况过滤条件：判断怪兽是否为鸟兽族以外的表侧表示怪兽
function s.cfilter(c)
	return c:IsFaceup() and not c:IsRace(RACE_WINDBEAST)
end
-- ①效果发动条件：判断自己怪兽区域不存在鸟兽族以外的表侧表示怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域是否不存在满足 s.cfilter 的非鸟兽族表侧表示怪兽
	return not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①②效果共用誓约代价：检查本回合未特召过暗属性以外的怪兽，并施加直到回合结束不能特召暗属性以外怪兽的限制
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检测：确认本回合玩家未进行过暗属性以外的怪兽特殊召唤（活动计数器为0）
	if chk==0 then return Duel.GetCustomActivityCount(id,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这些效果发动的回合，自己不是暗属性怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家注册上述持续至回合结束的暗属性特殊召唤誓约限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制目标函数：禁止特殊召唤非暗属性的怪兽
function s.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsAttribute(ATTRIBUTE_DARK)
end
-- ①效果手卡特召过滤条件：判断卡片是否为可以特殊召唤的「急袭猛禽」怪兽
function s.spfilter(c,e,tp)
	return c:IsSetCard(0xba) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果发动检测：确认自己怪兽区至少有2个空位、不受青眼精灵龙同时特召封锁、自身及手卡另1只「急袭猛禽」怪兽均可特召
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>1 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己手卡是否存在至少1只除自身外可特殊召唤的「急袭猛禽」怪兽
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,c,e,tp) end
	-- 设置当前连锁的操作信息为从手卡特殊召唤2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,LOCATION_HAND)
end
-- ①效果处理：检查空位与青眼精灵龙封锁及自身关联有效后，从手卡选1只「急袭猛禽」怪兽连同自身一起特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return end
	-- 向自己发送选择要特殊召唤的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从手卡选择1只除自身外可特殊召唤的「急袭猛禽」怪兽
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,c,e,tp)
	if g:GetCount()>0 then
		g:AddCard(c)
		-- 将选中的怪兽与这张卡一起表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果发动条件：判断自己怪兽区域没有怪兽存在
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区域内的怪兽数量是否为0
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)==0
end
-- ②效果墓地苏生过滤条件：判断卡片是否为4星以下且可以表侧守备表示特殊召唤的「急袭猛禽」怪兽
function s.spfilter2(c,e,tp)
	return c:IsSetCard(0xba) and c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
end
-- ②效果取对象与检测：确认自己怪兽区至少有2个空位、不受青眼精灵龙封锁、自身可作为对象且为4星以下并可特召，同时墓地存在另1只符合条件的「急袭猛禽」怪兽
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter2(chkc,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>1 and not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查这张卡自身是否可以被特殊召唤且等级在4星以下。【静态诊断 YGO311 核实为真实轻度缺陷/不一致：spop2 实际以 POS_FACEUP_DEFENSE 守备表示特殊召唤，且 spfilter2 显式传入了第6参数 POS_FACEUP_DEFENSE，而此处对自身的检查省略了该参数（默认 POS_FACEUP，包含攻击表示）。虽然本卡非连接怪兽，但在存在限制守备表示特殊召唤等表示形式封锁时可能导致发动条件误判，建议显式补齐 POS_FACEUP_DEFENSE】
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsLevelBelow(4)
		-- 检查自身可以成为效果对象，且墓地存在除自身外至少1只可作为对象且满足 s.spfilter2 的怪兽
		and c:IsCanBeEffectTarget(e) and Duel.IsExistingTarget(s.spfilter2,tp,LOCATION_GRAVE,0,1,c,e,tp) end
	-- 向自己发送选择要特殊召唤的卡片的提示消息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只除自身外4星以下可守备表示特召的「急袭猛禽」怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter2,tp,LOCATION_GRAVE,0,1,1,c,e,tp)
	g:AddCard(c)
	-- 将自身加入对象卡组并重新设置为当前连锁的对象
	Duel.SetTargetCard(g)
	-- 设置当前连锁的操作信息为从墓地特殊召唤所选的2只对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,2,0,LOCATION_GRAVE)
end
-- ②效果处理：检查空位与青眼精灵龙封锁后，将仍与连锁有联系的对象怪兽以表侧守备表示特殊召唤
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	local c=e:GetHandler()
	-- 获取当前连锁中仍与本效果有联系的全部对象怪兽
	local tg=Duel.GetTargetsRelateToChain()
	if tg:GetCount()>0 then
		-- 将对象怪兽以表侧守备表示特殊召唤到自己场上
		Duel.SpecialSummon(tg,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
	end
end
