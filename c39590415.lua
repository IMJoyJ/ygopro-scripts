--リインゼルム・アムルサ
-- 效果：
-- 「龙之骸歌」降临
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡仪式召唤的场合才能发动。从卡组把2只风属性以外的「轮回虫龙」怪兽加入手卡。
-- ②：这张卡被战斗以外送去墓地的场合才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放或者作为解放的代替而让自己墓地的昆虫族·龙族怪兽回到卡组，从手卡把1只昆虫族仪式怪兽仪式召唤。
local s,id,o=GetID()
-- 注册卡片效果：登记卡名「龙之骸歌」，启用苏生限制，并注册仪式召唤成功时检索的①效果与非战斗送墓时进行仪式召唤的②效果。
function s.initial_effect(c)
	-- 记录本卡文本记载了「龙之骸歌」（卡号84788710）。
	aux.AddCodeList(c,84788710)
	c:EnableReviveLimit()
	-- 「①：这张卡仪式召唤的场合才能发动。从卡组把2只风属性以外的「轮回虫龙」怪兽加入手卡。」（这个卡名的①的效果1回合只能使用1次）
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
	-- 「②：这张卡被战斗以外送去墓地的场合才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放或者作为解放的代替而让自己墓地的昆虫族·龙族怪兽回到卡组，从手卡把1只昆虫族仪式怪兽仪式召唤。」（这个卡名的②的效果1回合只能使用1次）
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
-- 定义①效果的发动条件：检查这张卡是否是通过仪式召唤出场的。
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 定义①效果的检索过滤函数：筛选卡组中风属性以外的「轮回虫龙」怪兽且能加入手卡的卡（第38行存在属性排除缺陷，见id=7）。
function s.thfilter(c)
	-- 【真实脚本缺陷 / YGO392】卡文要求「风属性以外」，但此处使用了 `not c:IsAttribute(ATTRIBUTE_WIND)`；面对同时拥有风属性与其他属性的多属性怪兽时会漏判（官方FAQ fid=23509：含该属性的多属性怪兽同时视作该属性以外），影响检索范围准确性，应改用 `c:IsNonAttribute(ATTRIBUTE_WIND)` 或 `c:IsAttribute(ATTRIBUTE_ALL-ATTRIBUTE_WIND)`。
	return not c:IsAttribute(ATTRIBUTE_WIND) and c:IsSetCard(0x1f3)
		and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 定义①效果的对象与操作信息处理：确认卡组存在至少2只符合条件的检索对象，并登记将2张卡加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：判断自己卡组是否存在至少2只满足 `s.thfilter` 条件的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) end
	-- 设置操作信息：登记本次连锁将从自己卡组把2张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
-- 定义①效果的处理函数：重新检查卡组是否有2只符合条件的卡，让玩家选择2只加入手卡并向对方展示。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理前再次确认自己卡组是否仍存在至少2只符合条件的怪兽。
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) then
		-- 向自己玩家发送选择要加入手卡的卡片的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让玩家从自己卡组选择恰好2只满足 `s.thfilter` 条件的怪兽。
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,2,2,nil)
		if g:GetCount()>0 then
			-- 将选中的怪兽作为效果处理加入持有者手卡。
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 将加入手卡的怪兽向对方玩家展示确认。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- 定义②效果的发动条件：确认这张卡不是因战斗送去墓地的，且当前阶段不是伤害步骤或伤害计算时。
function s.rscon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前决斗阶段以排除伤害步骤与伤害计算时。
	local ph=Duel.GetCurrentPhase()
	return not e:GetHandler():IsReason(REASON_BATTLE)
		and ph~=PHASE_DAMAGE and ph~=PHASE_DAMAGE_CAL
end
-- 定义仪式怪兽过滤函数：要求目标仪式怪兽为昆虫族。
function s.rfilter(c)
	return c:IsRace(RACE_INSECT)
