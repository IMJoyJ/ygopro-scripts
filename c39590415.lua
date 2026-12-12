--リインゼルム・アムルサ
-- 效果：
-- 「龙之骸歌」降临
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡仪式召唤的场合才能发动。从卡组把2只风属性以外的「轮回虫龙」怪兽加入手卡。
-- ②：这张卡被战斗以外送去墓地的场合才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放或者作为解放的代替而让自己墓地的昆虫族·龙族怪兽回到卡组，从手卡把1只昆虫族仪式怪兽仪式召唤。
local s,id,o=GetID()
-- 注册卡片「轮回虫龙·大紫蛱蝶」的初始效果：声明卡名记述「龙之骸歌」(84788710)、启用仪式召唤苏生限制，并注册①效果（仪式召唤成功时从卡组把2只风属性以外的「轮回虫龙」怪兽加入手卡）和②效果（战斗以外送去墓地时解放手卡·场上怪兽或让墓地昆虫族·龙族怪兽回卡组来仪式召唤手卡1只昆虫族仪式怪兽）。
function s.initial_effect(c)
	-- 在卡片上记录「龙之骸歌」(84788710) 的卡名记述信息。
	aux.AddCodeList(c,84788710)
	c:EnableReviveLimit()
	-- 「龙之骸歌」降临 这个卡名的①②的效果1回合各能使用1次。①：这张卡仪式召唤的场合才能发动。从卡组把2只风属性以外的「轮回虫龙」怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"检索"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.thcon)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡被战斗以外送去墓地的场合才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放或者作为解放的代替而让自己墓地的昆虫族·龙族怪兽回到卡组，从手卡把1只昆虫族仪式怪兽仪式召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"仪式召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_RELEASE+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.rscon)
	e2:SetTarget(s.rstg)
	e2:SetOperation(s.rsop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件函数：检查这张卡是否为仪式召唤出场。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- ①效果的检索过滤函数：筛选风属性以外、卡名含有「轮回虫龙」且可以加入手卡的怪兽。
function s.thfilter(c)
	return not c:IsAttribute(ATTRIBUTE_WIND) and c:IsSetCard(0x1f3)
		and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的目标检测与信息设置函数：确认自己卡组存在至少2只风属性以外且可加入手卡的「轮回虫龙」怪兽，并登记将卡组2张卡加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己卡组是否存在至少2只风属性以外且可加入手卡的「轮回虫龙」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) end
	-- 登记操作信息：将自己卡组2张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
-- ①效果的处理函数：确认卡组存在至少2只满足条件的「轮回虫龙」怪兽后，选择2只加入手卡并向对方展示确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次检查自己卡组是否仍有至少2只风属性以外且可加入手卡的「轮回虫龙」怪兽。
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) then
		-- 向自己发送选择提示，提示选择要加入手卡的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 从自己卡组选择2只风属性以外且可加入手卡的「轮回虫龙」怪兽。
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,2,2,nil)
		if g:GetCount()>0 then
			-- 将选中的2只怪兽作为效果加入手卡。
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家展示刚才加入手卡的怪兽。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- ②效果的发动条件函数：检查这张卡是否被战斗破坏以外的方式送去墓地，且当前不处于伤害步骤或伤害计算时。
function s.rscon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前所处的决斗阶段。
	local ph=Duel.GetCurrentPhase()
	return not e:GetHandler():IsReason(REASON_BATTLE)
		and ph~=PHASE_DAMAGE and ph~=PHASE_DAMAGE_CAL
end
-- 仪式怪兽过滤函数：筛选种族为昆虫族的怪兽。
function s.rfilter(c)
	return c:IsRace(RACE_INSECT)
end
-- 墓地代替解放素材过滤函数：筛选拥有等级、种族为昆虫族或龙族且可以返回卡组的怪兽。
function s.mfilter(c)
	return c:GetLevel()>0 and c:IsRace(RACE_INSECT+RACE_DRAGON) and c:IsAbleToDeck()
