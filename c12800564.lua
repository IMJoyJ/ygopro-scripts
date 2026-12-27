--真竜魔王マスターP
-- 效果：
-- 这张卡通常召唤的场合，必须把自己场上3只怪兽解放作召唤，可以作为怪兽的代替而把自己场上的永续魔法·永续陷阱卡解放。这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡是已上级召唤的场合，对方把手卡·场上的怪兽的效果发动时才能发动。那个发动无效并破坏。
-- ②：上级召唤的这张卡被战斗或者对方的效果破坏的场合才能发动。下次的对方主要阶段跳过。
local s,id,o=GetID()
-- 初始化卡片效果：注册替代祭品效果 e0、限制上级召唤手续 e1、禁止里侧放置 e2、①怪兽效果发动无效并破坏 e3、②被破坏时跳过下次对方主要阶段 e4。
function s.initial_effect(c)
	-- 这张卡通常召唤的场合，必须把自己场上3只怪兽解放作召唤，可以作为怪兽的代替而把自己场上的永续魔法·永续陷阱卡解放。
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(EFFECT_ADD_EXTRA_TRIBUTE)
	e0:SetTargetRange(LOCATION_SZONE,0)
	-- 设置 e0 的目标过滤条件：自己魔陷区中具有 TYPE_CONTINUOUS（永续魔法·永续陷阱）类型的卡可作为额外祭品。
	e0:SetTarget(aux.TargetBoolFunction(Card.IsType,TYPE_CONTINUOUS))
	e0:SetValue(POS_FACEUP_ATTACK)
	c:RegisterEffect(e0)
	-- 这张卡通常召唤的场合，必须把自己场上3只怪兽解放作召唤。注册 EFFECT_LIMIT_SUMMON_PROC 限定上级召唤手续。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_LIMIT_SUMMON_PROC)
	e1:SetCondition(s.ttcon)
	e1:SetOperation(s.ttop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	-- 通过 EFFECT_LIMIT_SET_PROC 与返回 false 的 setcon 禁止这张卡通常放置（里侧覆盖）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_LIMIT_SET_PROC)
	e2:SetCondition(s.setcon)
	c:RegisterEffect(e2)
	-- ①：这张卡是已上级召唤的场合，对方把手卡·场上的怪兽的效果发动时才能发动。那个发动无效并破坏。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))
	e3:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCode(EVENT_CHAINING)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e3:SetCountLimit(1,id)
	e3:SetCondition(s.negcon)
	e3:SetTarget(s.negtg)
	e3:SetOperation(s.negop)
	c:RegisterEffect(e3)
	-- ②：上级召唤的这张卡被战斗或者对方的效果破坏的场合才能发动。下次的对方主要阶段跳过。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetProperty(EFFECT_FLAG_DELAY)
	e4:SetCode(EVENT_DESTROYED)
	e4:SetCountLimit(1,id+o)
	e4:SetCondition(s.tpcon)
	e4:SetOperation(s.tpop)
	c:RegisterEffect(e4)
end
-- 辅助过滤函数（本脚本未调用）：检查卡片是否为永续卡且可为召唤而解放（REASON_SUMMON）。
function s.otfilter(c)
	return c:IsType(TYPE_CONTINUOUS) and c:IsReleasable(REASON_SUMMON)
end
-- 限制召唤手续条件函数：当 c 为 nil 时返回 true（引擎查询规则）；否则检查最少需要祭品数 minc<=3 且场上存在3只可用祭品（含 e0 添加的永续魔陷）。
function s.ttcon(e,c,minc)
	if c==nil then return true end
	-- 检查最小解放需求 minc<=3 且 Duel.CheckTribute(c,3) 满足。
	return minc<=3 and Duel.CheckTribute(c,3)
end
-- 限制召唤手续操作函数：让玩家选择3只祭品，设为本卡的召唤素材并解放。
function s.ttop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 让控制者 tp 为通常召唤本卡 c 选择恰好3只祭品。
	local g=Duel.SelectTribute(tp,c,3,3)
	c:SetMaterial(g)
	-- 将选出的祭品卡片组 g 以 REASON_SUMMON+REASON_MATERIAL 原因解放。
	Duel.Release(g,REASON_SUMMON+REASON_MATERIAL)
end
-- 限制盖放条件函数：查询阶段（c 为 nil）返回 true，实际尝试里侧放置时返回 false（禁止通常覆盖）。
function s.setcon(e,c,minc)
	if not c then return true end
	return false
end
-- ①效果发动条件函数：确认连锁发动位置在手卡或场上、发动玩家为对方、发动的是怪兽效果、本卡为已上级召唤状态，并检查连锁是否可无效。
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁 ev 的发动位置（CHAININFO_TRIGGERING_LOCATION）。
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	return ep~=tp and (LOCATION_HAND+LOCATION_ONFIELD)&loc~=0
		-- 【真实脚本缺陷·YGO347】此处使用 Duel.IsChainDisablable(ev) 检查连锁“效果”能否被无效（对应 EFFECT_CANNOT_DISEFFECT），但结算函数 s.negop 第81行执行的是 Duel.NegateActivation(ev)（无效“发动”，对应 EFFECT_CANNOT_INACTIVATE）。两者检测的免疫旗标不一致：遇到“发动不能被无效但效果可被无效”的卡时会误许发动且无效失败，遇到“效果不能被无效但发动可被无效”的卡时则会误禁发动；应改用 Duel.IsChainNegatable(ev)。
		and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainDisablable(ev)
		and e:GetHandler():IsSummonType(SUMMON_TYPE_ADVANCE)
