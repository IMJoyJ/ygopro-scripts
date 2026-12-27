--サイバー・ダーク・ヴルム
-- 效果：
-- 这个卡名的②的效果在决斗中只能使用1次。
-- ①：这张卡的卡名只要在场上·墓地存在当作「电子龙」使用。
-- ②：这张卡在手卡·墓地存在，自己的场上或墓地有这张卡以外的机械族「电子」怪兽存在的场合，从手卡·卡组把1只「电子龙」怪兽送去墓地才能发动。这张卡特殊召唤。那之后，可以从自己墓地把1张「电子」魔法·陷阱卡或「电子科技」魔法·陷阱卡加入手卡。
local s,id,o=GetID()
-- 初始化卡片效果：注册①的卡名变更效果，以及②的起动特殊召唤效果
function s.initial_effect(c)
	-- ①：这张卡的卡名只要在场上·墓地存在当作「电子龙」使用。
	aux.EnableChangeCode(c,70095154,LOCATION_MZONE+LOCATION_GRAVE)
	-- 这个卡名的②的效果在决斗中只能使用1次。②：这张卡在手卡·墓地存在，自己的场上或墓地有这张卡以外的机械族「电子」怪兽存在的场合，从手卡·卡组把1只「电子龙」怪兽送去墓地才能发动。这张卡特殊召唤。那之后，可以从自己墓地把1张「电子」魔法·陷阱卡或「电子科技」魔法·陷阱卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_DUEL)
	e1:SetCondition(s.spcon)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示（含墓地）的机械族「电子」怪兽
function s.cfilter(c)
	return c:IsFaceupEx() and c:IsSetCard(0x93) and c:IsRace(RACE_MACHINE) and c:IsType(TYPE_MONSTER)
end
-- 发动条件函数：检查自己场上或墓地是否存在这张卡以外的机械族「电子」怪兽
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 排除自身后，检查自己怪兽区与墓地是否有至少1只符合cfilter条件的机械族「电子」怪兽
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE+LOCATION_GRAVE,0,1,e:GetHandler())
end
-- 代价过滤函数：筛选可以作为cost送去墓地的「电子龙」怪兽
function s.costfilter(c)
	return c:IsSetCard(0x1093) and c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
end
-- 发动代价函数：从自己手卡·卡组选择1只「电子龙」怪兽送去墓地
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认手卡或卡组中存在可作为cost送去墓地的「电子龙」怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil) end
	-- 向自己弹出提示：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组或手卡中选择1只满足costfilter条件的「电子龙」怪兽
	local g=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil)
	-- 将所选的「电子龙」怪兽作为发动代价送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 回收过滤函数：筛选可加入手卡的「电子」或「电子科技」魔法·陷阱卡
function s.thfilter(c)
	return c:IsSetCard(0x93,0x94) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- 效果目标检查函数：确认自己怪兽区有空位且自身可以特殊召唤，并设置特殊召唤操作信息
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区域是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置当前连锁的操作信息：将这张卡特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果处理函数：将自身特殊召唤，成功后再决定是否从自己墓地回收1张「电子」/「电子科技」魔法·陷阱卡
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与效果关联且不受墓地封锁影响，并将其表侧表示特殊召唤到自己场上
	if c:IsRelateToEffect(e) and aux.NecroValleyFilter()(c) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取自己墓地中不受王家长眠之谷影响且满足thfilter条件的「电子」/「电子科技」魔法·陷阱卡组
		local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE,0,nil)
		-- 若墓地存在可回收卡片，则询问自己是否要发动后续可选的加入手卡处理
		if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then  --"是否把卡加入手卡？"
			-- 向自己弹出提示：请选择要加入手牌的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			sg=sg:Select(tp,1,1,nil)
			-- 中断效果处理，使之后的加入手卡与前面的特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 【轻微分类遗漏/YGO402】将所选的墓地魔法·陷阱卡加入自己手卡；但注意e1的SetCategory仅写了CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_ACTION而未包含CATEGORY_TOHAND，虽已用CATEGORY_GRAVE_ACTION覆盖屋敷童等墓地干涉判定，但在严格分类上确实缺少CATEGORY_TOHAND，建议补上以更准确反映包含的手卡回收处理
			Duel.SendtoHand(sg,nil,REASON_EFFECT)
			-- 将加入手卡的卡片向对方玩家展示确认
			Duel.ConfirmCards(1-tp,sg)
		end
	end
end
