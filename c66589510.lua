--リインゼルム・ルヴィアン
-- 效果：
-- 「龙之骸歌」降临
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡仪式召唤的场合才能发动。从卡组把2张「轮回虫龙」魔法·陷阱卡加入手卡。
-- ②：这张卡被战斗以外送去墓地的场合才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的手卡·场上的怪兽解放或者作为解放的代替而让自己墓地的昆虫族·龙族怪兽回到卡组，从手卡把1只昆虫族仪式怪兽仪式召唤。
local s,id,o=GetID()
-- 初始化「轮回虫龙·巨人蜈蚣」的卡片属性与效果：记录卡名「龙之骸歌」、启用苏生限制，并注册①效果（仪式召唤成功时检索2张「轮回虫龙」魔陷，每回合1次）与②效果（战斗以外送去墓地时从手卡仪式召唤昆虫族仪式怪兽，每回合1次）
function s.initial_effect(c)
	-- 记录这张卡的效果文本上记述了「龙之骸歌」（卡号84788710）这一卡名，使其能被相关支援卡检索或参照
	aux.AddCodeList(c,84788710)
	c:EnableReviveLimit()
	-- 这个卡名的①②的效果1回合各能使用1次。①：这张卡仪式召唤的场合才能发动。从卡组把2张「轮回虫龙」魔法·陷阱卡加入手卡。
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
-- ①效果的发动条件判定：检查这张卡这次特殊召唤是否为仪式召唤
function s.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_RITUAL)
end
-- 过滤卡名含有「轮回虫龙」且能加入手卡的魔法·陷阱卡
function s.thfilter(c)
	return c:IsSetCard(0x1f3) and c:IsType(TYPE_SPELL+TYPE_TRAP) and c:IsAbleToHand()
end
-- ①效果的目标设定：检查卡组是否存在至少2张可检索的「轮回虫龙」魔法·陷阱卡，并登记检索操作信息
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动检查时，确认自己卡组中至少有2张符合条件的「轮回虫龙」魔法·陷阱卡
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) end
	-- 向引擎登记①效果将从自己卡组把2张卡加入手卡的预期操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
-- ①效果的处理函数：若卡组中仍有至少2张「轮回虫龙」魔法·陷阱卡，则选择2张加入手卡并向对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理效果前再次确认自己卡组中存在至少2张满足条件的「轮回虫龙」魔法·陷阱卡
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) then
		-- 向控制者发送「请选择要加入手牌的卡」的界面选择提示
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让控制者从自己卡组中选择恰好2张「轮回虫龙」魔法·陷阱卡
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,2,2,nil)
		if g:GetCount()>0 then
			-- 以效果将选中的2张「轮回虫龙」魔法·陷阱卡加入手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家展示并确认通过效果加入手卡的2张卡
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- ②效果的发动条件判定：检查这张卡是否因战斗以外的原因送去墓地，且当前不在伤害步骤或伤害计算时（因伤害步骤不能进行通常的特殊召唤或需符合规则限制）
function s.rscon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前的决斗阶段，用于确认不处于伤害步骤
	local ph=Duel.GetCurrentPhase()
	return not e:GetHandler():IsReason(REASON_BATTLE)
		and ph~=PHASE_DAMAGE and ph~=PHASE_DAMAGE_CAL
end
-- 过滤函数：筛选种族为昆虫族的仪式怪兽
function s.rfilter(c)
	return c:IsRace(RACE_INSECT)
end
-- 过滤函数：筛选墓地中持有等级、种族为昆虫族或龙族且能够回到卡组的怪兽
function s.mfilter(c)
	return c:GetLevel()>0 and c:IsRace(RACE_INSECT+RACE_DRAGON) and c:IsAbleToDeck()
