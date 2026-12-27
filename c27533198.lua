--ハーピィ・レディ三姉妹・TX
-- 效果：
-- 「鹰身女郎」怪兽×3
-- 这张卡用融合召唤才能从额外卡组特殊召唤。
-- ①：这张卡的卡名只要在场上·墓地存在当作「鹰身女郎」使用。
-- ②：这张卡的攻击力上升自己墓地的「鹰身女郎」数量×500，对方不能把这张卡作为风属性以外的怪兽的效果的对象。
-- ③：自己·对方回合1次，可以发动。对方场上的魔法·陷阱卡全部破坏。
local s,id,o=GetID()
-- 初始化卡片效果：设置场上·墓地卡名变更为「鹰身女郎」、苏生限制、融合素材「鹰身女郎」怪兽×3，以及召唤条件e0、攻升与抗取对象永续效果e1/e2、二速破坏魔法陷阱效果e3。
function s.initial_effect(c)
	-- ①：这张卡的卡名只要在场上·墓地存在当作「鹰身女郎」（76812113）使用。
	aux.EnableChangeCode(c,76812113,LOCATION_MZONE+LOCATION_GRAVE)
	c:EnableReviveLimit()
	-- 融合素材要求：「鹰身女郎」字段（0x1064）怪兽×3，允许使用融合代替怪兽。
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1064),3,true)
	-- 这张卡用融合召唤才能从额外卡组特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SINGLE_RANGE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetRange(LOCATION_EXTRA)
	-- 设定特殊召唤条件数值函数为aux.fuslimit，即必须通过融合召唤（SUMMON_TYPE_FUSION）特殊召唤。
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	-- ②：这张卡的攻击力上升自己墓地的「鹰身女郎」数量×500
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- 对方不能把这张卡作为风属性以外的怪兽的效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.efilter)
	c:RegisterEffect(e2)
	-- ③：自己·对方回合1次，可以发动。对方场上的魔法·陷阱卡全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e3:SetCountLimit(1)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- ②效果攻击力增益计算函数：统计自己墓地中卡名为「鹰身女郎」（76812113）的卡片数量并乘以500。
function s.atkval(e,c)
	-- 返回自己墓地中卡名为「鹰身女郎」（76812113）的卡的数量乘以500作为攻击力上升值。
	return Duel.GetMatchingGroupCount(Card.IsCode,c:GetControler(),LOCATION_GRAVE,0,nil,76812113)*500
end
-- ②效果取对象抗性过滤函数：判断是否为对方（1-tp）发动的怪兽效果且来源非风属性怪兽。【缺陷提示】第50行存在多属性怪兽漏判问题。
function s.efilter(e,re,rp)
	-- 判定对方发动的怪兽效果来源是否不为风属性。【真实缺陷 YGO392】卡文为「风属性以外」，此处使用not re:GetHandler():IsAttribute(ATTRIBUTE_WIND)，面对同时拥有风属性及其他属性的多属性怪兽会返回false导致漏判（官方FAQ fid=23509：含该属性的多属性怪兽同时视作该属性以外）；应改用re:GetHandler():IsNonAttribute(ATTRIBUTE_WIND)或IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_WIND)。
	return re:IsActiveType(TYPE_MONSTER) and not re:GetHandler():IsAttribute(ATTRIBUTE_WIND) and rp==1-e:GetHandlerPlayer()
end
-- ③效果的破坏对象过滤函数：检查卡片类型是否为魔法卡或陷阱卡。
function s.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ③效果的目标检查函数：确认对方场上至少存在1张魔法·陷阱卡，并设置破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检测对方场上是否存在至少1张魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上当前所有魔法·陷阱卡组成卡片组。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 设置连锁操作信息：将对方场上全部魔法·陷阱卡列为预计破坏对象。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ③效果的处理函数：重新获取对方场上所有魔法·陷阱卡并全部破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时获取对方场上全部魔法·陷阱卡。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因（REASON_EFFECT）将对方场上全部魔法·陷阱卡破坏。
	Duel.Destroy(sg,REASON_EFFECT)
end
