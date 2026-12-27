--氷の魔妖－雪娘
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡在手卡·墓地存在，自己场上有「冰之魔妖-雪娘」以外的「魔妖」卡存在的场合才能发动。这张卡特殊召唤。那之后，从卡组把1只不死族怪兽送去墓地。
-- ②：只要这张卡在怪兽区域存在，自己不是「魔妖」怪兽不能从额外卡组特殊召唤。
function c72700231.initial_effect(c)
	-- ①：这张卡在手卡·墓地存在，自己场上有「冰之魔妖-雪娘」以外的「魔妖」卡存在的场合才能发动。这张卡特殊召唤。那之后，从卡组把1只不死族怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(72700231,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,72700231)
	e1:SetCondition(c72700231.condition)
	e1:SetTarget(c72700231.target)
	e1:SetOperation(c72700231.operation)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，自己不是「魔妖」怪兽不能从额外卡组特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e2:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e2:SetTargetRange(1,0)
	e2:SetTarget(c72700231.sslimit)
	c:RegisterEffect(e2)
end
-- 筛选自己场上除「冰之魔妖-雪娘」(72700231)以外的表侧表示「魔妖」(0x121)卡
function c72700231.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x121) and not c:IsCode(72700231)
end
-- ①效果的发动条件：检查自己场上是否存在除自身以外的表侧表示「魔妖」卡
function c72700231.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 调用IsExistingMatchingCard检查自己场上(LOCATION_ONFIELD)是否存在满足cfilter条件的卡
	return Duel.IsExistingMatchingCard(c72700231.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- 筛选卡组中可送去墓地的不死族(RACE_ZOMBIE)怪兽
function c72700231.tgfilter(c)
	return c:IsRace(RACE_ZOMBIE) and c:IsAbleToGrave()
end
-- ①效果的目标检查：确认主要怪兽区有空位、自身能特殊召唤，且卡组存在可送去墓地的不死族怪兽
function c72700231.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否有至少1个空位（>0）
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己卡组中是否存在至少1只满足tgfilter条件的不死族怪兽
		and Duel.IsExistingMatchingCard(c72700231.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置当前连锁的操作信息：预计将自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 设置当前连锁的操作信息：预计从自己卡组把1只卡送去墓地
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
end
-- ①效果的结算处理：若自身仍与效果有联系则特殊召唤自身，成功后从卡组选择1只不死族怪兽，经BreakEffect()后送去墓地
function c72700231.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧表示特殊召唤到自己场上，并确认特殊召唤成功（>0）
	if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 向玩家tp发送提示消息“请选择要送去墓地的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
		-- 让玩家tp从自己卡组选择1只可送去墓地的不死族怪兽
		local g=Duel.SelectMatchingCard(tp,c72700231.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 中断当前效果处理，使“特殊召唤”与“从卡组送去墓地”视为不同时处理（对应卡文“那之后”）
			Duel.BreakEffect()
			-- 【脚本缺陷 YGO402】发动型效果e1的Operation调用了Duel.SendtoGrave且Target中也已设置CATEGORY_TOGRAVE的OperationInfo，但第9行e1:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了+CATEGORY_TOGRAVE，会导致依赖re:IsHasCategory(CATEGORY_TOGRAVE)的卡牌效果或AI判定无法识别该效果包含送墓处理；应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE
			Duel.SendtoGrave(g,REASON_EFFECT)
		end
	end
end
-- ②效果的限制条件函数：阻止特殊召唤来自额外卡组(LOCATION_EXTRA)且不是「魔妖」(0x121)字段的怪兽
function c72700231.sslimit(e,c,sump,sumtype,sumpos,targetp,se)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsSetCard(0x121)
end
