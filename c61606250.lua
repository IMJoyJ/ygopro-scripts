--武装竜の襲雷
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是龙族怪兽不能特殊召唤。
-- ①：以自己场上1只「武装龙」怪兽为对象才能发动。从自己的卡组·墓地选那1只同名怪兽加入手卡或无视召唤条件特殊召唤。这个效果特殊召唤的怪兽不能直接攻击。
function c61606250.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张，①：以自己场上1只「武装龙」怪兽为对象才能发动。从自己的卡组·墓地选那1只同名怪兽加入手卡或无视召唤条件特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,61606250+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c61606250.cost)
	e1:SetTarget(c61606250.target)
	e1:SetOperation(c61606250.activate)
	c:RegisterEffect(e1)
	-- 注册自定义特殊召唤活动计数器（编号61606250），用于跟踪本回合是否已特殊召唤过非龙族怪兽。注（YGO346，Info）：counterfilter 未校验 c:IsFaceup()；本处与 splimit 保持对称，官方裁定亦仅限制不能特殊召唤龙族以外种族的怪兽（在引擎中若贸然加 IsFaceup() 反而会把里侧特召的龙族也误判为非龙族而封锁发动），但若涉及严格判定里侧无公开种族信息的特殊情况仍需留意。
	Duel.AddCustomActivityCounter(61606250,ACTIVITY_SPSUMMON,c61606250.counterfilter)
end
-- 计数器过滤函数：返回该怪兽是否为龙族，非龙族特殊召唤时计数器加1。
function c61606250.counterfilter(c)
	return c:IsRace(RACE_DRAGON)
end
-- 发动代价与誓约限制函数：检查本回合是否未特殊召唤过非龙族怪兽，并施加本回合只能特殊召唤龙族怪兽的誓约限制。
function c61606250.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合自己通过自定义计数器记录的非龙族特殊召唤次数是否为0。
	if chk==0 then return Duel.GetCustomActivityCount(61606250,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是龙族怪兽不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c61606250.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向自己（tp）注册直到回合结束时生效的特殊召唤限制效果。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的判定函数：禁止特殊召唤非龙族怪兽。
function c61606250.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsRace(RACE_DRAGON)
end
-- 过滤自己场上符合条件的「武装龙」（0x111）怪兽：须表侧表示，且卡组·墓地存在可加入手卡或无视条件特殊召唤的同名怪兽。
function c61606250.filter(c,e,tp)
	-- 检查卡片表侧表示、属于「武装龙」字段，且卡组·墓地存在对应的同名怪兽可操作。
	return c:IsFaceup() and c:IsSetCard(0x111) and Duel.IsExistingMatchingCard(c61606250.thfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,e,tp,c:GetCode())
end
-- 过滤卡组或墓地中与对象同名的怪兽卡，需满足能加入手卡或在有怪兽区空位时能无视召唤条件特殊召唤。
function c61606250.thfilter(c,e,tp,code)
	if not (c:IsCode(code) and c:IsType(TYPE_MONSTER)) then return false end
	-- 获取自己怪兽区的可用空位数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	return c:IsAbleToHand() or (ft>0 and c:IsCanBeSpecialSummoned(e,0,tp,true,false))
end
-- 发动时的对象选择函数：检查自己场上是否存在符合条件的「武装龙」怪兽并取其为对象。
function c61606250.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c61606250.filter(chkc,e,tp) end
	-- 检查自己怪兽区是否存在可作为对象的「武装龙」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c61606250.filter,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 提示玩家选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家选择自己场上1只符合条件的「武装龙」怪兽作为对象。
	Duel.SelectTarget(tp,c61606250.filter,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
end
-- 效果处理函数：从自己卡组·墓地选对象怪兽的1只同名怪兽，加入手卡或无视召唤条件特殊召唤并禁止直接攻击。
function c61606250.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的「武装龙」怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 提示玩家选择要操作的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 从自己卡组或墓地选择1张满足条件（并经王家长眠之谷过滤）的同名怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c61606250.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,e,tp,tc:GetCode())
		-- 再次获取自己怪兽区的可用空位数。
		local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
		local sc=g:GetFirst()
		if sc then
			-- 判断是否执行加入手卡分支：只能加入手卡，或同时满足二者时由玩家选择加入手卡（选项1190）而非特殊召唤（选项1152）。
			if sc:IsAbleToHand() and (not sc:IsCanBeSpecialSummoned(e,0,tp,true,false) or ft<=0 or Duel.SelectOption(tp,1190,1152)==0) then
				-- 将选中的同名怪兽加入自己手卡。
				Duel.SendtoHand(sc,nil,REASON_EFFECT)
				-- 向对方展示加入手卡的卡片。
				Duel.ConfirmCards(1-tp,sc)
			else
				-- 否则执行分步特殊召唤，无视召唤条件将该同名怪兽以表侧表示特殊召唤到自己场上。
				if Duel.SpecialSummonStep(sc,0,tp,tp,true,false,POS_FACEUP) then
					-- 这个效果特殊召唤的怪兽不能直接攻击。
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
					e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
					e1:SetReset(RESET_EVENT+RESETS_STANDARD)
					sc:RegisterEffect(e1)
				end
				-- 完成分步特殊召唤过程，触发相关召唤成功时点。
				Duel.SpecialSummonComplete()
			end
		end
	end
end
