--リミット・コード
-- 效果：
-- 这个卡名的卡在决斗中只能发动1张。
-- ①：自己墓地有电子界族连接怪兽存在的场合才能把这张卡发动。那些怪兽数量的指示物给这张卡放置，从额外卡组把1只「码语者」怪兽特殊召唤，把这张卡当作装备卡使用给那只怪兽装备。这张卡从场上离开时那只怪兽破坏。
-- ②：自己结束阶段发动。这张卡1个指示物取除。不能取除的场合这张卡破坏。
function c86607583.initial_effect(c)
	c:EnableCounterPermit(0x47)
	-- 这个卡名的卡在决斗中只能发动1张。①：自己墓地有电子界族连接怪兽存在的场合才能把这张卡发动。那些怪兽数量的指示物给这张卡放置，从额外卡组把1只「码语者」怪兽特殊召唤，把这张卡当作装备卡使用给那只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_COUNTER+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,86607583+EFFECT_COUNT_CODE_DUEL+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c86607583.cost)
	e1:SetTarget(c86607583.target)
	e1:SetOperation(c86607583.operation)
	c:RegisterEffect(e1)
	-- 这张卡从场上离开时那只怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e2:SetCode(EVENT_LEAVE_FIELD)
	e2:SetOperation(c86607583.desop)
	c:RegisterEffect(e2)
	-- ②：自己结束阶段发动。这张卡1个指示物取除。不能取除的场合这张卡破坏。【缺陷/YGO402】e3为入连锁诱发必发效果且rcop中调用了Duel.Destroy(c,REASON_EFFECT)，但未设置e3:SetCategory(CATEGORY_DESTROY)（亦未设Target/OperationInfo），可能影响依赖效果分类检测的卡片或连锁判定，应补充SetCategory(CATEGORY_DESTROY)。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetCountLimit(1)
	e3:SetCondition(c86607583.rccon)
	e3:SetOperation(c86607583.rcop)
	c:RegisterEffect(e3)
end
-- 发动代价与维持处理：发动时给自身注册留场效果，并注册监听连锁被无效事件的临时效果。
function c86607583.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	-- 获取当前正在发动的连锁的唯一ID。
	local cid=Duel.GetChainInfo(0,CHAININFO_CHAIN_ID)
	-- 发动后留在场上（本卡作为装备卡使用留场）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_REMAIN_FIELD)
	e1:SetProperty(EFFECT_FLAG_OATH)
	e1:SetReset(RESET_CHAIN)
	c:RegisterEffect(e1)
	-- 若这张卡的发动或效果被无效则取消留场并送去墓地；并定义发动条件与处理流程（①：放置电子界族连接怪兽数量的指示物，从额外卡组特召1只「码语者」怪兽并装备自身）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_DISABLED)
	e2:SetOperation(c86607583.tgop)
	e2:SetLabel(cid)
	e2:SetReset(RESET_CHAIN)
	-- 将监听连锁无效事件的全局临时连续效果注册给玩家tp。
	Duel.RegisterEffect(e2,tp)
end
-- 连锁无效监听处理：若被无效的连锁正是本卡本次发动且仍与该连锁相关联，则取消留场状态使其正常送去墓地。
function c86607583.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取被无效的连锁（ev）的唯一ID。
	local cid=Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)
	if cid~=e:GetLabel() then return end
	if e:GetOwner():IsRelateToChain(ev) then
		e:GetOwner():CancelToGrave(false)
	end
end
-- 特殊召唤过滤函数：筛选「码语者」怪兽且能从额外卡组以表侧表示特殊召唤到可用的额外/连接怪兽区。
function c86607583.spfilter(c,e,tp)
	-- 判定是否为「码语者」（0x101）卡、能否被该效果表侧表示特殊召唤，以及从额外卡组特殊召唤是否有可用格子。
	return c:IsSetCard(0x101) and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- 墓地计数过滤函数：筛选电子界族连接怪兽。
function c86607583.cfilter(c)
	return c:IsRace(RACE_CYBERSE) and c:IsType(TYPE_LINK)
