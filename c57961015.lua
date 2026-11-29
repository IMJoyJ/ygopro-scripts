--No.96 ブラック・マリオネッター
local s,id,o=GetID()
-- 初始化卡片效果，设置超量召唤手续、苏生限制，并注册提升攻击力的①效果与送墓特召墓地怪兽的②效果。
function s.initial_effect(c)
	-- 设置超量召唤手续：需要3只2星暗属性怪兽作为超量素材。
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_DARK),2,3)
	c:EnableReviveLimit()
	-- ①：这个卡名的①②的效果1回合各能使用1次。把这张卡1个超量素材取除才能发动。这张卡的攻击力上升对方场上的表侧表示怪兽的原本攻击力合计数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.atkcost)
	e1:SetTarget(s.atktg)
	e1:SetOperation(s.atkop)
	c:RegisterEffect(e1)
	-- ②：对方把效果发动时，把持有超量素材的这张卡送去墓地才能发动。从自己墓地选最多有这张卡持有的超量素材数量的「阴影」怪兽或「食恶」怪兽特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetCost(s.spcost)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- 在全局「No.」怪兽番号表中登记这张卡的编号为96。
aux.xyz_number[id]=96
-- 定义①效果的代价函数：检查并取除这张卡的1个超量素材。
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 定义①效果的目标检测函数：确认对方场上表侧表示怪兽的原本攻击力合计大于0。
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：计算对方场上表侧表示怪兽的原本攻击力总和是否大于0。
	if chk==0 then return Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,e:GetHandler()):GetSum(Card.GetBaseAttack)>0 end
end
-- 定义①效果的处理函数：若这张卡仍在场且表侧表示，使其攻击力上升对方场上表侧表示怪兽原本攻击力的合计值。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToChain() then
		-- 计算当前对方场上所有表侧表示怪兽的原本攻击力总和。
		local atk=Duel.GetMatchingGroup(Card.IsFaceup,tp,0,LOCATION_MZONE,nil):GetSum(Card.GetBaseAttack)
		if atk>0 then
			-- 这张卡的攻击力上升所计算的对方表侧表示怪兽原本攻击力的合计数值。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			e1:SetValue(atk)
			c:RegisterEffect(e1)
		end
	end
end
-- 定义②效果的发动条件函数：仅当发动效果的玩家为对方时满足条件。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==1-tp
end
-- 定义②效果的代价检测部分：检查这张卡能否作为代价送墓且至少持有1个超量素材。
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToGraveAsCost()
		and c:GetOverlayCount()>0 end
	local ct=c:GetOverlayCount()
	e:SetLabel(ct)
	-- 将这张卡作为发动代价送去墓地。
	Duel.SendtoGrave(c,REASON_COST)
end
-- 过滤条件：自己墓地中可特殊召唤的「阴影」或「食恶」怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x87,0x8b) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义②效果的目标检测部分：检查这张卡离场后怪兽区空位及墓地是否存在可特殊召唤的怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检测：计算这张卡离场后自己可用的怪兽区空位数是否大于0。
	if chk==0 then return Duel.GetMZoneCount(tp,e:GetHandler())>0
		-- 检查自己墓地是否存在满足条件的「阴影」或「食恶」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 设置操作信息，声明将从自己墓地特殊召唤怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 定义②效果的处理函数：从自己墓地特殊召唤1只到原超量素材数量为止的「阴影」或「食恶」怪兽。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	-- 获取当前自己主要怪兽区的可用空位数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	if ft<=0 then return end
	if ct>ft then ct=ft end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if ct>1 and Duel.IsPlayerAffectedByEffect(tp,59822133) then ct=1 end
	-- 提示玩家选择要特殊召唤的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 在受王家长眠之谷过滤的条件下，从自己墓地选择1至上限数量的「阴影」或「食恶」怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,0,1,ct,nil,e,tp)
	if #g>0 then
		-- 将选择的怪兽在自己场上表侧表示特殊召唤。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
