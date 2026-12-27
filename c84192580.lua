--マルチャミー・プルリア
-- 效果：
-- 这张卡的效果发动的回合，自己只能有1次把这张卡以外的「欢聚友伴」怪兽的效果发动。
-- ①：自己·对方回合，自己场上没有卡存在的场合，把这张卡从手卡丢弃才能发动。这个回合中，以下效果适用。
-- ●每次对方从手卡把怪兽召唤·特殊召唤，自己抽1张。
-- ●结束阶段，自己手卡比对方场上的卡数量＋6张要多的场合，那个相差数量的自己手卡随机回到卡组。
local s,id,o=GetID()
-- 初始化「欢聚友伴·抖抖海月水母」的效果：先调用 aux.EnableMulcharmyGlobalCheck() 启用「欢聚友伴」（0x1b2）发动次数全局监听（静态诊断 YGO259 为误报，字段判定封装在该辅助函数中），再注册手卡诱发即时效果。
function s.initial_effect(c)
	-- 启用「欢聚友伴」系列全局检查，用于统计并记录本回合「欢聚友伴」（0x1b2）怪兽效果的发动次数，从而落实「这张卡的效果发动的回合，自己只能有1次把这张卡以外的『欢聚友伴』怪兽的效果发动」的限制。
	aux.EnableMulcharmyGlobalCheck()
	-- ①：自己·对方回合，自己场上没有卡存在的场合，把这张卡从手卡丢弃才能发动。这个回合中，以下效果适用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"抽卡"
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.drcon)
	e1:SetCost(s.drcost)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)
end
-- 发动条件函数：确认自己场上没有卡，且本回合已发动的「欢聚友伴」怪兽效果次数不超过1次。
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己场上卡片数为0，且全局标识 84192580 的计数<=1（含本卡在内最多发动2次，即本卡以外只能再发动1次）。
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)==0 and Duel.GetFlagEffect(tp,84192580)<=1
end
-- 发动代价函数：检查本卡是否可丢弃，并将本卡从手卡丢弃至墓地。
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 作为发动代价将自身从手卡丢弃送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- 效果处理函数：为发动者注册本回合内适用的召唤·特召抽卡监听（区分连锁处理内外）及结束阶段手卡回卡组效果。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ●每次对方从手卡把怪兽召唤·特殊召唤，自己抽1张。（非连锁处理中直接触发抽卡的监听部分）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.drcon1)
	e1:SetOperation(s.drop1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 注册在非连锁处理中对方从手卡特殊召唤成功时触发抽卡的持续效果。
	Duel.RegisterEffect(e1,tp)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	-- 克隆注册在非连锁处理中对方从手卡通常召唤成功时触发抽卡的持续效果。
	Duel.RegisterEffect(e2,tp)
	-- ●每次对方从手卡把怪兽召唤·特殊召唤，自己抽1张。（连锁处理中先记录次数的监听部分）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetCondition(s.regcon)
	e3:SetOperation(s.regop)
	e3:SetReset(RESET_PHASE+PHASE_END)
	-- 注册在连锁处理中对方从手卡特殊召唤成功时累计 Flag 计数的持续效果。
	Duel.RegisterEffect(e3,tp)
	local e4=e3:Clone()
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	-- 克隆注册在连锁处理中对方从手卡通常召唤成功时累计 Flag 计数的持续效果。
	Duel.RegisterEffect(e4,tp)
	-- ●每次对方从手卡把怪兽召唤·特殊召唤，自己抽1张。（连锁处理结束后统一结算抽卡的部分）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e5:SetCode(EVENT_CHAIN_SOLVED)
	e5:SetCondition(s.drcon2)
	e5:SetOperation(s.drop2)
	e5:SetReset(RESET_PHASE+PHASE_END)
	-- 注册在连锁处理结束时根据累计 Flag 次数统一抽卡的持续效果。
	Duel.RegisterEffect(e5,tp)
	-- ●结束阶段，自己手卡比对方场上的卡数量＋6张要多的场合，那个相差数量的自己手卡随机回到卡组。
	local e6=Effect.CreateEffect(e:GetHandler())
	e6:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e6:SetCode(EVENT_PHASE+PHASE_END)
	e6:SetCountLimit(1)
	e6:SetCondition(s.tdcon)
	e6:SetOperation(s.tdop)
	e6:SetReset(RESET_PHASE+PHASE_END)
	-- 注册在结束阶段检查并执行超额手卡随机回卡组的持续效果。
	Duel.RegisterEffect(e6,tp)
end
-- 筛选由指定玩家从手卡召唤或特殊召唤成功的怪兽。
function s.filter(c,sp)
	return c:IsSummonPlayer(sp) and c:IsSummonLocation(LOCATION_HAND)
end
-- 非连锁抽卡条件函数：对方从手卡召唤·特殊召唤了怪兽，且当前不处于连锁处理中。
function s.drcon1(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.filter,1,nil,1-tp)
		-- 确认当前不在连锁处理过程中。
		and not Duel.IsChainSolving()
end
-- 非连锁抽卡处理函数：自己抽1张卡。
function s.drop1(e,tp,eg,ep,ev,re,r,rp)
	-- 让发动者以效果原因抽1张卡。
	Duel.Draw(tp,1,REASON_EFFECT)
end
-- 连锁中计数条件函数：对方从手卡召唤·特殊召唤了怪兽，且当前处于连锁处理中。
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.filter,1,nil,1-tp)
		-- 确认当前正处于连锁处理过程中。
		and Duel.IsChainSolving()
