--海晶乙女トゥルースハート
local s,id,o=GetID()
-- 卡片初始化函数，设置连接召唤手续，并注册连接召唤成功时从额外卡组特召的诱发效果，以及除外连接怪兽破坏对方场上卡的起动效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加连接召唤手续：需要2只以上「海晶少女」怪兽作为连接素材。
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkSetCard,0x12b),2)
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡用原本攻击力是0的连接怪兽为素材作连接召唤的场合才能发动。从额外卡组把1只连接3以下的「海晶少女」连接怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：从自己的场上（表侧表示）·墓地把1只连接怪兽除外才能发动。选对方场上1张卡破坏。这个回合，自己不能再为这个卡名的卡的效果把和为这个效果发动而除外的怪兽连接标记数量相同的怪兽除外。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCost(s.descost)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
end
-- 过滤连接素材：检查怪兽是否为原本攻击力为0的连接怪兽。
function s.matfilter(c)
	return c:IsLinkType(TYPE_LINK) and c:GetBaseAttack()==0
end
-- 效果①的发动条件函数：检查自身是否为连接召唤出场且连接素材中包含原本攻击力为0的连接怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsSummonType(SUMMON_TYPE_LINK) and c:GetMaterial():IsExists(s.matfilter,1,nil)
end
-- 过滤可特殊召唤的卡：属于「海晶少女」字段、连接3以下的连接怪兽，且满足从额外卡组特殊召唤的空位与条件。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x12b) and c:IsType(TYPE_LINK) and c:IsLinkBelow(3)
		-- 检查该怪兽能否被特殊召唤以及自己场上是否有可供其从额外卡组出场的空位。
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 效果①的目标函数：检查额外卡组中是否存在可特召的连接3以下「海晶少女」连接怪兽，并设置操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己额外卡组存在至少1张满足s.spfilter条件的「海晶少女」连接怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp) end
	-- 登记此效果包含从自己额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 效果①的效果处理函数：从额外卡组选择1只连接3以下的「海晶少女」连接怪兽表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送“请选择要特殊召唤的卡”的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己额外卡组中选择1只满足s.spfilter条件的「海晶少女」连接怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
	if g:GetCount()>0 then
		-- 将选中的连接怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤代价卡：自己场上表侧表示或墓地中、可以作为代价除外的连接怪兽。
function s.cfilter(c)
	return (c:IsFaceup() or c:IsLocation(LOCATION_GRAVE)) and c:IsAllCardTypes(TYPE_LINK+TYPE_MONSTER) and c:IsAbleToRemoveAsCost()
end
-- 效果②的代价函数：选择自己场上表侧或墓地1只连接怪兽表侧除外，并记录其连接标记数到标签中。
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己场上（表侧表示）或墓地存在至少1只满足s.cfilter条件的连接怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送“请选择要除外的卡”的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己场上（表侧表示）或墓地选择1只连接怪兽作为代价。
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_ONFIELD+LOCATION_GRAVE,0,1,1,nil)
	e:SetLabel(g:GetFirst():GetLink())
	-- 将选中的连接怪兽以表侧表示除外作为发动代价。
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
-- 效果②的目标函数：检查对方场上是否存在卡片，并设置破坏1张卡的操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认对方场上存在至少1张卡。
	if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取对方场上所有卡片构成的卡片组，用于声明破坏操作信息。
	local g=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_ONFIELD,nil)
	-- 登记此效果包含破坏对方场上1张卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 效果②的效果处理函数：选择对方场上1张卡破坏，并注册本回合禁止再为同名卡代价除外相同连接标记数怪兽的限制。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送“请选择要破坏的卡”的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 从对方场上选择1张卡。
	local g=Duel.SelectMatchingCard(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	if g:GetCount()>0 then
		-- 为选中的卡片显示被选为对象的动画提示。
		Duel.HintSelection(g)
		-- 用效果破坏所选的对方场上的卡。
		Duel.Destroy(g,REASON_EFFECT)
	end
	-- 这个回合，自己不能再为这个卡名的卡的效果把和除外的怪兽连接标记数量相同的怪兽除外。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_CANNOT_REMOVE)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.rmlimit)
	e1:SetLabel(e:GetLabel())
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册直到回合结束的除外代价限制效果。
	Duel.RegisterEffect(e1,tp)
end
-- 除外限制目标函数：禁止因同名卡效果的代价而除外与已记录连接标记数相同的怪兽。
function s.rmlimit(e,c,tp,r,re)
	return c:GetLink()==e:GetLabel() and re and re:GetHandler():IsCode(id) and r&REASON_COST~=0
end