end
-- ①效果的对象/信息处理函数：无发动条件限制，设置 CATEGORY_NEGATE 操作信息；若对方怪兽与该连锁相关联且可破坏，同时设置 CATEGORY_DESTROY 操作信息。
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置本次连锁的操作信息：CATEGORY_NEGATE，对象为 eg，数量1。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若对方发动效果的卡可被破坏且与原效果 re 保持联系，追加设置 CATEGORY_DESTROY 操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- ①效果结算函数：无效连锁 ev 的发动，若成功且原卡仍与连锁 ev 保持联系，则将其破坏。
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 执行 Duel.NegateActivation(ev) 无效对方的发动，并检查效果源卡是否仍与连锁 ev 保持联系。
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToChain(ev) then
		-- 以效果破坏原因（REASON_EFFECT）破坏卡片组 eg。
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
-- ②效果发动条件函数：本卡须是从自己怪兽区表侧被战斗破坏、或被对方的效果破坏（REASON_EFFECT 且原因玩家为 1-tp、前控制者为 tp），且本卡是已上级召唤的怪兽。
function s.tpcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return (c:IsReason(REASON_BATTLE) or (c:IsReason(REASON_EFFECT) and c:GetReasonPlayer()==1-tp and c:IsPreviousControler(tp)))
		and c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_ADVANCE)
end

-- 跳过阶段效果的持续条件函数：仅在当前回合数不等于注册时记录的回合数（e:GetLabel()）时生效，用于延迟到下一回合。
function s.turncon(e)
	-- 判定当前回合数（Duel.GetTurnCount()）是否与效果标签记录的回合数不同。
	return Duel.GetTurnCount()~=e:GetLabel()
end

-- 辅助函数 schedule_skip：在玩家 tp 侧注册一个针对对方（SetTargetRange(0,1)）的跳过主要阶段效果（EFFECT_SKIP_M1 或 EFFECT_SKIP_M2），并根据 next_turn 决定立即跳过还是从下一回合起跳过。
function s.schedule_skip(c,tp,code,next_turn)
	local phase=PHASE_MAIN1
	if code==EFFECT_SKIP_M2 then
		phase=PHASE_MAIN2
	end
	-- 下次的对方主要阶段跳过。注册针对对方玩家的跳过阶段效果；若在自己回合或对方主要阶段2及之后发动，则跳过对方下次主要阶段1。
	local e=Effect.CreateEffect(c)
	e:SetType(EFFECT_TYPE_FIELD)
	e:SetCode(code)
	e:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e:SetTargetRange(0,1)
	if next_turn then
		-- 将当前回合数写入效果标签，配合 turncon 确保在下一回合才生效。
		e:SetLabel(Duel.GetTurnCount())
		e:SetCondition(s.turncon)
		e:SetReset(RESET_PHASE+PHASE_END+RESET_OPPO_TURN,2)
	else
		e:SetReset(RESET_PHASE+phase+RESET_OPPO_TURN,1)
	end
	-- 以 tp 的身份将跳过阶段效果 e 注册到场上。
	Duel.RegisterEffect(e,tp)
	return e
end

-- ②效果结算函数：根据当前回合归属与阶段（自己回合 / 对方战斗阶段 / 对方主要阶段1 / 对方主要阶段2及之后 / 对方抽卡及准备阶段）决定具体跳过的对方主要阶段。
function s.tpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local op=1-tp
	-- 获取当前决斗所处的阶段（Duel.GetCurrentPhase()）。
	local ph=Duel.GetCurrentPhase()
	-- 获取当前的回合玩家（Duel.GetTurnPlayer()）。
	local turn_player=Duel.GetTurnPlayer()

	if turn_player==tp then
		s.schedule_skip(c,tp,EFFECT_SKIP_M1,true)
		return
	end

	-- 检查当前是否处于战斗阶段。
	if Duel.IsBattlePhase() then
		s.schedule_skip(c,tp,EFFECT_SKIP_M2,false)
		return
	end

	if ph==PHASE_MAIN1 then
		local skip_m1=s.schedule_skip(c,tp,EFFECT_SKIP_M1,true)

		-- 若在对方主要阶段1发动，先预约跳过下次主要阶段1，并注册一个在战斗阶段触发的连续效果：若对方进入战斗阶段，则取消主要阶段1跳过并改为跳过本回合主要阶段2；若在对方主要阶段2及之后则跳过下次主要阶段1；若在抽卡/准备阶段则跳过本回合主要阶段1。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e2:SetCode(EVENT_PHASE+PHASE_BATTLE)
		e2:SetCountLimit(1)
		e2:SetLabelObject(skip_m1)
		e2:SetOperation(function(ee,tp2,eg2,ep2,ev2,re2,rp2)
			ee:GetLabelObject():Reset()
			s.schedule_skip(c,tp,EFFECT_SKIP_M2,false)
			ee:Reset()
		end)
		e2:SetReset(RESET_PHASE+PHASE_END,1)
		-- 将战斗阶段切换监测效果 e2 注册到对方 op 的场上。
		Duel.RegisterEffect(e2,op)
		return
	end
	if ph>=PHASE_MAIN2 then
		s.schedule_skip(c,tp,EFFECT_SKIP_M1,true)
		return
	end
	if ph<PHASE_MAIN1 then
		s.schedule_skip(c,tp,EFFECT_SKIP_M1,false)
		return
	end
	assert(false)
end