end
-- ②效果的目标检测与信息设置函数：检查手卡是否存在可用手卡·场上解放素材及墓地昆虫族·龙族回卡组素材凑齐等级以上进行仪式召唤的昆虫族仪式怪兽，并登记特殊召唤与回卡组的操作信息。
function s.rstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取自己手卡·场上可用于仪式召唤解放的常规仪式素材卡片组。
		local mg1=Duel.GetRitualMaterial(tp)
		-- 获取自己墓地中拥有等级、可返回卡组的昆虫族·龙族怪兽作为额外仪式素材卡片组。
		local mg2=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_GRAVE,0,nil)
		-- 检查自己手卡是否存在能用常规素材与墓地素材凑齐等级以上来进行仪式召唤的昆虫族仪式怪兽。
		return Duel.IsExistingMatchingCard(aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,nil,s.rfilter,e,tp,mg1,mg2,Card.GetLevel,"Greater")
	end
	-- 登记操作信息：从自己手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	-- 登记操作信息：将自己墓地的卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE)
end
-- ②效果的处理函数：从手卡选择1只可仪式召唤的昆虫族仪式怪兽，再选择等级合计在其等级以上的手卡·场上解放素材或墓地昆虫族·龙族回卡组素材，分别解放或洗回卡组后将其仪式召唤。
function s.rsop(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	-- 重新获取自己可用的常规仪式素材卡片组。
	local mg1=Duel.GetRitualMaterial(tp)
	-- 获取自己墓地中不受「王家长眠之谷」影响且满足回卡组条件的昆虫族·龙族怪兽作为额外素材卡片组。
	local mg2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.mfilter),tp,LOCATION_GRAVE,0,nil)
	-- 向自己发送选择提示，提示选择要特殊召唤（仪式召唤）的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡选择1只可利用当前素材组合仪式召唤的昆虫族仪式怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,1,nil,s.rfilter,e,tp,mg1,mg2,Card.GetLevel,"Greater")
	local tc=g:GetFirst()
	if tc then
		local mg=mg1:Filter(Card.IsCanBeRitualMaterial,tc,tc)
		mg:Merge(mg2)
		if tc.mat_filter then
			mg=mg:Filter(tc.mat_filter,tc,tp)
		else
			mg:RemoveCard(tc)
		end
		-- 向自己发送选择提示，提示选择要作为仪式素材解放（或返回卡组）的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		-- 设置子集选卡的额外剪枝规则，限制所选素材的等级合计须达到或超过目标仪式怪兽的等级且不选择多余素材。
		aux.GCheckAdditional=aux.RitualCheckAdditional(tc,tc:GetLevel(),"Greater")
		-- 从候选素材中选取满足仪式召唤条件的素材组合，并允许玩家取消以重新选择仪式怪兽。
		local mat=mg:SelectSubGroup(tp,aux.RitualCheck,true,1,tc:GetLevel(),tp,tc,tc:GetLevel(),"Greater")
		-- 清除全局的额外选卡检查函数。
		aux.GCheckAdditional=nil
		if not mat then goto cancel end
		tc:SetMaterial(mat)
		local mat2=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE):Filter(Card.IsRace,nil,RACE_INSECT+RACE_DRAGON)
		if #mat2>0 then
			-- 若所选素材中包含墓地的昆虫族·龙族怪兽，向双方高亮展示这些墓地卡片。
			Duel.HintSelection(mat2)
		end
		mat:Sub(mat2)
		-- 将不从墓地返回卡组的那部分常规仪式素材解放（若是墓地仪式魔人等则按规则除外）。
		Duel.ReleaseRitualMaterial(mat)
		-- 将所选墓地昆虫族·龙族怪兽作为仪式召唤素材的效果洗回卡组。
		Duel.SendtoDeck(mat2,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		-- 插入效果处理中断，使素材处理与后续仪式召唤视为不同时处理。
		Duel.BreakEffect()
		-- 将选中的昆虫族仪式怪兽以仪式召唤方式表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
