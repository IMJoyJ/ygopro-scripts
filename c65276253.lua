--B・L・A・C・Kパルフェ
local s,id,o=GetID()
-- 卡片初始化函数，记录关联卡名「黑魔术少女」，并注册永续魔法发动效果、检索「魔术少女」怪兽的起动效果，以及监听对方召唤·特召后触发手卡特召与无效效果的诱发体系。
function s.initial_effect(c)
	-- 为该卡关联卡名「黑魔术少女」（38033121），记录其效果文本中记述了该卡名。
	aux.AddCodeList(c,38033121)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：自己主要阶段才能发动。从卡组把1只「魔术少女」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id)
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	-- ②（时点监听）：对方把怪兽召唤·特殊召唤的场合，触发自定义事件以供②效果发动。
	local e30=Effect.CreateEffect(c)
	e30:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e30:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e30:SetCode(EVENT_SUMMON_SUCCESS)
	e30:SetRange(LOCATION_SZONE)
	e30:SetCondition(s.regcon)
	e30:SetOperation(s.regop)
	c:RegisterEffect(e30)
	local e31=e30:Clone()
	e31:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e31)
	-- ②：对方把怪兽召唤·特殊召唤的场合才能发动。把和自己场上的表侧表示怪兽属性不同的1只「魔术少女」怪兽从手卡特殊召唤。那之后，自己场上有「黑魔术少女」存在的场合，可以选场上1张表侧表示的卡的效果直到回合结束时无效。
	local e32=Effect.CreateEffect(c)
	e32:SetDescription(aux.Stringid(id,1))
	e32:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_DISABLE)
	e32:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e32:SetCode(EVENT_CUSTOM+id)
	e32:SetProperty(EFFECT_FLAG_DELAY)
	e32:SetRange(LOCATION_SZONE)
	e32:SetCondition(s.spcon)
	e32:SetTarget(s.sptg)
	e32:SetOperation(s.spop)
	c:RegisterEffect(e32)
end
-- 过滤可检索的卡：属于「魔术少女」字段、是怪兽卡且可以加入手卡。
function s.thfilter(c)
	return c:IsSetCard(0x20a2) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- 效果①的目标函数：检查卡组中是否有可检索的「魔术少女」怪兽，并设置加入手卡的操作信息。
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己卡组存在至少1张满足s.thfilter条件的「魔术少女」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记此效果包含从自己卡组把1张卡加入手卡的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- 效果①的效果处理函数：从卡组选择1只「魔术少女」怪兽加入手卡并向对方确认。
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己玩家发送“请选择要加入手牌的卡”的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组中选择1张满足s.thfilter条件的「魔术少女」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选怪兽加入自己手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方确认加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,g)
	end
end
-- 过滤刚召唤·特殊召唤的卡：检查其召唤玩家是否为对方。
function s.cfilter(c,tp)
	return c:IsSummonPlayer(1-tp)
end
-- 时点监听条件函数：检查此次召唤·特殊召唤的怪兽中是否存在由对方召唤的怪兽。
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.cfilter,1,nil,tp)
end
-- 时点监听处理函数：若当前不在连锁中则立即触发自定义事件，否则注册连锁结束时触发的临时持续效果。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 判断当前是否处于无连锁且并非连锁结束时点的状态。
	if Duel.GetCurrentChain()==0 and not Duel.CheckEvent(EVENT_CHAIN_END) then
		-- 立即以自身为对象触发自定义事件EVENT_CUSTOM+id。
		Duel.RaiseEvent(c,EVENT_CUSTOM+id,re,r,rp,ep,ev)
	elseif c:GetFlagEffect(id)==0 then
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1)
		-- ②（延迟触发）：若对方在连锁处理中召唤·特殊召唤怪兽，则在连锁结束时触发②效果的发动时点。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_CHAIN_END)
		e1:SetLabelObject(c)
		e1:SetOperation(s.raiseop)
		-- 为自己玩家注册监听连锁结束时点的临时全局效果。
		Duel.RegisterEffect(e1,tp)
	end