end
-- 连锁中计数处理函数：在当前连锁内叠加1次待抽卡标记。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 为自己注册1个在本次连锁结束时重置的 Flag 计数（id+o）。
	Duel.RegisterFlagEffect(tp,id+o,RESET_CHAIN,0,1)
end
-- 连锁后结算抽卡条件函数：存在尚未结算的累计抽卡 Flag 计数。
function s.drcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己身上的 Flag 计数（id+o）是否大于0。
	return Duel.GetFlagEffect(tp,id+o)>0
end
-- 连锁后结算抽卡处理函数：读取累计次数并清零 Flag 后，一次性抽相应数量的卡。
function s.drop2(e,tp,eg,ep,ev,re,r,rp)
	-- 读取当前累计的待抽卡数量 n。
	local n=Duel.GetFlagEffect(tp,id+o)
	-- 重置并清除 id+o 标识计数，避免重复触发。
	Duel.ResetFlagEffect(tp,id+o)
	-- 让发动者以效果原因一次性抽取 n 张卡。
	Duel.Draw(tp,n,REASON_EFFECT)
end
-- 结束阶段回卡组条件函数：确认效果拥有者的手卡数是否大于对方场上卡数＋6。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 比较自己手卡数量与对方场上卡片数量＋6。
	return Duel.GetFieldGroupCount(e:GetOwnerPlayer(),LOCATION_HAND,0)>Duel.GetFieldGroupCount(e:GetOwnerPlayer(),0,LOCATION_ONFIELD)+6
end
-- 结束阶段回卡组处理函数：计算超额手卡数量，从自己手卡随机选取对应数量并洗回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果拥有者当前的全部手卡。
	local g=Duel.GetFieldGroup(e:GetOwnerPlayer(),LOCATION_HAND,0)
	-- 计算自己手卡数减去（对方场上卡数＋6）得到的应回卡组数量 d。
	local d=Duel.GetFieldGroupCount(e:GetOwnerPlayer(),LOCATION_HAND,0)-(Duel.GetFieldGroupCount(e:GetOwnerPlayer(),0,LOCATION_ONFIELD)+6)
	local sg=g:RandomSelect(e:GetOwnerPlayer(),d)
	-- 将随机选出的 d 张手卡返回持有者卡组并洗牌。
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
