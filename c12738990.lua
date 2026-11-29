--鋼鉄の騎士 ギア・フリード
local s,id,o=GetID()
-- 初始化卡片效果函数：注册手卡二速特召并装备墓地怪兽的效果、场上起动破坏装备并检索怪兽的效果，以及全局破坏事件监听效果。
function s.initial_effect(c)
	-- ①：自己怪兽区域的怪兽被战斗或效果破坏的回合，自己·对方回合才能发动。这张卡从手卡特殊召唤。那之后，从自己墓地选1只怪兽当作攻击力上升800的装备魔法卡使用给这张卡装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：自己主要阶段才能发动。给这张卡装备的卡全部破坏。那之后，可以从卡组把1只拥有与那之中有等级的怪兽卡相同属性·种族且等级不同的怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_SEARCH+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.destg)
	e2:SetOperation(s.desop)
	c:RegisterEffect(e2)
	if not s.global_check then
		s.global_check=true
		-- 监听场上怪兽被战斗或效果破坏的全局处理，用于判定①效果「自己怪兽区域的怪兽被战斗或效果破坏的回合，自己·对方回合才能发动。这张卡从手卡特殊召唤。那之后，从自己墓地选1只怪兽当作装备卡给这张卡装备」的发动条件。
		local ge1=Effect.CreateEffect(c)
		ge1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		ge1:SetCode(EVENT_DESTROYED)
		ge1:SetOperation(s.checkop)
		-- 全局注册破坏事件监听效果ge1，使双方玩家都能记录破坏标识。
		Duel.RegisterEffect(ge1,0)
	end
end
-- 过滤函数：判断卡片是否原本处于tp的怪兽区且因战斗或效果被破坏。
function s.cfilter(c,tp)
	return c:IsPreviousControler(tp)
		and c:IsPreviousLocation(LOCATION_MZONE)
		and c:IsReason(REASON_BATTLE+REASON_EFFECT)
end
-- 全局破坏处理函数：检查被破坏的卡中是否有属于任一玩家怪兽区的卡，若有则为该玩家注册持续到回合结束的标识。
function s.checkop(e,tp,eg,ep,ev,re,r,rp)
	for p=0,1 do
		if eg:IsExists(s.cfilter,1,nil,p) then
			-- 为玩家p注册本回合生效的标识效果（持续至结束阶段）。
			Duel.RegisterFlagEffect(p,id,RESET_PHASE+PHASE_END,0,1)
		end
	end
end
-- ①效果发动条件：检查自己本回合是否已注册过怪兽被破坏的标识。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己本回合的破坏标识计数是否大于0。
	return Duel.GetFlagEffect(tp,id)>0
end
-- 过滤函数：筛选墓地中满足场上唯一性且未被禁止、可作为装备卡的怪兽。
function s.eqfilter(c,tp)
	return c:IsType(TYPE_MONSTER)
		and c:CheckUniqueOnField(tp) and not c:IsForbidden()
end
-- ①效果发动检查：确认自己怪兽区与魔陷区均有空位、自身可特召且墓地存在可装备的怪兽。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己墓地是否存在符合条件的待装备怪兽。
		and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp)
		-- 检查自己魔法与陷阱区域是否至少有1个空位。
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 end
	-- 设置本次连锁的特殊召唤操作信息（将自身特殊召唤）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	-- 设置本次连锁的卡片离开墓地操作信息（从自己墓地选1只怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,LOCATION_GRAVE)
