--運命の囚人
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：连接4怪兽连接召唤的场合才能发动1次。给这张卡放置1个指示物（最多3个）。那之后，可以让这张卡的指示物数量的以下效果适用。
-- ●1个：宣言1个卡名。这个回合，原本卡名和宣言的卡相同的卡的效果无效化。
-- ●2个：从自己墓地选1只4星以下的怪兽特殊召唤。
-- ●3个：这张卡送去墓地，从额外卡组把1只连接4怪兽特殊召唤。
function c27104921.initial_effect(c)
	c:EnableCounterPermit(0x61)
	c:SetCounterLimit(0x61,3)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,27104921+EFFECT_COUNT_CODE_OATH)
	c:RegisterEffect(e1)
	-- ①：连接4怪兽连接召唤的场合才能发动1次。给这张卡放置1个指示物（最多3个）。那之后，可以让这张卡的指示物数量的以下效果适用。●1个：宣言1个卡名。这个回合，原本卡名和宣言的卡相同的卡的效果无效化。●2个：从自己墓地选1只4星以下的怪兽特殊召唤。●3个：这张卡送去墓地，从额外卡组把1只连接4怪兽特殊召唤。（缺陷提示：e2 漏声明 CATEGORY_GRAVE_SPSUMMON 且 target 未对墓地调用 SetOperationInfo，详见第 77 行诊断）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_COUNTER+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(c27104921.condition)
	e2:SetTarget(c27104921.target)
	e2:SetOperation(c27104921.operation)
	c:RegisterEffect(e2)
end
-- 过滤函数：判定怪兽是否为表侧表示且通过连接召唤出场的连接4怪兽（未限定控制者，双方场上均触发）
function c27104921.cfilter(c,tp)
	return c:IsLink(4) and c:IsSummonType(SUMMON_TYPE_LINK) and c:IsFaceup()
end
-- 发动条件：检查引发本次事件的特殊召唤怪兽组 eg 中是否存在满足 cfilter 的连接4怪兽
function c27104921.condition(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c27104921.cfilter,1,nil,tp)
end
-- 效果对象与发动检测处理函数（缺陷：仅声明了放置指示物的操作信息，漏写墓地特殊召唤相关的 SetOperationInfo，导致《屋敷童》等无法正确连锁，详见官方 FAQ fid=23215）
function c27104921.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：确认能否给这张卡放置1个 0x61 指示物（最多3个，未满方可发动）
	if chk==0 then return Duel.IsCanAddCounter(tp,0x61,1,e:GetHandler()) end
	-- 设置操作信息：告知引擎本次效果将放置1个 0x61 指示物（缺陷：未追加 CATEGORY_GRAVE_SPSUMMON / LOCATION_GRAVE 的操作信息）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0x61)
