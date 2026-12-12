--白鴉の騎士マルト
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把场上的这张卡以外的自己的手卡·场上1张卡送去墓地才能发动。这张卡当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置，从卡组把「白鸦骑士 马特」以外的最多2只「白鸦」怪兽特殊召唤（同名卡最多1张）。
-- ②：这张卡是当作永续魔法卡使用的场合，怪兽的攻击宣言时以自己的魔法与陷阱区域1张「白鸦」怪兽卡为对象才能发动。那张卡特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册①的起动效果（送墓自身以外1张卡将自身当作永续魔法卡放置并从卡组特殊召唤最多2只「白鸦」怪兽）和②的诱发选发效果（攻击宣言时特殊召唤己方魔陷区1张「白鸦」怪兽卡），两效果1回合各能使用1次。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：把场上的这张卡以外的自己的手卡·场上1张卡送去墓地才能发动。这张卡当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置，从卡组把「白鸦骑士 马特」以外的最多2只「白鸦」怪兽特殊召唤（同名卡最多1张）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"从卡组特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡是当作永续魔法卡使用的场合，怪兽的攻击宣言时以自己的魔法与陷阱区域1张「白鸦」怪兽卡为对象才能发动。那张卡特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_ATTACK_ANNOUNCE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon2)
	e2:SetTarget(s.sptg2)
	e2:SetOperation(s.spop2)
	c:RegisterEffect(e2)
end
-- 过滤条件函数：检查卡片c是否可以作为代价送去墓地，且该卡与自身离场后己方主要怪兽区仍有空位，同时该卡离场后自身原本持有者的魔法与陷阱区域也有空位。
function s.cfilter1(c,e,tp)
	local g=Group.FromCards(c,e:GetHandler())
	-- 检查卡片c是否可以作为代价送去墓地，以及卡片c与自身离场后己方主要怪兽区域是否至少有1个可用空位。
	return c:IsAbleToGraveAsCost() and Duel.GetMZoneCount(tp,g)>0
		-- 检查卡片c离场后，自身原本持有者的魔法与陷阱区域是否至少有1个可用空位。
		and Duel.GetSZoneCount(e:GetHandler():GetOwner(),c)>0
end
-- ①效果的发动代价函数：确认己方手卡或场上有自身以外满足条件的卡，并选择其中1张送去墓地作为代价。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方手卡或场上存在至少1张自身以外且满足代价过滤条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter1,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,e:GetHandler(),e,tp) end
	-- 向己方玩家发送选择提示信息，提示选择要作为代价送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让己方玩家从手卡或场上选择1张自身以外满足代价过滤条件的卡。
	local g=Duel.SelectMatchingCard(tp,s.cfilter1,tp,LOCATION_HAND+LOCATION_ONFIELD,0,1,1,e:GetHandler(),e,tp)
	-- 将选出的1张卡作为发动代价送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
end
-- 过滤条件函数：判断卡组中的卡c是否为「白鸦骑士 马特」以外、可被此效果特殊召唤的「白鸦」怪兽。
function s.spfilter(c,e,tp)
	return not c:IsCode(id) and c:IsSetCard(0x1f1) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果的目标函数：确认卡组存在可特殊召唤的「白鸦」怪兽，并设置从卡组特殊召唤的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认己方卡组存在至少1只「白鸦骑士 马特」以外的可特殊召唤「白鸦」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	-- 设置连锁操作信息：预计从己方卡组特殊召唤至少1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理函数：将自身当作永续魔法卡在原本持有者的魔陷区表侧表示放置后，从卡组把最多2只卡名不同的其他「白鸦」怪兽表侧表示特殊召唤。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToChain() or c:IsImmuneToEffect(e) then return end
	-- 将自身以表侧表示移动放置到原本持有者的魔法与陷阱区域，并判断是否放置成功。
	if Duel.MoveToField(c,tp,e:GetHandler():GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 这张卡当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		c:RegisterEffect(e1)
		-- 获取己方当前可用的主要怪兽区域空位数量。
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		if ft<=0 then return end
		-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
		if ft>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
		local ct=math.min(ft,2)
		-- 从己方卡组获取所有满足条件的其他「白鸦」怪兽构成卡片组。
		local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_DECK,0,nil,e,tp)
		-- 向己方玩家发送选择提示信息，提示选择要从卡组特殊召唤的「白鸦」怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让己方玩家从满足条件的卡片组中选择1至上限数量（最多2只且受「青眼精灵龙」与空位限制）卡名互不相同的怪兽。
		local sg=g:SelectSubGroup(tp,aux.dncheck,false,1,ct)
		if sg then
			-- 将选出的「白鸦」怪兽以表侧表示特殊召唤到己方场上。
			Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
-- ②效果的发动条件函数：判断这张卡当前是否处于当作永续魔法卡使用的状态。
function s.spcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetType()==TYPE_SPELL+TYPE_CONTINUOUS
end
-- 过滤条件函数：判断卡片c是否为表侧表示且原本种类为怪兽的「白鸦」怪兽卡，并可被此效果特殊召唤。
function s.sfilter(c,e,tp)
	return c:IsCardType(TYPE_MONSTER)
		and c:IsSetCard(0x1f1)
		and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ②效果的目标检查前半部分：校验已选对象合法性，并在发动时确认己方怪兽区有空位且魔陷区存在可作为对象的「白鸦」怪兽卡。
function s.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_SZONE) and s.sfilter(chkc,e,tp) and chkc:IsControler(tp) end
	-- 发动检查：确认己方主要怪兽区域至少有1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认己方魔法与陷阱区域存在至少1张可作为对象并特殊召唤的「白鸦」怪兽卡。
		and Duel.IsExistingTarget(s.sfilter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	-- 向己方玩家发送选择提示信息，提示选择魔法与陷阱区域中要特殊召唤的「白鸦」怪兽卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让己方玩家选择自己魔法与陷阱区域的1张「白鸦」怪兽卡作为发动对象。
	local g=Duel.SelectTarget(tp,s.sfilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：将所选的对象卡设置为预计特殊召唤的卡片。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ②效果的处理函数：获取发动时指定的对象卡，若仍与当前连锁相关联则将其表侧表示特殊召唤到己方场上。
function s.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中指定的魔法与陷阱区域对象卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToChain() then
		-- 将对象的「白鸦」怪兽卡以表侧表示特殊召唤到己方场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