end
-- ①效果处理函数：先将自身特殊召唤到场上，若有魔陷区空位再从墓地选1只怪兽装备给自身并赋予加攻效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认自身仍与连锁相关，将其表侧表示特殊召唤成功，且自己魔陷区仍有空位。
	if c:IsRelateToChain() and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 向玩家发送选择要装备的卡的提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从自己墓地选择1只不受王家长眠之谷影响的合规怪兽作为装备卡。
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.eqfilter),tp,LOCATION_GRAVE,0,1,1,nil,tp)
		local sc=g:GetFirst()
		-- 若成功选中怪兽并将其作为装备卡装备给自身，则继续赋予装备相关效果。
		if sc and Duel.Equip(tp,sc,c) then
			-- 赋予装备条件限制：使该装备卡仅能装备于这张卡（「给这张卡装备」）。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetLabelObject(c)
			e1:SetValue(s.eqlimit)
			sc:RegisterEffect(e1)
			-- 「当作攻击力上升800的装备卡使用」：装备怪兽的攻击力上升800。
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetValue(800)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			sc:RegisterEffect(e2)
		end
	end
end
-- 装备对象限制判定函数：仅允许装备给LabelObject所记录的这张卡。
function s.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 过滤函数：判断魔陷区的卡是否正装备在怪兽ec上。
function s.deqfilter(c,ec)
	return c:GetEquipTarget()==ec
end
-- ②效果目标设定：检查场上是否存在给自身装备的卡，获取这些卡并设置破坏操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查双方魔陷区是否存在至少1张装备在自身上的卡。
	if chk==0 then return Duel.IsExistingMatchingCard(s.deqfilter,tp,LOCATION_SZONE,LOCATION_SZONE,1,nil,c) end
	-- 获取双方魔陷区中所有装备在自身上的卡组成的卡片组。
	local g=Duel.GetMatchingGroup(s.deqfilter,tp,LOCATION_SZONE,LOCATION_SZONE,nil,c)
	-- 设置本次连锁的破坏操作信息，目标为这些装备卡。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 过滤函数：判断怪兽c是否与被破坏的怪兽卡rc同属性、同种族但等级不同。
function s.ckfilter(c,rc)
	return c:IsAttribute(rc:GetAttribute()) and c:IsRace(rc:GetRace())
		and not c:IsLevel(rc:GetLevel())
end
-- 检索过滤函数：判断卡组中的卡c能否加入手卡，且与被破坏的怪兽组g中至少1张卡满足同属性·同种族·不同等级条件。
function s.thfilter(c,g)
	return g:IsExists(s.ckfilter,1,nil,c) and c:IsAbleToHand()
end
-- 过滤函数：筛选原本是怪兽卡且拥有等级（等级大于0）的卡。
function s.desfilter(c)
	return c:IsType(TYPE_MONSTER) and c:GetLevel()>0
end
-- ②效果处理函数：破坏装备在自身上的所有卡，若有有等级的怪兽卡被破坏且卡组存在符合条件的对象，可选将1只加入手卡。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToChain() and c:IsFaceup() then
		-- 重新获取双方魔陷区中所有装备在自身上的卡。
		local g=Duel.GetMatchingGroup(s.deqfilter,tp,LOCATION_SZONE,LOCATION_SZONE,nil,c)
		-- 破坏这些装备卡，并判断是否至少成功破坏了1张。
		if Duel.Destroy(g,REASON_EFFECT)~=0 then
			-- 从实际被破坏的卡片组中筛选出拥有等级的怪兽卡。
			local og=Duel.GetOperatedGroup():Filter(s.desfilter,nil)
			-- 检查自己卡组是否存在可检索且满足同属性·同种族·不同等级条件的怪兽。
			if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil,og)
				-- 询问玩家是否发动后续的检索加入手卡处理。
				and Duel.SelectYesNo(tp,aux.Stringid(id,2)) then
				-- 插入效果中断，使之后卡组检索加入手卡视为与破坏不同时处理。
				Duel.BreakEffect()
				-- 向玩家发送选择要加入手卡的卡的提示。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
				-- 从自己卡组选择1张满足条件的怪兽卡。
				local sg=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil,og)
				if sg:GetCount()>0 then
					-- 将所选怪兽加入手卡。
					Duel.SendtoHand(sg,nil,REASON_EFFECT)
					-- 向对方玩家公开展示加入手卡的怪兽。
					Duel.ConfirmCards(1-tp,sg)
				end
			end
		end
	end
end
