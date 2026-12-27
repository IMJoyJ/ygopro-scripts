--ギミック・パペット－ファンタジクス・マキナ
-- 效果：
-- 8星怪兽×2
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：把这张卡1个超量素材取除才能发动。从卡组把1张「升阶魔法」魔法卡加入手卡。这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只机械族怪兽召唤。
-- ②：自己把「机关傀儡」超量怪兽特殊召唤的场合才能发动。这张卡从墓地往自己或对方的场上守备表示特殊召唤。那之后，可以从自己墓地把1张「升阶魔法」魔法卡加入手卡。
local s,id,o=GetID()
-- 注册超量召唤手续、苏生限制以及效果①（取除超量素材检索「升阶魔法」并增加机械族召唤次数）和效果②（机关傀儡超量怪兽特召时从墓地特召并可选回收「升阶魔法」）。[脚本缺陷/YGO402] e2漏写了CATEGORY_TOHAND分类。
function s.initial_effect(c)
	-- 设置超量召唤手续：等级8的怪兽×2。
	aux.AddXyzProcedure(c,nil,8,2)
	c:EnableReviveLimit()
	-- ①：把这张卡1个超量素材取除才能发动。从卡组把1张「升阶魔法」魔法卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索「升阶魔法」魔法卡"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.thcost)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：自己把「机关傀儡」超量怪兽特殊召唤的场合才能发动。这张卡从墓地往自己或对方的场上守备表示特殊召唤。那之后，可以从自己墓地把1张「升阶魔法」魔法卡加入手卡。[脚本缺陷/YGO402] e2的SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOHAND，应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"从墓地特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
end
-- ①效果的代价：检查并取除这张卡1个超量素材。
function s.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 过滤条件：卡名含有「升阶魔法」（0x95）且可以加入手卡的魔法卡。
function s.thfilter(c)
	return c:IsType(TYPE_SPELL) and c:IsSetCard(0x95) and c:IsAbleToHand()
end
-- ①效果的发动检查：检查卡组存在可检索的「升阶魔法」魔法卡，且自己当前可以进行通常召唤及追加召唤。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：卡组是否存在至少1张满足s.thfilter条件的「升阶魔法」魔法卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		-- 发动前检查：自己是否可以进行召唤以及拥有通常召唤外的召唤次数（Duel.IsPlayerCanAdditionalSummon）。
		and Duel.IsPlayerCanSummon(tp) and Duel.IsPlayerCanAdditionalSummon(tp) end
	-- 向对方玩家提示自己发动的效果描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置操作信息：预计从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ①效果的处理：从卡组选1张「升阶魔法」魔法卡加入手卡并给对方确认，然后本回合增加1次机械族怪兽的通常召唤次数。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送选择提示：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家tp从卡组选择1张满足s.thfilter条件的「升阶魔法」魔法卡。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选卡片组g因效果加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡片组g给对方玩家确认。
		Duel.ConfirmCards(1-tp,g)
	end
	-- 检查自己是否可以进行通常召唤、追加召唤且本回合尚未适用过此卡的追加召唤标识（GetFlagEffect(tp,id)==0）。
	if Duel.IsPlayerCanSummon(tp) and Duel.IsPlayerCanAdditionalSummon(tp) and Duel.GetFlagEffect(tp,id)==0 then
		-- 这个回合，自己在通常召唤外加上只有1次，自己主要阶段可以把1只机械族怪兽召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,2))  --"使用「机关傀儡-机械降临的粉丝幻想」的效果召唤"
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
		e1:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
		-- 设置追加召唤效果的适用对象过滤：机械族怪兽。
		e1:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_MACHINE))
		e1:SetReset(RESET_PHASE+PHASE_END)
		-- 对玩家tp注册持续至回合结束的追加召唤效果。
		Duel.RegisterEffect(e1,tp)
		-- 对玩家tp注册本回合生效的标识效果（防止同一回合叠加此卡的追加召唤次数）。
		Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1)
	end
end
-- 过滤条件：自己特殊召唤的表侧表示「机关傀儡」（0x1083）超量怪兽。
function s.cfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0x1083) and c:IsType(TYPE_XYZ) and c:IsSummonPlayer(tp)
end
-- ②效果的发动条件：同时特殊召唤的怪兽组eg中存在满足s.cfilter条件的怪兽。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- ②效果的发动检查与信息设置：检查能否守备表示特召至自己或对方场上，并设置特召及回收墓地手卡的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区是否有空位且这张卡能否表侧守备表示特殊召唤到自己场上。
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
	-- 检查对方怪兽区是否有空位且这张卡能否表侧守备表示特殊召唤到对方场上。
	local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE,1-tp)
	if chk==0 then return b1 or b2 end
	-- 设置操作信息：预计特殊召唤这张卡（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 设置操作信息：预计从自己墓地将1张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE)
end
-- ②效果的处理：若这张卡仍在墓地，选择自己或对方场上表侧守备表示特殊召唤；成功后可从自己墓地选1张「升阶魔法」魔法卡加入手卡。[脚本缺陷/YGO402] 本效果调用Duel.SendtoHand但e2未在SetCategory中包含CATEGORY_TOHAND。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sp=false
	if c:IsRelateToEffect(e) then
		-- 处理时检查自己怪兽区是否有空位且能否守备表示特殊召唤到自己场上。
		local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)
		-- 处理时检查对方怪兽区是否有空位且能否守备表示特殊召唤到对方场上。
		local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE,1-tp)
		-- 让玩家tp从有效的选项中选择在自己场上还是对方场上特殊召唤。
		local op=aux.SelectFromOptions(tp,
			{b1,aux.Stringid(id,3)},  --"在自己场上特殊召唤"
			{b2,aux.Stringid(id,4)})  --"在对方场上特殊召唤"
		if op==1 then
			-- 将这张卡表侧守备表示特殊召唤到自己场上，成功则标记sp=true。
			if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP_DEFENSE)>0 then
				sp=true
			end
		else
			-- 将这张卡表侧守备表示特殊召唤到对方场上，成功则标记sp=true。
			if Duel.SpecialSummon(c,0,tp,1-tp,false,false,POS_FACEUP_DEFENSE)>0 then
				sp=true
			end
		end
		-- 若特殊召唤成功且墓地存在满足s.thfilter条件的「升阶魔法」魔法卡，询问玩家是否回收加入手卡。
		if sp and Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE,0,1,nil) and Duel.SelectYesNo(tp,aux.Stringid(id,5)) then  --"是否从墓地把「升阶魔法」魔法卡加入手卡？"
			-- 中断当前效果处理（Duel.BreakEffect），使后续回收手卡视为不同时处理。
			Duel.BreakEffect()
			-- 向玩家tp发送选择提示：请选择要加入手牌的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			-- 让玩家tp从自己墓地选择1张满足s.thfilter条件的「升阶魔法」魔法卡。
			local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
			if g:GetCount()>0 then
				-- 将所选卡片组g因效果加入手卡。[真实脚本缺陷/YGO402] e2在sptg中已设置CATEGORY_TOHAND的OperationInfo且此处调用了Duel.SendtoHand，但initial_effect中e2:SetCategory仅写了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOHAND，会影响依赖Effect.IsHasCategory(CATEGORY_TOHAND)的判定，应改为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOHAND。
				Duel.SendtoHand(g,nil,REASON_EFFECT)
				-- 将加入手卡的卡片组g给对方玩家确认。
				Duel.ConfirmCards(1-tp,g)
			end
		end
	end
end
