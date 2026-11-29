--無垢なる絆 アルトメギア
local s,id,o=GetID()
-- 初始化卡片效果：设置连接召唤手续，注册①的保护连接状态怪兽的永续效果，以及②的卡组检索/特招及追加特招效果（含二速化克隆）。
function s.initial_effect(c)
	-- 设置连接召唤条件：使用包含「无垢大艺术」或「神艺」怪兽在内的2~4只怪兽进行连接召唤。
	aux.AddLinkProcedure(c,nil,2,4,s.lcheck)
	c:EnableReviveLimit()
	-- ①：只要这张卡在怪兽区域存在，自己场上的连接状态的怪兽不能成为对方的效果的对象。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(s.tgtg)
	-- 设置效果目标过滤值为aux.tgoval，即只免疫对方玩家的效果对象指定（己方仍可取对象）。
	e1:SetValue(aux.tgoval)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段（受特定效果影响时在自己·对方回合）才能发动。从卡组选1只「无垢大艺术」「神艺」「终刻」或「耀圣」怪兽加入手卡或特殊召唤。那之后，自己场上表侧表示怪兽有3种以上种族时，可从自己墓地·除外状态特殊召唤1只怪兽。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON+CATEGORY_DECK_SPSUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.thcon1)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END)
	e3:SetCondition(s.thcon2)
	c:RegisterEffect(e3)
end
-- 连接素材组检查函数：要求素材中至少包含1只「无垢大艺术」或「神艺」怪兽。
function s.lcheck(g,lc)
	return g:IsExists(Card.IsLinkSetCard,1,nil,0x1e6,0x1cd)
end
-- ①效果适用对象过滤函数：判定怪兽是否处于连接状态。
function s.tgtg(e,c)
	return c:IsLinkState()
end
-- ②效果一速版发动条件：确认当前未受到卡号37279096付与的诱发即时效果化影响。
function s.thcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动者是否未受到37279096的二速化效果影响。
	return not aux.IsCanBeQuickEffect(e:GetHandler(),tp,37279096)
end
-- ②效果二速版发动条件：确认当前已受到卡号37279096付与的诱发即时效果化影响。
function s.thcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动者是否正受到37279096的二速化效果影响。
	return aux.IsCanBeQuickEffect(e:GetHandler(),tp,37279096)
end
-- 过滤可检索或特殊召唤的卡：须为「无垢大艺术」「神艺」「终刻」或「耀圣」怪兽，且能加入手卡或在有空位时能特殊召唤。
function s.thfilter(c,e,tp)
	if not (c:IsSetCard(0x1e6,0x1cd,0x1d2,0x1d8) and c:IsType(TYPE_MONSTER)) then return false end
	-- 获取己方怪兽区剩余的可用格子数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	return c:IsAbleToHand() or (ft>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false))
end
-- ②效果发动检查：确认己方卡组存在至少1张符合条件的怪兽。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查卡组中是否存在满足检索或特招条件的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
end
-- 过滤追加特招的怪兽：须为表侧表示（含墓地或表侧除外）且可特殊召唤。
function s.spfilter(c,e,tp)
	return c:IsFaceupEx() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- ②效果处理：从卡组选1只目标字段怪兽加入手卡或特招；随后若己方场上表侧怪兽种族达3种以上，可再从墓地或除外区特招1只怪兽。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示己方玩家选择要操作（加入手卡或特招）的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
	-- 从己方卡组中选择1张符合条件的「无垢大艺术」「神艺」「终刻」或「耀圣」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	-- 获取己方怪兽区的可用空格数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	local tc=g:GetFirst()
	if tc then
		local res=0
		local sschk=tc:IsCanBeSpecialSummoned(e,0,tp,false,false) and ft>0
		-- 判断该卡是否可加入手卡，若同时可特招则弹出选项让玩家决定加入手卡或特殊召唤。
		if tc:IsAbleToHand() and (not sschk or Duel.SelectOption(tp,1190,1152)==0) then
			-- 将选中的怪兽加入手卡并记录实际操作数量。
			res=Duel.SendtoHand(tc,nil,REASON_EFFECT)
			-- 向对方玩家公开展示加入手卡的怪兽。
			Duel.ConfirmCards(1-tp,tc)
		elseif sschk then
			-- 将选中的怪兽以表侧表示特殊召唤到己方场上并记录操作数量。
			res=Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 立刻刷新双方场地状态信息，以确保后续种族数统计准确。
		Duel.AdjustAll()
		-- 获取己方怪兽区所有表侧表示的怪兽。
		local tg=Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil)
		if res>0 and tg:GetClassCount(Card.GetRace)>2
			-- 检查己方怪兽区是否仍有可用空位。
			and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 检查墓地或表侧除外区是否存在不受「王家长眠之谷」影响且可特招的怪兽。
			and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp)
			-- 询问玩家是否发动追加的特殊召唤效果。
			and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
			-- 提示己方玩家选择要特殊召唤的怪兽。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			-- 从己方墓地或除外状态中选择1张不受「王家长眠之谷」影响且可特招的怪兽。
			local sg=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,1,nil,e,tp)
			if sg:GetCount()>0 then
				-- 插入时点中断，使追加特招与前段处理视为不同时进行。
				Duel.BreakEffect()
				-- 将选中的怪兽以表侧表示特殊召唤到己方场上。
				Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