end
-- 连锁结束触发函数：若卡片带有标记则清除标记并触发自定义事件，随后注销自身效果。
function s.raiseop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetLabelObject()
	if c:GetFlagEffect(id)>0 then
		c:ResetFlagEffect(id)
		-- 在连锁结束时以自身为对象触发自定义事件EVENT_CUSTOM+id。
		Duel.RaiseEvent(c,EVENT_CUSTOM+id,re,r,rp,ep,ev)
	end
	e:Reset()
end
-- 效果②的发动条件函数：检查当前自定义事件的事件组是否包含这张卡。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsContains(e:GetHandler())
end
-- 过滤指定属性的表侧表示怪兽，用于校验场上是否已有同属性怪兽。
function s.attfilter(c,att)
	return c:IsFaceup() and c:IsAttribute(att)
end
-- 过滤可特殊召唤的卡：属于「魔术少女」字段、可正常特殊召唤且自己怪兽区不存在同属性表侧怪兽。
function s.spfilter(c,e,tp)
	return c:IsSetCard(0x20a2) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己怪兽区不存在与候选怪兽属性相同的表侧表示怪兽。
		and not Duel.IsExistingMatchingCard(s.attfilter,tp,LOCATION_MZONE,0,1,c,c:GetAttribute())
end
-- 效果②的目标函数：检查怪兽区空位与手卡可特召怪兽的存在性。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认自己怪兽区有可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认自己手卡存在至少1只满足s.spfilter条件的「魔术少女」怪兽。
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 登记此效果包含从自己手卡特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 过滤表侧表示的「黑魔术少女」（38033121）。
function s.dfilter(c)
	return c:IsFaceup() and c:IsCode(38033121)
end
-- 效果②的效果处理函数：从手卡特召属性不重复的「魔术少女」怪兽；若场上有「黑魔术少女」，可追加选场上1张表侧卡使其效果无效至回合结束。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否仍有可用空位，若无空位则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	-- 向自己玩家发送“请选择要特殊召唤的卡”的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己手卡中选择1只满足s.spfilter条件的「魔术少女」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	-- 判断是否选到怪兽并将其以表侧表示成功特殊召唤到自己场上。
	if g:GetCount()>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0
		-- 检查自己场上是否存在表侧表示的「黑魔术少女」。
		and Duel.IsExistingMatchingCard(s.dfilter,tp,LOCATION_ONFIELD,0,1,nil)
		-- 检查双方场上是否存在可被无效的除自身以外的表侧表示卡。
		and Duel.IsExistingMatchingCard(aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,aux.ExceptThisCard(e))
		-- 询问玩家是否要追加使场上1张卡的效果无效。
		and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
		-- 插入效果中断，使特殊召唤与后续无效效果视为不同时处理。
		Duel.BreakEffect()
		-- 向自己玩家发送“请选择要无效的卡”的提示消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
		-- 从双方场上选择1张可被无效的除自身以外的卡。
		local sg=Duel.SelectMatchingCard(tp,aux.NegateAnyFilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,aux.ExceptThisCard(e))
		local tc=sg:GetFirst()
		if tc and tc:IsCanBeDisabledByEffect(e,false) then
			-- 使与目标卡相关的当前连锁效果无效化，并在卡片变成里侧表示时重置。
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- 使选定的场上表侧表示卡直到回合结束时处于无效状态。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			-- 使选定的场上表侧表示卡的效果直到回合结束时无效。
			local e2=Effect.CreateEffect(e:GetHandler())
			e2:SetType(EFFECT_TYPE_SINGLE)
			e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetValue(RESET_TURN_SET)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e2)
			if tc:IsType(TYPE_TRAPMONSTER) then
				-- 若选定的卡为陷阱怪兽，使该卡作为怪兽的效果直到回合结束时无效。
				local e3=Effect.CreateEffect(e:GetHandler())
				e3:SetType(EFFECT_TYPE_SINGLE)
				e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
				e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
				e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
				tc:RegisterEffect(e3)
			end
		end
	end
end
