--ハーピィ・レディ三姉妹・TX
local s,id,o=GetID()
-- 初始化卡片效果：设置卡名变更、苏生限制、融合素材手续，以及特召限制e0、攻击力增益e1、对象抗性e2和二速破坏效果e3。
function s.initial_effect(c)
	-- 设置此卡在怪兽区域和墓地存在期间，卡名当作76812113（「鹰身女郎」）使用。
	aux.EnableChangeCode(c,76812113,LOCATION_MZONE+LOCATION_GRAVE)
	c:EnableReviveLimit()
	-- 添加融合召唤手续：需要3只字段为0x1064（「鹰身女郎」）的怪兽作为融合素材（允许使用融合代替素材）。
	aux.AddFusionProcFunRep(c,aux.FilterBoolFunction(Card.IsFusionSetCard,0x1064),3,true)
	-- 这张卡从额外卡组只能用融合召唤特殊召唤。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_SINGLE_RANGE)
	e0:SetCode(EFFECT_SPSUMMON_CONDITION)
	e0:SetRange(LOCATION_EXTRA)
	-- 设置特殊召唤限制值为aux.fuslimit，限定此卡只能通过融合召唤登场。
	e0:SetValue(aux.fuslimit)
	c:RegisterEffect(e0)
	-- ①：这张卡的攻击力上升自己墓地的「鹰身女郎」数量×500。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.atkval)
	c:RegisterEffect(e1)
	-- ②：这张卡不会成为风属性以外的对方怪兽的效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.efilter)
	c:RegisterEffect(e2)
	-- ③：1回合1次，自己·对方回合可以发动。对方场上的魔法·陷阱卡全部破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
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
-- 攻击力增益值计算函数：统计己方墓地中卡号为76812113的卡数量并乘以500。
function s.atkval(e,c)
	-- 返回自己墓地中卡号为76812113（「鹰身女郎」）的卡片数量乘以500的数值。
	return Duel.GetMatchingGroupCount(Card.IsCode,c:GetControler(),LOCATION_GRAVE,0,nil,76812113)*500
end
-- 对象抗性过滤函数：判定发动源为对方玩家且非风属性怪兽卡的效果（使其无法以本卡为对象）。
function s.efilter(e,re,rp)
	return re:IsActiveType(TYPE_MONSTER) and not re:GetHandler():IsAttribute(ATTRIBUTE_WIND) and rp==1-e:GetHandlerPlayer()
end
-- 破坏目标过滤函数：筛选魔法卡或陷阱卡。
function s.desfilter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- 效果e3目标检测与信息设置函数：确认对方场上有魔陷卡，并登记破坏对方场上全部魔陷的操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：检查对方场上是否存在至少1张满足s.desfilter条件的魔法·陷阱卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上所有满足s.desfilter条件的魔法·陷阱卡片组sg。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 向引擎登记破坏卡片组sg（数量为sg总数）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- 效果e3处理函数：获取对方场上当前所有的魔法·陷阱卡并全部破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方场上所有满足s.desfilter条件的魔法·陷阱卡片组sg。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_ONFIELD,nil)
	-- 以效果原因破坏卡片组sg中的所有卡片。
	Duel.Destroy(sg,REASON_EFFECT)
end
