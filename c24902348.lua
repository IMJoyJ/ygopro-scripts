--Archidux, the Squid Sorcerer
local s,id,o=GetID()
-- 初始化卡片效果：注册本卡的连接召唤手续以及①、②效果
function s.initial_effect(c)
	-- 设置连接召唤条件：水属性怪兽2只
	aux.AddLinkProcedure(c,aux.FilterBoolFunction(Card.IsLinkAttribute,ATTRIBUTE_WATER),2,2)
	c:EnableReviveLimit()
	-- ①：从自己场上把1张卡送去墓地才能发动。自己场上的全部水属性怪兽的攻击力·守备力直到回合结束时上升500。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.srcost)
	e1:SetTarget(s.atktg)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的状态，自己场上的其他水属性连接怪兽被对方的效果破坏的场合，把墓地的这张卡除外，以那之内的1只怪兽为对象才能发动。从自己的手卡·墓地把持有那个连接标记数值以下的等级的1只水属性怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e2:SetType(EFFECT_TYPE_TRIGGER_O+EFFECT_TYPE_FIELD)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.descon)
	-- 设置②效果的发动代价为将墓地的这张卡除外
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 过滤条件：场上表侧表示的水属性怪兽
function s.atkfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER)
end
-- 代价过滤条件：可作为代价送去墓地且送墓后自己场上仍留有表侧表示水属性怪兽的卡
function s.costfilter(c,tp)
	-- 检查该卡是否可作为代价送墓，且除此之外自己怪兽区仍有至少1只表侧表示的水属性怪兽
	return Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_MZONE,0,1,c,tp) and c:IsAbleToGraveAsCost()
end
-- ①效果的发动代价：从自己场上选择1张满足条件的卡送去墓地
function s.srcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在可作为①效果代价送去墓地的卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_ONFIELD,0,1,nil,tp) end
	-- 向自己发送「请选择要送去墓地的卡」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己场上选择1张可作为代价送去墓地的卡
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp)
	-- 将选择的卡作为代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ①效果的目标检查：确认自己怪兽区存在表侧表示的水属性怪兽
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少1只表侧表示的水属性怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_MZONE,0,1,nil) end
end
-- ①效果的效果处理：使自己场上全部表侧表示的水属性怪兽直到回合结束时攻击力·守备力上升500
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区全部表侧表示的水属性怪兽
	local g=Duel.GetMatchingGroup(s.atkfilter,tp,LOCATION_MZONE,0,nil)
	-- 遍历获取到的每一只水属性怪兽
	for tc in aux.Next(g) do
		-- 使该怪兽的攻击力（及守备力）直到回合结束时上升500。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(500)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		local e2=e1:Clone()
		e2:SetCode(EFFECT_UPDATE_DEFENSE)
		tc:RegisterEffect(e2)
	end
end
-- 被破坏卡的过滤条件：原本在自己怪兽区表侧或所属的水属性连接怪兽且因效果被破坏
function s.cfilter(c,tp)
	return c:IsReason(REASON_EFFECT) and c:IsType(TYPE_LINK) and c:GetPreviousAttributeOnField()&ATTRIBUTE_WATER~=0
		and c:IsPreviousLocation(LOCATION_MZONE) and c:GetPreviousControler()==tp
end
-- ②效果的发动条件判断：自身未包含在被破坏卡中，且自己场上的水属性连接怪兽被对方的效果破坏
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,e:GetHandler(),tp) and not eg:IsContains(e:GetHandler()) and rp==1-tp
end
-- 特殊召唤过滤条件：等级在指定连接标记以下且可以特殊召唤的水属性怪兽
function s.spfilter(c,e,tp,lk)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsLevelBelow(lk)
end
-- ②效果的取对象过滤条件：可成为对象且存在等级在其连接值以下的可特召水属性怪兽的被破坏连接怪兽
function s.tgfilter(c,e,tp)
	local lk=c:GetLink()
	-- 检查被破坏连接怪兽是否符合条件、可成为对象，且手卡·墓地存在等级在其连接值以下的可特召水属性怪兽
	return s.cfilter(c,tp) and c:IsCanBeEffectTarget(e) and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp,lk)
end
-- ②效果的取对象及信息登记：从被破坏的连接怪兽中选1只为对象并登记从手卡·墓地特殊召唤的操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return eg:IsContains(chkc) and s.tgfilter(chkc,e,tp) end
	-- 检查是否存在可作为对象的被破坏连接怪兽，且自己怪兽区有可用空位
	if chk==0 then return eg:IsExists(s.tgfilter,1,nil,e,tp) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 向自己发送「请选择效果的对象」的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	local g=eg:FilterSelect(tp,s.tgfilter,1,1,nil,e,tp)
	-- 将选中的被破坏连接怪兽设为当前连锁的效果对象
	Duel.SetTargetCard(g)
	-- 登记从手卡·墓地特殊召唤1只怪兽的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_HAND+LOCATION_GRAVE)
end
-- ②效果的效果处理：从自己手卡·墓地选1只等级在对象连接标记以下的水属性怪兽表侧表示特殊召唤
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果所取的被破坏连接怪兽对象
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		-- 获取自己手卡·墓地中等级在对象连接标记以下且不受王家长眠之谷影响的可特召水属性怪兽
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,nil,e,tp,tc:GetLink())
		-- 检查存在满足条件的怪兽且自己怪兽区有可用空位
		if g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			-- 向自己发送「请选择要特殊召唤的卡」的选择提示
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 将选择的怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
