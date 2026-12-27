--破壊竜ガンドラＧ
-- 效果：
-- 这个卡名的①③的效果1回合各能使用1次。
-- ①：自己场上有「光之黄金柜」存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡的攻击力上升除外状态的卡数量×300。
-- ③：把基本分支付一半才能发动。场上的其他卡全部破坏并除外。那之后，从卡组把有「光之黄金柜」的卡名记述的1只7星以下的怪兽特殊召唤。这个效果特殊召唤的怪兽的等级上升这个效果破坏的卡数量的数值。
local s,id,o=GetID()
-- 卡片初始化函数：注册「光之黄金柜」卡名记述列表，以及①手卡特召、②攻击力上升、③支付一半LP全场炸卡除外并特召升星三个效果。
function s.initial_effect(c)
	-- 记录本卡效果文本中记述了「光之黄金柜」(79791878)的卡名。
	aux.AddCodeList(c,79791878)
	-- ②：这张卡的攻击力上升除外状态的卡数量×300。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.value)
	c:RegisterEffect(e1)
	-- ①：自己场上有「光之黄金柜」存在的场合才能发动。这张卡从手卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"从手卡特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.condition)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ③：把基本分支付一半才能发动。场上的其他卡全部破坏并除外。那之后，从卡组把有「光之黄金柜」的卡名记述的1只7星以下的怪兽特殊召唤。这个效果特殊召唤的怪兽的等级上升这个效果破坏的卡数量的数值。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"卡片破坏"
	e3:SetCategory(CATEGORY_DESTROY+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,id+o)
	e3:SetCondition(s.descon)
	e3:SetCost(s.descost)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
end
-- ②效果数值计算函数：计算并返回当前双方除外区卡片总数乘以300的数值。
function s.value(e,c)
	-- 获取双方除外区的卡片总数并乘以300作为攻击力上升量。
	return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_REMOVED,LOCATION_REMOVED)*300
end
-- 过滤函数：筛选表侧表示的「光之黄金柜」(79791878)。
function s.cfilter(c)
	return c:IsCode(79791878) and c:IsFaceup()
end
-- ①效果发动条件：检查自己场上是否存在表侧表示的「光之黄金柜」。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上是否存在至少1张表侧表示的「光之黄金柜」。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
-- ①效果目标函数：检查自己主要怪兽区是否有空位且这张卡自身可以被特殊召唤。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个空格。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置特殊召唤的操作信息（目标为这张卡自身，数量1）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果处理函数：若这张卡仍与效果保持联系，则将其从手卡表侧表示特殊召唤到自己场上。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以效果表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤函数：筛选卡名记述有「光之黄金柜」、等级7以下且可以被特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	-- 检查怪兽是否记述了「光之黄金柜」、可被本效果特殊召唤且等级在7星以下。
	return aux.IsCodeListed(c,79791878) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and c:IsLevelBelow(7)
end
-- ③效果发动条件：检查自己卡组是否存在至少1只满足条件的待特殊召唤怪兽。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己卡组是否存在符合条件的7星以下记述「光之黄金柜」怪兽。
	return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
end
-- ③效果代价函数：无条件允许发动，并在发动时支付自己当前基本分的一半（向下取整）。
function s.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 让玩家支付当前LP一半的数值（向下取整）作为发动代价。
	Duel.PayLPCost(tp,math.floor(Duel.GetLP(tp)/2))
end
-- ③效果目标函数：检查场上是否存在其他卡且玩家能够除外卡片，并设置破坏和从卡组特殊召唤的操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查场上是否存在至少1张除自身以外的卡，且自己当前处于可以进行除外操作的状态。
	if chk==0 then return Duel.IsExistingMatchingCard(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c) and Duel.IsPlayerCanRemove(tp) end
	-- 获取场上除自身以外所有可被除外的卡组（用于设置破坏操作信息）。
	local sg=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,c)
	-- 设置破坏的操作信息（目标为sg，数量为sg的张数）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
	-- 设置特殊召唤的操作信息（预计从卡组特殊召唤1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,LOCATION_DECK)
end
-- ③效果处理函数：破坏并除外场上其他所有卡，若有卡被破坏且有卡被除外（或破坏了衍生物且可除外），则中断效果后从卡组特召1只符合条件的怪兽并使其等级上升破坏的卡数。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取场上除仍与本效果保持联系的自身以外的所有卡片组。
	local sg=Duel.GetMatchingGroup(nil,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,aux.ExceptThisCard(e))
	-- 记录被破坏对象中是否包含衍生物且自己能除外卡片（衍生物离场后会直接消失不会进入除外区）。
	local rtc=sg:IsExists(Card.IsType,1,nil,TYPE_TOKEN) and Duel.IsPlayerCanRemove(tp)
	-- 以效果破坏sg并指定破坏去向为除外区，返回实际被破坏的卡片数量ct。
	local ct=Duel.Destroy(sg,REASON_EFFECT,LOCATION_REMOVED)
	if ct==0 then return end
	local rg=sg:Filter(Card.IsLocation,nil,LOCATION_REMOVED)
	if not rtc and rg:GetCount()==0 then return end
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从卡组选择1只满足条件的记述「光之黄金柜」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc then
		-- 插入效果中断，使破坏除外与之后的特殊召唤视为不同时处理。
		Duel.BreakEffect()
		-- 将选中的怪兽以表侧表示从卡组特殊召唤到自己场上，并在成功特召1只时执行后续等级上升处理。
		if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)==1 then
			-- 这个效果特殊召唤的怪兽的等级上升这个效果破坏的卡数量的数值。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_LEVEL)
			e1:SetValue(ct)
			-- 【脚本缺陷/YGO334】设置效果重置标记时多写了 RESET_DISABLE：本效果 e1 的 owner 是「破坏龙 甘多拉·禁忌」(c)，handler 是从卡组特召的怪兽(tc)，两者不同（owner ~= handler），ocgcore 会强行剥离 RESET_DISABLE 使其失效。虽然按 OCG 裁定其他卡赋予的等级上升本就不应因 tc 自身无效而重置（剥离后实战结果反而正确），但脚本中属于无效冗余标记，应删去 RESET_DISABLE。
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			tc:RegisterEffect(e1)
		end
	end
end
