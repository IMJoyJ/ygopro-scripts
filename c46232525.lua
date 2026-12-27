--ヘルモスの爪
-- 效果：
-- 这张卡的卡名在规则上也当作「传说之龙 赫谟」使用。「赫谟之爪」在1回合只能发动1张。
-- ①：「赫谟之爪」的效果才能特殊召唤的融合怪兽卡记述的种族的1只怪兽从自己的手卡·场上送去墓地（那张卡在场上盖放的场合，翻开确认）。那之后，把那1只融合怪兽从额外卡组特殊召唤。
function c46232525.initial_effect(c)
	-- ①：「赫谟之爪」的效果才能特殊召唤的融合怪兽卡记述的种族的1只怪兽从自己的手卡·场上送去墓地（那张卡在场上盖放的场合，翻开确认）。那之后，把那1只融合怪兽从额外卡组特殊召唤。此外，脚本在e1:SetCategory中仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TOGRAVE（本效果处理时送去墓地并非代价，属YGO402真实缺陷），应补全为CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,46232525+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c46232525.target)
	e1:SetOperation(c46232525.activate)
	c:RegisterEffect(e1)
	-- 这张卡的卡名在规则上也当作「传说之龙 赫谟」使用。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_ADD_CODE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e2:SetValue(10000070)
	c:RegisterEffect(e2)
end
-- 定义过滤函数tgfilter，筛选手卡·场上可送去墓地且能匹配额外卡组对应种族赫谟融合怪兽的怪兽。
function c46232525.tgfilter(c,e,tp)
	-- 检查卡片c是否为怪兽，且己方额外卡组中是否存在能以该怪兽的种族通过本卡效果特殊召唤的融合怪兽。
	return c:IsType(TYPE_MONSTER) and Duel.IsExistingMatchingCard(c46232525.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,c:GetRace(),c)
end
-- 定义过滤函数spfilter，筛选额外卡组中记述了指定种族的赫谟融合怪兽。
function c46232525.spfilter(c,e,tp,race,mc)
	return c:IsType(TYPE_FUSION) and c.material_race and c:IsCanBeSpecialSummoned(e,0,tp,true,false) and race==c.material_race
		-- 检查把素材怪兽mc离场后，己方场上是否仍有可用的额外卡组特殊召唤格子（额外怪兽区或连接端）。
		and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 发动前的合法性检查与操作信息登记（仅登记了CATEGORY_SPECIAL_SUMMON，未登记CATEGORY_TOGRAVE的操作信息）。
function c46232525.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方手卡或怪兽区域是否存在至少1只满足tgfilter条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c46232525.tgfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil,e,tp) end
	-- 登记将从额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 执行效果处理：选择己方手卡·场上的素材怪兽送去墓地，确认确实入墓后，再从额外卡组特殊召唤对应种族的融合怪兽。
function c46232525.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家发送提示信息，提示选择要作为融合素材送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FMATERIAL)  --"请选择要作为融合素材的卡"
	-- 从己方手卡或怪兽区域选择1只满足tgfilter条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c46232525.tgfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil,e,tp)
	local tc=g:GetFirst()
	if tc and not tc:IsImmuneToEffect(e) then
		-- 若选择的怪兽在场上且为里侧表示，则翻开给对方确认。
		if tc:IsOnField() and tc:IsFacedown() then Duel.ConfirmCards(1-tp,tc) end
		local race=tc:GetRace()
		-- 将选择的怪兽以效果原因送去墓地。【真实缺陷/YGO402】本行在效果处理时执行Duel.SendtoGrave(tc,REASON_EFFECT)（并非代价），但e1:SetCategory(CATEGORY_SPECIAL_SUMMON)漏写了CATEGORY_TOGRAVE（target中也未登记对应SetOperationInfo），可能导致针对“包含送去墓地效果”的连锁检测或AI判定遗漏；应改为e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)。
		Duel.SendtoGrave(tc,REASON_EFFECT)
		if not tc:IsLocation(LOCATION_GRAVE) then return end
		-- 向发动玩家发送提示信息，提示选择要从额外卡组特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从己方额外卡组选择1只记述了对应种族且满足特殊召唤条件的融合怪兽。
		local sg=Duel.SelectMatchingCard(tp,c46232525.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,race,nil)
		local sc=sg:GetFirst()
		if sc then
			-- 中断效果处理，使送去墓地与随后的特殊召唤视为不同时处理（对应卡文“那之后”）。
			Duel.BreakEffect()
			-- 无视召唤条件（但仍检查苏生限制/正规召唤）将选出的融合怪兽以表侧表示特殊召唤到己方场上。
			Duel.SpecialSummon(sc,0,tp,tp,true,false,POS_FACEUP)
			sc:CompleteProcedure()
		end
	end
end
