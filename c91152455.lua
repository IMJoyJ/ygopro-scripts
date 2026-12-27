--メタル化・鋼炎装甲
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：把有「金属化·强化反射装甲」的卡名记述的自己场上1只表侧表示怪兽解放才能把这张卡发动。把有「金属化·强化反射装甲」的卡名记述的1只不能通常召唤的怪兽无视召唤条件从卡组特殊召唤。那之后，可以把这张卡当作持有以下效果的装备卡使用给那只怪兽装备。
-- ●装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡送去墓地。
local s,id,o=GetID()
-- 初始化卡片：登记「金属化·强化反射装甲」(89812483)的卡名记述，并注册发动效果e1（满足解放条件时从卡组无视召唤条件特召指定怪兽，并可选将自身当作装备卡装备）。
function s.initial_effect(c)
	-- 登记本卡文本中记述了「金属化·强化反射装甲」(89812483)的卡名。
	aux.AddCodeList(c,89812483)
	-- 这个卡名的卡在1回合只能发动1张。①：把有「金属化·强化反射装甲」的卡名记述的自己场上1只表侧表示怪兽解放才能把这张卡发动。把有「金属化·强化反射装甲」的卡名记述的1只不能通常召唤的怪兽无视召唤条件从卡组特殊召唤。那之后，可以把这张卡当作持有以下效果的装备卡使用给那只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(s.cost)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 定义解放代价筛选函数s.cfilter：检查自己场上表侧表示、记述有89812483卡名且解放后至少能空出1个怪兽区的怪兽。
function s.cfilter(c,e,tp)
	-- 要求卡片记述有「金属化·强化反射装甲」(89812483)、处于表侧表示，且将其解放后自己场上存在可用怪兽区。
	return aux.IsCodeListed(c,89812483) and c:IsFaceup() and Duel.GetMZoneCount(tp,c)>0
end
-- 发动代价s.cost：标记Label为100，检查并选择自己场上1只满足s.cfilter的怪兽作为代价解放。
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	-- 在合法性检查阶段（chk==0），确认存在可解放的1只满足s.cfilter的怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,s.cfilter,1,nil,e,tp) end
	-- 让玩家从自己场上选择1只满足s.cfilter的怪兽。
	local g=Duel.SelectReleaseGroup(tp,s.cfilter,1,1,nil,e,tp)
	-- 将选中的怪兽作为发动代价（REASON_COST）解放。
	Duel.Release(g,REASON_COST)
end
-- 定义特殊召唤目标筛选函数s.spfilter：筛选卡组中记述有89812483卡名、不能通常召唤且可被无视条件与苏生限制特召的怪兽。
function s.spfilter(c,e,tp)
	-- 要求卡片记述有「金属化·强化反射装甲」(89812483)、属于怪兽卡且不能通常召唤。
	return aux.IsCodeListed(c,89812483) and c:IsType(TYPE_MONSTER) and not c:IsSummonableCard()
		and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
-- 目标检查函数s.target：在chk==0时确认已支付解放代价（或场上本有空位）且卡组存在可特召对象；并登记卡组特召的操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local res=e:GetLabel()==100
		-- 确认已通过cost解放（res为true）或自己怪兽区有空位，同时卡组存在至少1只满足s.spfilter的怪兽。
		return (res or Duel.GetLocationCount(tp,LOCATION_MZONE)>0) and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
	end
	-- 设置操作信息：预计从自己卡组特殊召唤1只怪兽（不取对象）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
-- 效果处理s.activate：若怪兽区有空位，则从卡组选1只符合条件的怪兽无视条件与苏生限制表侧表示特殊召唤；若成功且满足发动时已支付解放代价、本卡仍在场上并关联本次效果，则玩家可选择是否将本卡当作持有代破效果的装备卡装备给该怪兽。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 若处理时自己怪兽区没有可用空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local c=e:GetHandler()
	-- 向玩家发送选择提示：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己卡组中选择1只满足s.spfilter的怪兽并取其第一张卡对象tc。
	local tc=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp):GetFirst()
	-- 检查tc存在、将其无视召唤条件与苏生限制表侧表示特殊召唤成功，且e:GetLabel()==100（确实经过解放代价发动）。
	if tc and Duel.SpecialSummon(tc,0,tp,tp,true,true,POS_FACEUP)~=0 and e:GetLabel()==100
		-- 进一步检查本卡仍在场上、仍与本效果相关联，并询问玩家是否将本卡装备给刚特召的怪兽。
		and c:IsOnField() and c:IsRelateToEffect(e) and Duel.SelectYesNo(tp,aux.Stringid(id,1)) then  --"是否装备？"
		-- 插入效果中断（BreakEffect），使后续装备处理与之前的特殊召唤视为不同时处理。
		Duel.BreakEffect()
		c:CancelToGrave(true)
		-- 尝试将本卡作为自己方的装备卡装备给怪兽tc；成功则注册装备限制与代破效果，失败则恢复送墓标记。
		if Duel.Equip(tp,c,tc) then
			-- 注册装备对象限制效果e1（不会被无效）：仅能装备给这次特召的怪兽（即e:GetOwner()）。
			local e1=Effect.CreateEffect(tc)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(s.eqlimit)
			c:RegisterEffect(e1)
			-- ●装备怪兽被战斗·效果破坏的场合，可以作为代替把这张卡送去墓地。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_EQUIP)
			e2:SetCode(EFFECT_DESTROY_REPLACE)
			e2:SetTarget(s.destg)
			e2:SetOperation(s.desop)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			c:RegisterEffect(e2)
		else
			c:CancelToGrave(false)
		end
	end
end
-- 定义装备限制判定s.eqlimit：仅允许装备给创建该效果的持有怪兽（即被特召的tc）。
function s.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 【真实缺陷/YGO312】破坏代替目标函数s.destg：检查本卡可送墓、未处于破坏确定状态，且装备怪兽tg因战斗或效果将被破坏。但缺少 not tg:IsReason(REASON_REPLACE) 校验（静态分析提示为缺少 not c:IsReason(REASON_REPLACE)，实际此处待代替破坏的对象是装备怪兽tg而非装备卡自身c），导致装备怪兽若作为别的破坏代替目标被破坏时可能引发非法的嵌套/链式破坏代替。正确写法应在条件中补充 and not tg:IsReason(REASON_REPLACE)。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local tg=c:GetEquipTarget()
	if chk==0 then return c:IsAbleToGrave() and not c:IsStatus(STATUS_DESTROY_CONFIRMED)
		and tg and tg:IsReason(REASON_BATTLE+REASON_EFFECT) end
	-- 询问玩家是否适用本卡的破坏代替效果（系统提示编号96对应代破询问）。
	return Duel.SelectEffectYesNo(tp,c,96)
end
-- 破坏代替操作函数s.desop：将本卡以效果和代替原因送去墓地。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 将装备卡自身以 REASON_EFFECT+REASON_REPLACE 原因送去墓地以代替装备怪兽被破坏。
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT+REASON_REPLACE)
end
