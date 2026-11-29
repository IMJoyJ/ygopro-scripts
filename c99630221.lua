--Tigress in Silent Repose
local s,id,o=GetID()
-- 初始化卡片效果，注册召唤·特召时指定对方魔陷为对象的效果、离场时破坏对象的诱发连续效果，以及送墓苏生效果
function s.initial_effect(c)
	-- ①：这张卡召唤·特殊召唤的场合，以对方场上1张魔法·陷阱卡为对象才能发动。只要这张卡在场上表侧表示存在，就把那张卡持续选为对象。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- 这张卡从场上离开的场合，把作为这张卡①效果的对象的卡破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e3:SetCode(EVENT_LEAVE_FIELD)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	-- ②：这张卡从手卡·场上送去墓地的场合，把自己场上1张魔法·陷阱卡送去墓地才能发动。这张卡特殊召唤。这个效果特殊召唤的这张卡从场上离开的场合除外。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,1))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_TO_GRAVE)
	e4:SetCountLimit(1,id+o)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCondition(s.spcon)
	e4:SetCost(s.spcost)
	e4:SetTarget(s.sptg)
	e4:SetOperation(s.spop)
	c:RegisterEffect(e4)
end
-- ①效果对象过滤函数，筛选魔法卡或陷阱卡
function s.filter(c)
	return c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ①效果取对象函数，检查对方场上是否存在魔法·陷阱卡并选择其中1张作为对象
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) and s.filter(chkc) end
	-- 检查对方场上是否存在至少1张可作为对象的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingTarget(s.filter,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 提示玩家tp选择效果的对象卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从对方场上选择1张魔法·陷阱卡作为对象
	Duel.SelectTarget(tp,s.filter,tp,0,LOCATION_ONFIELD,1,1,nil)
end
-- ①效果处理函数，确认这张卡与对象卡都与连锁相关后建立持续对象关联
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前效果指定的对象卡
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if c:IsRelateToChain() and tc:IsRelateToChain() then
		c:SetCardTarget(tc)
	end
end
-- 离场破坏处理函数，获取这张卡持续指定的对象卡并在其仍在场上时将其破坏
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	if tc and tc:IsOnField() then
		-- 以效果原因破坏关联的对象卡tc
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ②效果发动条件函数，判断这张卡送去墓地前的位置是否为手卡或场上
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_HAND+LOCATION_ONFIELD)
end
-- ②效果代价过滤函数，筛选自己场上可作为代价送去墓地的魔法·陷阱卡，且送墓后自己怪兽区仍有空位
function s.costfilter(c,tp)
	-- 检查卡为魔法或陷阱、可作为代价送墓，且其离场后自己怪兽区空位数大于0
	return c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,c)>0
end
-- ②效果代价函数，从自己场上选1张满足条件的魔法·陷阱卡送去墓地
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己场上是否存在满足代价条件的魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_ONFIELD,0,1,nil,tp) end
	-- 提示玩家tp选择要作为代价送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己场上选择1张满足条件的魔法·陷阱卡
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_ONFIELD,0,1,1,nil,tp)
	-- 将选中的魔法·陷阱卡以支付代价的原因送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- ②效果目标检查与信息登记函数，确认这张卡可以特殊召唤并登记特殊召唤操作
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记将这张卡自身特殊召唤的操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果处理函数，将这张卡表侧表示特殊召唤并为其附加离场时除外效果
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查这张卡仍与当前连锁相关，并以表侧表示将其特殊召唤到自己场上
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
		-- 这个效果特殊召唤的这张卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		e1:SetValue(LOCATION_REMOVED)
		c:RegisterEffect(e1,true)
	end
end
