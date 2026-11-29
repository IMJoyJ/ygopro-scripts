--魂への引導
local s,id,o=GetID()
-- 初始化卡片效果：注册无效对方墓地苏生效果并从对方墓地特召怪兽兼送墓的陷阱发动效果（e1）、自身除外时回手并可追加免解放召唤高星怪兽的效果（e2），以及供e2调用的免解放通常召唤规则效果（e3）。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：对方把包含把墓地的怪兽特殊召唤的效果的卡的效果发动时才能发动。那个效果无效。那之后，从对方墓地把1只怪兽在对方场上特殊召唤。那之后，可以从对方场上的表侧表示怪兽之中选攻击力合计直到6000以下的任意数量的怪兽送去墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡被除外的场合才能发动。这张卡加入手卡。那之后，可以从手卡把1只5星以上的怪兽召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_REMOVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- 以②的效果召唤的场合，那只5星以上怪兽可以不用解放作通常召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_SUMMON_PROC)
	e3:SetRange(LOCATION_HAND)
	e3:SetCondition(s.ntcon)
	e3:SetValue(SUMMON_TYPE_NORMAL)
	c:RegisterEffect(e3)
	e2:SetLabelObject(e3)
end
-- 墓地怪兽过滤函数：判断卡片是否位于墓地且为怪兽卡。
function s.cfilter(c)
	return c:IsLocation(LOCATION_GRAVE) and c:IsType(TYPE_MONSTER)
end
-- 效果①的发动条件函数：检查当前连锁ev是否为对方发动的、包含从墓地特殊召唤怪兽的效果且可被无效。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁ev中关于特殊召唤操作的信息（是否存在、对象卡组、数量、对象玩家及参数位置）。
	local ex,g,gc,dp,dv=Duel.GetOperationInfo(ev,CATEGORY_SPECIAL_SUMMON)
	return ((ex and (dv&LOCATION_GRAVE==LOCATION_GRAVE or g and g:IsExists(s.cfilter,1,nil)))
		or re:IsHasCategory(CATEGORY_GRAVE_SPSUMMON))
		-- 确认连锁ev可以被无效且该效果的发动玩家为对方（1-tp）。
		and Duel.IsChainDisablable(ev) and rp==1-tp
end
-- 对方墓地特召过滤函数：检查墓地怪兽能否由玩家tp特殊召唤到对方（1-tp）场上。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
end
-- 效果①的目标函数前半部分：检查对方场上是否有空位且对方墓地存在可特召到对方场上的怪兽。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 目标检查：确认对方（1-tp）的主要怪兽区至少有1个由tp执行特召时的可用空位。
	if chk==0 then return Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)>0
		-- 目标检查：确认对方墓地中存在至少1只满足s.spfilter条件的怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,0,LOCATION_GRAVE,1,nil,e,tp) end
	-- 向引擎声明本次连锁包含使对象连锁eg无效的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	-- 向引擎声明本次连锁将从对方墓地特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE)
end
-- 送墓怪兽过滤函数：筛选表侧表示、攻击力在6000以下且可被送去墓地的怪兽。
function s.tgfilter(c)
	return c:IsFaceup() and c:IsAttackBelow(6000) and c:IsAbleToGrave()
end
-- 子集攻击力校验函数：判断选中的怪兽组g的攻击力总和是否不超过6000。
function s.gcheck(g)
	return g:GetSum(Card.GetAttack)<=6000
end
-- 效果①的处理函数：无效对方效果后从对方墓地特召1只怪兽到对方场上，再从对方场上选攻击力合计6000以下的怪兽送去墓地。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁ev的效果无效，并判断无效是否成功。
	if Duel.NegateEffect(ev) then
		-- 再次确认对方场上是否有可由玩家tp特殊召唤的怪兽区空位，无空位则结束处理。
		if Duel.GetLocationCount(1-tp,LOCATION_MZONE,tp)<=0 then return end
		-- 发送选择提示消息，提示玩家tp选择要特殊召唤的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家tp从对方墓地选择1只不受「王家长眠之谷」影响且满足s.spfilter的怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,0,LOCATION_GRAVE,1,1,nil,e,tp)
		-- 确认选中卡片并将该怪兽表侧表示特殊召唤到对方（1-tp）场上，判断是否特召成功。
		if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,1-tp,false,false,POS_FACEUP)~=0 then
			-- 立刻刷新场上状态信息，确保新特召怪兽的攻击力与场况被正确计算。
			Duel.AdjustAll()
			-- 获取对方场上所有满足s.tgfilter条件（表侧表示且攻击力6000以下可送墓）的怪兽卡片组。
			local sg=Duel.GetMatchingGroup(s.tgfilter,tp,0,LOCATION_MZONE,nil)
			if sg:GetCount()>0 then
				-- 发送选择提示消息，提示玩家tp选择要送去墓地的卡。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
				local tg=sg:SelectSubGroup(tp,s.gcheck,false,1,sg:GetCount())
				-- 为玩家选中的怪兽组tg播放被选为对象的提示动画。
				Duel.HintSelection(tg)
				-- 插入时点中断（BreakEffect），使特殊召唤与后续送去墓地视为不同时处理。
				Duel.BreakEffect()
				-- 将选中的怪兽组tg以效果原因送去墓地。
				Duel.SendtoGrave(tg,REASON_EFFECT)
			end
		end
	end
end
-- 效果②的目标函数：检查被除外的此卡是否可以加入手卡，并登记回手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 向引擎声明本次连锁将把这张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 追加召唤过滤函数：筛选手卡中可借由e3（免解放召唤规则效果）进行通常召唤的5星以上怪兽。
function s.sumfilter(c,e)
	return c:IsType(TYPE_MONSTER) and c:IsSummonable(true,e:GetLabelObject()) and c:IsLevelAbove(5)
end
-- 效果②的处理函数：将此卡加入手卡并给对方确认，随后在非伤害步骤时可选择免解放通常召唤手卡1只5星以上怪兽。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() then
		-- 将此卡以效果原因加入玩家手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方玩家公开展示刚加入手卡的此卡。
		Duel.ConfirmCards(1-tp,c)
		-- 获取当前所处的决斗阶段，用于后续判断是否处于伤害步骤。
		local ph=Duel.GetCurrentPhase()
		if c:IsLocation(LOCATION_HAND) and ph~=PHASE_DAMAGE and ph~=PHASE_DAMAGE_CAL
			-- 检查玩家tp手卡中是否存在至少1只满足s.sumfilter条件的5星以上可召唤怪兽。
			and Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND,0,1,nil,e)
			-- 询问玩家tp是否选择追加通常召唤手卡的5星以上怪兽。
			and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
			-- 插入时点中断（BreakEffect），使回手卡与后续通常召唤视为不同时处理。
			Duel.BreakEffect()
			-- 发送选择提示消息，提示玩家tp选择要通常召唤的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
			-- 让玩家tp从手卡中选择1只满足s.sumfilter条件的5星以上怪兽。
			local sg=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND,0,1,1,nil,e)
			if sg:GetCount()>0 then
				-- 让玩家tp忽略通常召唤次数限制、套用e3免解放召唤规则将选中的怪兽通常召唤。
				Duel.Summon(tp,sg:GetFirst(),true,e:GetLabelObject())
			end
		end
	end
end
-- 免解放通常召唤规则效果（e3）的适用条件函数：允许以0只祭品进行通常召唤。
function s.ntcon(e,c,minc)
	if c==nil then return true end
	-- 确认最低所需祭品数minc为0且场上有足够（0个）祭品可用。
	return minc==0 and Duel.CheckTribute(c,0)
end