end
-- 定义墓地代替解放素材过滤函数：要求自己墓地的昆虫族或龙族怪兽具有大于0的等级且能够回到卡组。
function s.mfilter(c)
	return c:GetLevel()>0 and c:IsRace(RACE_INSECT+RACE_DRAGON) and c:IsAbleToDeck()
end
-- 定义②效果的对象与操作信息处理：检查手卡是否存在可以用常规素材或墓地昆虫族·龙族怪兽凑足等级以上的昆虫族仪式怪兽，并登记特殊召唤与墓地回卡组的操作信息。
function s.rstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取玩家可用于仪式召唤的常规素材（手卡·场上可解放的怪兽及墓地仪式魔人等）。
		local mg1=Duel.GetRitualMaterial(tp)
		-- 获取自己墓地中满足 `s.mfilter` 条件的昆虫族·龙族怪兽作为可代替解放的素材。
		local mg2=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_GRAVE,0,nil)
		-- 检查手卡是否存在至少1只昆虫族仪式怪兽，能在 `mg1` 与 `mg2` 中选出等级合计达标（Greater，即以上）的合法素材组合。
		return Duel.IsExistingMatchingCard(aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,nil,s.rfilter,e,tp,mg1,mg2,Card.GetLevel,"Greater")
	end
	-- 设置操作信息：登记将从手卡特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	-- 设置操作信息：登记可能会把墓地卡片返回卡组（数量不确定故填0）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE)
end
-- 定义②效果的处理函数：支持取消重选，获取仪式与墓地素材后选择手卡1只昆虫族仪式怪兽及满足等级以上的素材，墓地部分回卡组、其余解放，最后中断效果并将怪兽仪式召唤且完成正规召唤手续。
function s.rsop(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	-- 获取玩家当前可用的常规仪式召唤素材。
	local mg1=Duel.GetRitualMaterial(tp)
	-- 获取自己墓地中满足 `s.mfilter` 且不受王家长眠之谷影响的昆虫族·龙族怪兽。
	local mg2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.mfilter),tp,LOCATION_GRAVE,0,nil)
	-- 向自己玩家发送选择要特殊召唤的卡片的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从手卡选择1只符合条件的昆虫族仪式怪兽。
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
		-- 向自己玩家发送选择要解放（或作为仪式素材）的卡片的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		-- 设置子组选择的额外合理性检查闭包，防止选择超出「等级以上」所需的多余素材。
		aux.GCheckAdditional=aux.RitualCheckAdditional(tc,tc:GetLevel(),"Greater")
		-- 让玩家从可选素材组 `mg` 中选择满足仪式召唤条件（`aux.RitualCheck`）的素材组合，允许取消返回重选。
		local mat=mg:SelectSubGroup(tp,aux.RitualCheck,true,1,tc:GetLevel(),tp,tc,tc:GetLevel(),"Greater")
		-- 清除全局的 `aux.GCheckAdditional` 临时回调，避免影响后续其他选择操作。
		aux.GCheckAdditional=nil
		if not mat then goto cancel end
		tc:SetMaterial(mat)
		local mat2=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE):Filter(Card.IsRace,nil,RACE_INSECT+RACE_DRAGON)
		if #mat2>0 then
			-- 若选择了墓地的素材，则向双方显示这些卡被选中的提示动画。
			Duel.HintSelection(mat2)
		end
		mat:Sub(mat2)
		-- 解放其余的常规仪式素材（含墓地仪式魔人等则改为除外）。
		Duel.ReleaseRitualMaterial(mat)
		-- 将选择的墓地昆虫族·龙族怪兽作为仪式召唤素材返回持有者卡组并洗切。
		Duel.SendtoDeck(mat2,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		-- 中断当前效果处理，使素材离场与仪式召唤视为不同时处理。
		Duel.BreakEffect()
		-- 将选中的昆虫族仪式怪兽以表侧表示仪式召唤到自己场上。
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
