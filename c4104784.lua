--バニリン・ソフト
local s,id,o=GetID()
-- 初始化卡片效果：注册发动效果(e1)、加攻永续效果(e2)、从墓地特召2只通常怪兽的二速效果(e3)以及特定通常怪兽特召或攻击宣言时回收墓地卡片的效果(e4/e5)
function s.initial_effect(c)
	-- 这张卡在伤害步骤的伤害计算前也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP)
	e1:SetHintTiming(TIMING_DAMAGE_STEP)
	-- 设置发动条件：必须满足aux.dscon（非伤害步骤或伤害计算前）
	e1:SetCondition(aux.dscon)
	c:RegisterEffect(e1)
	-- ①：只要自己场上有衍生物以外的表侧表示通常怪兽2只以上存在，自己场上的通常怪兽的攻击力上升1000。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	-- 设置e2的影响对象过滤条件：自己怪兽区域的通常怪兽
	e2:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_NORMAL))
	e2:SetCondition(s.atkcon)
	e2:SetValue(1000)
	c:RegisterEffect(e2)
	-- ②：自己·对方回合，以自己墓地种族·属性·等级全部不同的2只通常怪兽为对象才能发动。那些怪兽特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_SZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1,id)
	e3:SetTarget(s.sptg)
	e3:SetOperation(s.spop)
	c:RegisterEffect(e3)
	-- ③：等级5以上且原本攻击力·原本守备力都是2000以下的通常怪兽特殊召唤的场合或者攻击宣言时才能发动。从自己墓地把1张卡加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetCategory(CATEGORY_TOHAND)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_SPSUMMON_SUCCESS)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.thcon)
	e4:SetTarget(s.thtg)
	e4:SetOperation(s.thop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EVENT_ATTACK_ANNOUNCE)
	e5:SetProperty(0)
	c:RegisterEffect(e5)
end
-- 过滤函数：判断是否为衍生物以外的表侧表示通常怪兽
function s.atkfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_NORMAL) and not c:IsType(TYPE_TOKEN)
end
-- e2的适用条件：检查自己怪兽区域是否存在至少2只衍生物以外的表侧表示通常怪兽
function s.atkcon(e)
	-- 确认效果控制者的怪兽区域存在2只以上满足s.atkfilter条件的怪兽
	return Duel.IsExistingMatchingCard(s.atkfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,2,nil)
end
-- 过滤函数：判断是否为墓地中可被取对象且可特殊召唤的通常怪兽
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_NORMAL) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsCanBeEffectTarget(e)
end
-- 卡组检查函数：确认所选怪兽组的种族、属性和等级互不相同
function s.gcheck(g)
	return g:GetClassCount(Card.GetRace)==g:GetCount()
		and g:GetClassCount(Card.GetAttribute)==g:GetCount()
		and g:GetClassCount(Card.GetLevel)==g:GetCount()
end
-- e3的效果对象检查：检查青眼精灵龙限制、怪兽区2个以上空位及墓地存在2只种族·属性·等级均不同的通常怪兽，选择作为对象并设置操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 获取自己墓地中所有满足s.spfilter条件的通常怪兽（排除本卡自身）
	local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE,0,e:GetHandler(),e,tp)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区域是否至少有2个空位
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		and g:CheckSubGroup(s.gcheck,2,2) end
	-- 向玩家发送提示：选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	local sg=g:SelectSubGroup(tp,s.gcheck,false,2,2)
	-- 将选中的2只通常怪兽设为本次效果的对象
	Duel.SetTargetCard(sg)
	-- 设置操作信息：将特殊召唤选作对象的2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,sg,2,0,0)
end
-- e3的效果处理：检查场位与王家长眠之谷及青眼精灵龙限制后，将与连锁相关的对象怪兽表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前自己怪兽区域的可用空位数ft
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	-- 获取仍与当前连锁相关且不受王家长眠之谷影响的对象怪兽组
	local g=Duel.GetTargetsRelateToChain():Filter(aux.NecroValleyFilter(),nil)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if g:GetCount()>=2 and ft>=2 and Duel.IsPlayerAffectedByEffect(tp,59822133) then return end
	local sg=g
	if g:GetCount()>ft then
		-- 向玩家发送提示：选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		sg=g:Select(tp,ft,ft,nil)
	end
	-- 将最终确定的怪兽组表侧表示特殊召唤到自己场上
	Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
end
-- 过滤函数：判断是否为表侧表示、5星以上且原本攻守均在2000以下的通常怪兽
function s.thfilter(c)
	return c:IsType(TYPE_NORMAL) and c:IsLevelAbove(5) and c:GetBaseAttack()<=2000 and c:GetBaseDefense()<=2000
		and c:IsFaceup()
end
-- e4/e5的发动条件：检查事件卡片组中是否存在满足s.thfilter条件的怪兽
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.thfilter,1,nil)
end
-- e4/e5的效果对象检查：确认自己墓地存在可加入手卡的卡并设置操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己墓地是否存在能加入手卡的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsAbleToHand,tp,LOCATION_GRAVE,0,1,nil) end
	-- 设置操作信息：将从自己墓地把1张卡加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- e4/e5的效果处理：从自己墓地选择1张不受王家长眠之谷影响且可回手卡的卡加入自己手卡
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家发送提示：选择要返回手卡的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让玩家从自己墓地选择1张满足条件且不受王家长眠之谷影响的卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(Card.IsAbleToHand),tp,LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 显示所选卡片被选为对象的动画提示
		Duel.HintSelection(g)
		-- 将选中的墓地卡片以效果加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