end
-- 发动条件检测：检查是否已通过cost检查、自身能否放置指示物、额外卡组是否有可特召的「码语者」怪兽以及自己墓地是否有电子界族连接怪兽。
function c86607583.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:IsCostChecked()
		-- 检查是否能给这张卡放置至少1个指示物（0x47）。
		and Duel.IsCanAddCounter(tp,0x47,1,e:GetHandler())
		-- 检查额外卡组是否存在满足spfilter的可特殊召唤「码语者」怪兽。
		and Duel.IsExistingMatchingCard(c86607583.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp)
		-- 检查自己墓地是否存在电子界族连接怪兽。
		and Duel.IsExistingMatchingCard(c86607583.cfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 统计自己墓地电子界族连接怪兽的数量。
	local ct=Duel.GetMatchingGroupCount(c86607583.cfilter,tp,LOCATION_GRAVE,0,nil)
	-- 设置放置指示物（0x47）的操作信息，数量为墓地电子界族连接怪兽数量。
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,ct,0,0x47)
	-- 设置从额外卡组特殊召唤1只怪兽的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
	-- 设置将这张卡作为装备卡装备的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备对象限制函数：仅允许装备给e:GetLabelObject()记录的那只特殊召唤出的怪兽。
function c86607583.eqlimit(e,c)
	return e:GetLabelObject()==c
end
-- 效果处理：重新统计自己墓地电子界族连接怪兽数量，给自身放置对应数量的指示物，然后从额外卡组选1只「码语者」怪兽特殊召唤并把自身当作装备卡装备给它；若未能成功特召且自身未确定离场则取消留场。
function c86607583.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 处理时重新统计自己墓地电子界族连接怪兽的数量。
	local ct=Duel.GetMatchingGroupCount(c86607583.cfilter,tp,LOCATION_GRAVE,0,nil)
	if c:IsRelateToEffect(e) and ct>0 and c:IsCanAddCounter(0x47,ct) then
		c:AddCounter(0x47,ct)
		-- 提示玩家tp选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从自己额外卡组选择1只满足spfilter条件的「码语者」怪兽。
		local g=Duel.SelectMatchingCard(tp,c86607583.spfilter,tp,LOCATION_EXTRA,0,1,1,nil,e,tp)
		local tc=g:GetFirst()
		-- 若成功选出怪兽，则以分步方式尝试将其在自己场上表侧表示特殊召唤。
		if tc and Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
			-- 将这张卡当作玩家tp的装备卡装备给刚特殊召唤的怪兽tc。
			Duel.Equip(tp,c,tc)
			-- 把这张卡当作装备卡使用给那只怪兽装备（注册仅限装备给该怪兽tc的EFFECT_EQUIP_LIMIT效果）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c86607583.eqlimit)
			e1:SetLabelObject(tc)
			c:RegisterEffect(e1)
			-- 结束分步特殊召唤流程，正式完成特殊召唤并触发相关时点。
			Duel.SpecialSummonComplete()
		elseif not c:IsStatus(STATUS_LEAVE_CONFIRMED) then
			c:CancelToGrave(false)
		end
	end
end
-- 离场破坏处理：这张卡从场上离开时，若所装备（记录为CardTarget）的怪兽仍在怪兽区则将其破坏。
function c86607583.desop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetHandler():GetFirstCardTarget()
	if tc and tc:IsLocation(LOCATION_MZONE) then
		-- 以效果原因破坏这张卡装备过的那只怪兽tc。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
-- ②效果发动条件：检查当前是否为自己的回合。
function c86607583.rccon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定当前回合玩家是否为控制者tp。
	return Duel.GetTurnPlayer()==tp
end
-- ②效果处理：在自己结束阶段，若这张卡仍表侧存在且与效果关联，则尝试取除1个指示物（0x47）；无法取除的场合以效果原因破坏自身。【缺陷/YGO402】本函数调用Duel.Destroy(c,REASON_EFFECT)，但所属效果e3缺少SetCategory(CATEGORY_DESTROY)。
function c86607583.rcop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		if c:IsCanRemoveCounter(tp,0x47,1,REASON_EFFECT) then
			c:RemoveCounter(tp,0x47,1,REASON_EFFECT)
		else
			-- 不能取除指示物的场合以效果原因破坏自身。【缺陷/YGO402】所属入连锁效果e3未设置e3:SetCategory(CATEGORY_DESTROY)，虽仅在取除失败时破坏，但应补充CATEGORY_DESTROY分类以便响应破坏效果的卡（如星尘龙等）正确判定，建议在initial_effect中为e3添加e3:SetCategory(CATEGORY_DESTROY)。
			Duel.Destroy(c,REASON_EFFECT)
		end
	end
end
