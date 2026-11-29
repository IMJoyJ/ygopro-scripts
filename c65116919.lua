--ゴーストリック・スパンキー
local s,id,o=GetID()
-- 卡片初始化函数，注册不能通常召唤的永续效果、手卡二速特召并放置场地或永续陷阱的诱发即时效果，以及变为里侧守备表示的起动效果。
function s.initial_effect(c)
	-- 自己场上没有「鬼计」怪兽存在的场合，这张卡不能召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_CANNOT_SUMMON)
	e1:SetCondition(s.sumcon)
	c:RegisterEffect(e1)
	-- ①：对方把场上的怪兽的效果发动时才能发动（同一连锁上最多1次）。手卡的这张卡里侧守备表示特殊召唤，从自己的手卡·卡组把1张「鬼计」场地魔法卡或「鬼计」永续陷阱卡在自己场上表侧表示放置。那之后，对方墓地有5张以上的场合，可以从手卡把1只怪兽里侧守备表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_MSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_HAND)
	e2:SetCountLimit(1,EFFECT_COUNT_CODE_CHAIN)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	-- ②：1回合1次，自己主要阶段才能发动。这张卡变成里侧守备表示。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(s.postg)
	e3:SetOperation(s.posop)
	c:RegisterEffect(e3)
end
-- 过滤表侧表示的「鬼计」怪兽（用于判断自己怪兽区是否存在「鬼计」怪兽）。
function s.sfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x8d)
end
-- 限制通常召唤的条件函数：检查自己怪兽区是否不存在表侧表示的「鬼计」怪兽。
function s.sumcon(e)
	-- 若自己怪兽区不存在满足s.sfilter条件的「鬼计」怪兽，则返回true以适用不能召唤限制。
	return not Duel.IsExistingMatchingCard(s.sfilter,e:GetHandlerPlayer(),LOCATION_MZONE,0,1,nil)
end
-- 效果①的发动条件函数：判断是否由对方在怪兽区发动了怪兽效果。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取触发当前连锁的效果发动时所在的位置。
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return rp==1-tp and loc==LOCATION_MZONE and re:IsActiveType(TYPE_MONSTER)
end
-- 过滤可放置到场上的卡：属于「鬼计」字段、未被禁止且满足场上唯一性限制的永续陷阱卡（需魔陷区有空位）或场地魔法卡。
function s.mvfilter(c,tp)
	return c:IsSetCard(0x8d) and not c:IsForbidden() and c:CheckUniqueOnField(tp)
		-- 检查卡片是否为永续陷阱卡且自己魔陷区有空位，或者为场地魔法卡。
		and (c:IsAllTypes(TYPE_TRAP+TYPE_CONTINUOUS) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0	or c:IsType(TYPE_FIELD))
end
-- 效果①的目标函数：检查特召条件与可放置卡的存在性，并设置特殊召唤的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己怪兽区有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
		-- 确认自己的卡组或手卡中存在至少1张可放置到场上的「鬼计」永续陷阱卡或场地魔法卡。
		and Duel.IsExistingMatchingCard(s.mvfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil,tp) end
	-- 登记此效果包含将自身特殊召唤的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 过滤可里侧守备表示特殊召唤的怪兽。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEDOWN_DEFENSE)
end
-- 效果①的效果处理函数：里侧守备特召自身并从手卡·卡组表侧放置「鬼计」场地或永续陷阱，满足条件时可追加里侧守备特召手卡怪兽。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查自身是否仍与当前连锁相关，并尝试将其里侧守备表示特殊召唤到自己场上。
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)~=0 then
		-- 向对方确认里侧守备表示特殊召唤到场上的这张卡。
		Duel.ConfirmCards(1-tp,c)
		-- 向自己玩家发送“请选择要放置到场上的卡”的提示消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOFIELD)  --"请选择要放置到场上的卡"
		-- 从自己的卡组或手卡中选择1张满足s.mvfilter条件的卡并获取第一张。
		local tc=Duel.SelectMatchingCard(tp,s.mvfilter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil,tp):GetFirst()
		if tc then
			if tc:IsType(TYPE_FIELD) then
				-- 获取自己场地区域当前存在的场地魔法卡。
				local fc=Duel.GetFieldCard(tp,LOCATION_FZONE,0)
				if fc then
					-- 按规则将自己场地区域原有的场地魔法卡送去墓地。
					Duel.SendtoGrave(fc,REASON_RULE)
					-- 插入效果中断，使原场地送墓与新卡放置视为不同时处理。
					Duel.BreakEffect()
				end
				-- 将所选的「鬼计」场地魔法卡以表侧表示放置到自己场地区域并立即适用效果。
				Duel.MoveToField(tc,tp,tp,LOCATION_FZONE,POS_FACEUP,true)
			else
				-- 将所选的「鬼计」永续陷阱卡以表侧表示放置到自己魔法与陷阱区域并立即适用效果。
				Duel.MoveToField(tc,tp,tp,LOCATION_SZONE,POS_FACEUP,true)
			end
			if tc:IsLocation(LOCATION_SZONE) and tc:IsFaceup()
				-- 检查对方墓地是否存在5张以上的卡。
				and Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_GRAVE,5,nil)
				-- 检查自己怪兽区是否仍有可用空位。
				and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
				-- 检查自己手卡中是否存在可里侧守备表示特殊召唤的怪兽。
				and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp)
				-- 询问玩家是否要追加从手卡里侧守备表示特殊召唤1只怪兽。
				and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				-- 插入效果中断，使后续追加特召与前置放置操作视为不同时处理。
				Duel.BreakEffect()
				-- 向自己玩家发送“请选择要特殊召唤的卡”的提示消息。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				-- 从自己手卡中选择1只可里侧守备表示特殊召唤的怪兽。
				local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
				if g:GetCount()>0 then
					local sc=g:GetFirst()
					local hint=sc:IsPublic()
					-- 将选中的手卡怪兽以里侧守备表示特殊召唤到自己场上。
					Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEDOWN_DEFENSE)
					if hint then
						-- 若该怪兽在手卡时处于公开状态，则向对方确认里侧特召的该卡。
						Duel.ConfirmCards(1-tp,g)
					end
				end
			end
		end
	end
end
-- 效果②的目标函数：检查自身能否变为里侧守备且本回合未发动过该效果，注册防重复标记并设置操作信息。
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanTurnSet() and c:GetFlagEffect(id)==0 end
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
	-- 登记此效果包含改变自身表示形式的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,c,1,0,0)
end
-- 效果②的效果处理函数：若自身仍与连锁相关且为表侧表示，则变为里侧守备表示。
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsFaceup() then
		-- 将自身变更为里侧守备表示。
		Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE)
	end
end
