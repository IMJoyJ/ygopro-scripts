--シンクロ・オーバーテイク
-- 效果：
-- 这个卡名的卡在1回合只能发动1张，这张卡发动的回合，自己不是同调怪兽不能从额外卡组特殊召唤。
-- ①：把额外卡组1只同调怪兽给对方观看，从自己的卡组·墓地选那只怪兽有卡名记述的1只同调素材怪兽加入手卡或特殊召唤。
function c99243014.initial_effect(c)
	-- ①：把额外卡组1只同调怪兽给对方观看，从自己的卡组·墓地选那只怪兽有卡名记述的1只同调素材怪兽加入手卡或特殊召唤。（这个卡名的卡在1回合只能发动1张）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,99243014+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c99243014.cost)
	e1:SetTarget(c99243014.target)
	e1:SetOperation(c99243014.activate)
	c:RegisterEffect(e1)
	-- 在initial_effect中注册自定义活动计数器（99243014），记录玩家本回合是否从额外卡组特殊召唤过非同调怪兽。【Info提示·YGO346】counterfilter未校验c:IsFaceup()；常规额外卡组怪兽均表侧特召且ocgcore底层get_type()按卡数据判定，属低风险边界提示而非明显功能缺陷，但从规则严谨性角度在极端里侧特召场景下可留意。
	Duel.AddCustomActivityCounter(99243014,ACTIVITY_SPSUMMON,c99243014.counterfilter)
end
-- 自定义活动计数器的过滤函数：若怪兽不是从额外卡组特殊召唤的，或属于同调怪兽，则返回true（不触发限制计数）。
function c99243014.counterfilter(c)
	return not c:IsSummonLocation(LOCATION_EXTRA) or c:IsType(TYPE_SYNCHRO)
end
-- 发动代价函数：检查本回合此前未从额外卡组特殊召唤过非同调怪兽，并施加本回合只能从额外卡组特殊召唤同调怪兽的誓约限制。
function c99243014.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查玩家tp在本回合内违反counterfilter的特殊召唤次数是否为0。
	if chk==0 then return Duel.GetCustomActivityCount(99243014,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合，自己不是同调怪兽不能从额外卡组特殊召唤。（通过注册EFFECT_FLAG_OATH誓约型EFFECT_CANNOT_SPECIAL_SUMMON效果限制实现）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c99243014.splimit)
	-- 将本回合从额外卡组特殊召唤非同调怪兽的限制效果注册给玩家tp。
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制过滤函数：禁止从额外卡组（LOCATION_EXTRA）特殊召唤不属于同调怪兽（TYPE_SYNCHRO）的怪兽。
function c99243014.splimit(e,c)
	return c:IsLocation(LOCATION_EXTRA) and not c:IsType(TYPE_SYNCHRO)
end
-- 过滤函数：筛选额外卡组中同调怪兽，且满足卡组·墓地中存在其卡名记述的同调素材怪兽可加入手卡或特殊召唤。
function c99243014.ffilter(c,e,tp,ft)
	-- 检查候选卡是否为同调怪兽，且卡组·墓地存在满足c99243014.spfilter条件的对应同调素材怪兽。
	return c:IsType(TYPE_SYNCHRO) and Duel.IsExistingMatchingCard(c99243014.spfilter,tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil,c,e,tp,ft)
end
-- 过滤函数：筛选卡名被记录于同调怪兽fc的素材列表中（aux.IsMaterialListCode），且能够加入手卡或在有空位时可特殊召唤的怪兽。
function c99243014.spfilter(c,fc,e,tp,ft)
	-- 判定候选卡是否为fc的记述素材，且满足可加入手卡或（自己怪兽区有空位且可特殊召唤）之一。
	return aux.IsMaterialListCode(fc,c:GetCode()) and (c:IsAbleToHand() or ft>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false))
end
-- 效果目标函数：检查自己额外卡组中是否存在满足ffilter的同调怪兽，并同时登记加入手卡（CATEGORY_TOHAND）和特殊召唤（CATEGORY_SPECIAL_SUMMON）的操作信息。
function c99243014.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己主要怪兽区的可用空位数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 发动条件检查：确认额外卡组中存在至少1只符合c99243014.ffilter条件的同调怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c99243014.ffilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,ft) end
	-- 登记当前连锁的加入手卡（CATEGORY_TOHAND）操作信息，来源为自己卡组与墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
	-- 登记当前连锁的特殊召唤（CATEGORY_SPECIAL_SUMMON）操作信息，来源为自己卡组与墓地。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- 效果处理函数：选择额外卡组1只同调怪兽给对方观看，再从卡组·墓地选1只对应的记述同调素材怪兽（受王家长眠之谷限制过滤），由玩家选择加入手卡或特殊召唤。
function c99243014.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取处理时自己主要怪兽区的可用空位数。
	local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
	-- 向玩家提示选择给对方确认的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让玩家从自己额外卡组中选择1只满足c99243014.ffilter条件的同调怪兽。
	local tc=Duel.SelectMatchingCard(tp,c99243014.ffilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,ft):GetFirst()
	if tc then
		-- 将选中的同调怪兽展示给对方观看。
		Duel.ConfirmCards(1-tp,tc)
		-- 向玩家提示选择要操作的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_OPERATECARD)  --"请选择要操作的卡"
		-- 让玩家从自己卡组·墓地中选择1只经aux.NecroValleyFilter过滤且满足c99243014.spfilter条件的同调素材怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c99243014.spfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil,tc,e,tp,ft)
		local cc=g:GetFirst()
		if cc then
			-- 判断是否加入手卡：若该卡可加入手卡，且（不能特殊召唤、没有怪兽区空位或玩家选择「加入手卡」选项）时执行加入手卡，否则执行特殊召唤。
			if cc:IsAbleToHand() and (not cc:IsCanBeSpecialSummoned(e,0,tp,false,false) or ft<=0 or Duel.SelectOption(tp,1190,1152)==0) then
				-- 将选中的同调素材怪兽以效果（REASON_EFFECT）加入手卡。
				Duel.SendtoHand(cc,nil,REASON_EFFECT)
				-- 向对方展示加入手卡的卡片。
				Duel.ConfirmCards(1-tp,cc)
			else
				-- 将选中的同调素材怪兽以表侧表示（POS_FACEUP）特殊召唤到自己场上。
				Duel.SpecialSummon(cc,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