end
-- 效果处理函数：放置1个指示物后，按指示物当前数量（1/2/3）分别询问并适用对应分支效果
function c27104921.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		c:AddCounter(0x61,1)
		local ct=c:GetCounter(0x61)
		-- 若放置后指示物恰好为1个，询问控制者是否适用「宣言卡名并使其无效化」的效果
		if ct==1 and Duel.SelectYesNo(tp,aux.Stringid(27104921,0)) then  --"是否宣言卡名无效化？"
			-- 中断当前效果处理（使放置指示物与后续宣言无效化的处理视为不同时进行）
			Duel.BreakEffect()
			-- 向控制者发送提示消息：请宣言一个卡名
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CODE)  --"请宣言一个卡名"
			-- 令控制者宣言1个卡名并记录其卡号到 ac
			local ac=Duel.AnnounceCard(tp)
			-- 宣言1个卡名。这个回合，原本卡名和宣言的卡相同的卡的效果无效化。（注册全局场地效果 EFFECT_DISABLE，使双方场上原本卡名为 ac 的魔法·陷阱以及带效果的怪兽效果无效，回合结束重置）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetTargetRange(LOCATION_ONFIELD,LOCATION_ONFIELD)
			e1:SetTarget(c27104921.distg1)
			e1:SetLabel(ac)
			e1:SetReset(RESET_PHASE+PHASE_END)
			-- 向当前决斗注册全局效果 e1（使宣言卡名在场上的效果无效）
			Duel.RegisterEffect(e1,tp)
			-- 宣言1个卡名。这个回合，原本卡名和宣言的卡相同的卡的效果无效化。（注册全局连锁处理持续效果 EVENT_CHAIN_SOLVING，当原本卡名为 ac 的卡发动效果时在解决时使其无效，回合结束重置）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e2:SetCode(EVENT_CHAIN_SOLVING)
			e2:SetCondition(c27104921.discon)
			e2:SetOperation(c27104921.disop)
			e2:SetLabel(ac)
			e2:SetReset(RESET_PHASE+PHASE_END)
			-- 向当前决斗注册全局效果 e2（在连锁处理时无效宣言卡名的发动效果）
			Duel.RegisterEffect(e2,tp)
			-- 宣言1个卡名。这个回合，原本卡名和宣言的卡相同的卡的效果无效化。（注册全局场地效果 EFFECT_DISABLE_TRAPMONSTER，使双方怪兽区原本卡名为 ac 的陷阱怪兽无效，回合结束重置）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_FIELD)
			e3:SetCode(EFFECT_DISABLE_TRAPMONSTER)
			e3:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
			e3:SetTarget(c27104921.distg2)
			e3:SetLabel(ac)
			e3:SetReset(RESET_PHASE+PHASE_END)
			-- 向当前决斗注册全局效果 e3（使宣言卡名的陷阱怪兽效果无效）
			Duel.RegisterEffect(e3,tp)
		end
		-- 获取己方墓地中所有满足 spfilter1 且不受《王家长眠之谷》影响的4星以下可特殊召唤怪兽
		local g1=Duel.GetMatchingGroup(aux.NecroValleyFilter(c27104921.spfilter1),tp,LOCATION_GRAVE,0,nil,e,tp)
		-- 若放置后指示物恰好为2个且墓地存在可选怪兽，询问控制者是否从墓地特殊召唤
		if ct==2 and g1:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(27104921,1)) then  --"是否从墓地特殊召唤？"
			-- 中断当前效果处理（使放置指示物与从墓地特殊召唤视为不同时进行）
			Duel.BreakEffect()
			-- 向控制者发送提示消息：请选择要特殊召唤的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg1=g1:Select(tp,1,1,nil)
			-- 【真实脚本缺陷·YGO265】此处执行非取对象从墓地特殊召唤怪兽，但 e2:SetCategory 未声明 CATEGORY_GRAVE_SPSUMMON 且 target 未调用 Duel.SetOperationInfo(0,CATEGORY_GRAVE_SPSUMMON,nil,1,tp,LOCATION_GRAVE)。经核查官方 FAQ fid=23215，已明确将「命运的囚人」①列为『包含从墓地特殊召唤怪兽的效果』，无论指示物数量及墓地是否有怪兽，对方均可连锁《屋敷童》等。缺少该声明会导致《屋敷童》《闭锁世界的冥神》无法正常连锁。正确做法：在 e2:SetCategory 中补充 +CATEGORY_GRAVE_SPSUMMON，并在 target 中补充对应 SetOperationInfo。
			Duel.SpecialSummon(sg1,0,tp,tp,false,false,POS_FACEUP)
		end
		-- 获取己方额外卡组中所有满足 spfilter2 的连接4可特殊召唤怪兽
		local g2=Duel.GetMatchingGroup(c27104921.spfilter2,tp,LOCATION_EXTRA,0,nil,e,tp)
		-- 若放置后指示物恰好为3个、额外卡组存在可选怪兽且自身可送去墓地，询问控制者是否适用该效果
		if ct==3 and g2:GetCount()>0 and c:IsAbleToGrave() and Duel.SelectYesNo(tp,aux.Stringid(27104921,2)) then  --"是否从额外卡组特殊召唤？"
			-- 中断当前效果处理（使放置指示物与后续送墓并特召视为不同时进行）
			Duel.BreakEffect()
			-- 将这张卡作为效果送去墓地，并确认其实际送墓且当前位于墓地
			if Duel.SendtoGrave(c,REASON_EFFECT)>0 and c:IsLocation(LOCATION_GRAVE) then
				-- 向控制者发送提示消息：请选择要特殊召唤的卡
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
				local sg2=g2:Select(tp,1,1,nil)
				-- 将从额外卡组选择的1只连接4怪兽在自己场上表侧表示特殊召唤
				Duel.SpecialSummon(sg2,0,tp,tp,false,false,POS_FACEUP)
			end
		end
	end
end
-- 效果适用范围过滤（EFFECT_DISABLE）：匹配原本卡名等于宣言卡号 ac 的魔法·陷阱卡，或本身/原本为效果怪兽的怪兽卡
function c27104921.distg1(e,c)
	local ac=e:GetLabel()
	if c:IsType(TYPE_SPELL+TYPE_TRAP) then
		return c:IsOriginalCodeRule(ac)
	else
		return c:IsOriginalCodeRule(ac) and (c:IsType(TYPE_EFFECT) or c:GetOriginalType()&TYPE_EFFECT~=0)
	end
end
-- 陷阱怪兽无效过滤（EFFECT_DISABLE_TRAPMONSTER）：匹配原本卡名等于宣言卡号 ac 的卡
function c27104921.distg2(e,c)
	local ac=e:GetLabel()
	return c:IsOriginalCodeRule(ac)
end
-- 连锁无效条件：判断当前连锁处理中的效果发动源卡片的原本卡名是否等于宣言卡号 ac
function c27104921.discon(e,tp,eg,ep,ev,re,r,rp)
	local ac=e:GetLabel()
	return re:GetHandler():IsOriginalCodeRule(ac)
end
-- 连锁无效处理：调用 Duel.NegateEffect 无效该连锁效果
function c27104921.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使连锁编号为 ev 的效果无效化
	Duel.NegateEffect(ev)
end
-- 墓地特殊召唤过滤函数：判定卡片是否为4星以下且可被本效果特殊召唤的怪兽
function c27104921.spfilter1(c,e,tp)
	return c:IsLevelBelow(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 额外卡组特殊召唤过滤函数：判定卡片是否为连接4且可被本效果特殊召唤的怪兽
function c27104921.spfilter2(c,e,tp)
	return c:IsLink(4) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