end
-- ②效果的目标设定：收集常规仪式解放素材与墓地可回卡组的替代素材，检查手卡是否存在可仪式召唤的昆虫族仪式怪兽，并登记仪式召唤与墓地回卡组的操作信息
function s.rstg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		-- 获取控制者可用于仪式召唤的常规素材（手卡·场上可解放的怪兽及墓地仪式魔人等）
		local mg1=Duel.GetRitualMaterial(tp)
		-- 获取自己墓地中所有持有等级的昆虫族·龙族且可回到卡组的怪兽，作为解放的替代素材
		local mg2=Duel.GetMatchingGroup(s.mfilter,tp,LOCATION_GRAVE,0,nil)
		-- 利用仪式过滤函数检查手卡中是否存在至少1只可由上述素材满足等级以上要求进行仪式召唤的昆虫族仪式怪兽
		return Duel.IsExistingMatchingCard(aux.RitualUltimateFilter,tp,LOCATION_HAND,0,1,nil,s.rfilter,e,tp,mg1,mg2,Card.GetLevel,"Greater")
	end
	-- 向引擎登记②效果将从手卡特殊召唤1只怪兽的预期操作信息
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
	-- 向引擎登记②效果可能把墓地的卡回到卡组的预期操作信息（因不确定是否使用替代素材，数量记为0）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE)
end
-- ②效果的处理函数：从手卡选择1只昆虫族仪式怪兽，选择合计等级在其等级以上的手卡·场上解放素材或墓地回卡组替代素材，分别执行解放与洗回卡组后，将该怪兽从手卡仪式召唤
function s.rsop(e,tp,eg,ep,ev,re,r,rp)
	::cancel::
	-- 在效果处理时重新获取控制者手卡·场上等可用的常规仪式素材
	local mg1=Duel.GetRitualMaterial(tp)
	-- 在效果处理时获取自己墓地满足条件且不受王家长眠之谷影响的昆虫族·龙族替代素材
	local mg2=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.mfilter),tp,LOCATION_GRAVE,0,nil)
	-- 向控制者发送「请选择要特殊召唤的卡」的界面选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让控制者从手卡中选择1只能够以当前可用素材完成仪式召唤的昆虫族仪式怪兽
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
		-- 向控制者发送「请选择要解放的卡」的界面选择提示（选择用于本次仪式召唤的素材）
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
		-- 设置额外素材剪枝检查，确保所选素材组合等级大于等于目标仪式怪兽等级时不会包含多余无用素材
		aux.GCheckAdditional=aux.RitualCheckAdditional(tc,tc:GetLevel(),"Greater")
		-- 让控制者从合并后的素材组中选出合计等级大于等于目标仪式怪兽等级的合法素材组合（支持取消重选仪式怪兽）
		local mat=mg:SelectSubGroup(tp,aux.RitualCheck,true,1,tc:GetLevel(),tp,tc,tc:GetLevel(),"Greater")
		-- 清空全局仪式素材额外剪枝检查，避免影响后续其他操作
		aux.GCheckAdditional=nil
		if not mat then goto cancel end
		tc:SetMaterial(mat)
		local mat2=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE):Filter(Card.IsRace,nil,RACE_INSECT+RACE_DRAGON)
		if #mat2>0 then
			-- 为所选的墓地替代素材显示选定提示动画
			Duel.HintSelection(mat2)
		end
		mat:Sub(mat2)
		-- 将所选的常规仪式素材（手卡·场上怪兽等）作为仪式召唤素材解放
		Duel.ReleaseRitualMaterial(mat)
		-- 将所选的墓地昆虫族·龙族替代素材作为仪式召唤素材洗回卡组
		Duel.SendtoDeck(mat2,nil,SEQ_DECKSHUFFLE,REASON_EFFECT+REASON_MATERIAL+REASON_RITUAL)
		-- 插入处理断点，使素材解放/回卡组与随后的仪式特殊召唤视为不同时处理
		Duel.BreakEffect()
		-- 将所选的昆虫族仪式怪兽以仪式召唤方式从手卡表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,SUMMON_TYPE_RITUAL,tp,tp,false,true,POS_FACEUP)
		tc:CompleteProcedure()
	end
end
