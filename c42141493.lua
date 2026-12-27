--マルチャミー・フワロス
-- 效果：
-- 这张卡的效果发动的回合，自己只能有1次把这张卡以外的「欢聚友伴」怪兽的效果发动。
-- ①：自己·对方回合，自己场上没有卡存在的场合，把这张卡从手卡丢弃才能发动。这个回合中，以下效果适用。
-- ●每次对方从卡组·额外卡组把怪兽特殊召唤，自己抽1张。
-- ●结束阶段，自己手卡比对方场上的卡数量＋6张要多的场合，那个相差数量的自己手卡随机回到卡组。
local s,id,o=GetID()
-- 初始化卡片效果：启用「欢聚友伴」系列全局发动次数检查，并注册手卡诱发即时效果。（静态分析 YGO259 提示缺少字段 0x1b2 属误报/合法惯用法：本卡通过 aux.EnableMulcharmyGlobalCheck() 与共享标记 84192580 委托跟踪「欢聚友伴」系列发动次数，无需直接出现 0x1b2。）
function s.initial_effect(c)
	-- 启用「欢聚友伴」怪兽效果发动次数的全局跟踪检查
	aux.EnableMulcharmyGlobalCheck()
	-- ①：自己·对方回合，自己场上没有卡存在的场合，把这张卡从手卡丢弃才能发动。这个回合中，以下效果适用。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"抽卡&手卡回卡组"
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
-- ①效果的发动条件：自己场上没有卡存在，且本回合已发动过的「欢聚友伴」怪兽效果次数满足限制（不超过1次）
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己场上卡数量为 0 且共享 flag 84192580 计数 <= 1
	return Duel.GetFieldGroupCount(tp,LOCATION_ONFIELD,0)==0 and Duel.GetFlagEffect(tp,84192580)<=1
end
-- ①效果的发动代价：确认自身可以从手卡丢弃，并将自身丢弃送去墓地
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsDiscardable() end
	-- 以丢弃代价的方式将自身从手卡送去墓地
	Duel.SendtoGrave(e:GetHandler(),REASON_COST+REASON_DISCARD)
end
-- ①效果的处理函数：在本回合中注册4个不入连锁的持续效果，分别处理连锁外特召抽卡、连锁中特召计数、连锁结束补抽以及结束阶段手卡回卡组
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- ●每次对方从卡组·额外卡组把怪兽特殊召唤，自己抽1张。（处理不在连锁中发生的特殊召唤）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(s.drcon1)
	e1:SetOperation(s.drop1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册连锁外特殊召唤即时抽卡效果 e1
	Duel.RegisterEffect(e1,tp)
	-- ●每次对方从卡组·额外卡组把怪兽特殊召唤，自己抽1张。（在连锁处理中发生的特殊召唤先记录次数）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(s.regcon)
	e2:SetOperation(s.regop)
	e2:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册连锁中特殊召唤计数效果 e2
	Duel.RegisterEffect(e2,tp)
	-- ●每次对方从卡组·额外卡组把怪兽特殊召唤，自己抽1张。（待当前连锁处理结束时统一按记录次数补抽）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_FIELD)
	e3:SetCode(EVENT_CHAIN_SOLVED)
	e3:SetCondition(s.drcon2)
	e3:SetOperation(s.drop2)
	e3:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册连锁结束补抽效果 e3
	Duel.RegisterEffect(e3,tp)
	-- ●结束阶段，自己手卡比对方场上的卡数量＋6张要多的场合，那个相差数量的自己手卡随机回到卡组。
	local e4=Effect.CreateEffect(e:GetHandler())
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetCountLimit(1)
	e4:SetCondition(s.tdcon)
	e4:SetOperation(s.tdop)
	e4:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册结束阶段手卡回卡组效果 e4
	Duel.RegisterEffect(e4,tp)
end
-- 过滤函数：判定卡 c 是否由指定玩家 sp 从卡组或额外卡组特殊召唤且原本类型是怪兽
function s.filter(c,sp)
	return c:IsSummonPlayer(sp) and c:IsSummonLocation(LOCATION_DECK+LOCATION_EXTRA)
		and c:GetOriginalType()&TYPE_MONSTER~=0
end
-- 连锁外抽卡效果 e1 的条件：对方从卡组·额外卡组特召了怪兽且当前不在连锁处理中
function s.drcon1(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.filter,1,nil,1-tp)
		-- 确认当前并非处于连锁处理过程中（not Duel.IsChainSolving()）
		and not Duel.IsChainSolving()
end
-- 连锁外抽卡效果 e1 的处理：自己从卡组抽1张
function s.drop1(e,tp,eg,ep,ev,re,r,rp)
	-- 自己因效果从卡组抽1张卡
	Duel.Draw(tp,1,REASON_EFFECT)
end
-- 连锁中计数效果 e2 的条件：对方从卡组·额外卡组特召了怪兽且当前正处于连锁处理中
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(s.filter,1,nil,1-tp)
		-- 确认当前正处于连锁处理过程中（Duel.IsChainSolving()）
		and Duel.IsChainSolving()
end
-- 连锁中计数效果 e2 的处理：为自己注册1次持续至本连锁结束的标识效果以累计特召次数
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家 tp 注册代码为 id+o 的标识效果（RESET_CHAIN），用于记录本次连锁中发生的特召次数
	Duel.RegisterFlagEffect(tp,id+o,RESET_CHAIN,0,1)
end
-- 连锁结束补抽效果 e3 的条件：检查自己身上是否存在累计的 id+o 标识计数
function s.drcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 确认代码 id+o 的标识效果计数大于 0
	return Duel.GetFlagEffect(tp,id+o)>0
end
-- 连锁结束补抽效果 e3 的处理：读取并清空累计计数，然后一次性抽对应数量的卡
function s.drop2(e,tp,eg,ep,ev,re,r,rp)
	-- 读取当前累计的 id+o 标识效果数量 n
	local n=Duel.GetFlagEffect(tp,id+o)
	-- 重置并清空玩家 tp 的 id+o 标识效果计数
	Duel.ResetFlagEffect(tp,id+o)
	-- 自己因效果从卡组抽 n 张卡
	Duel.Draw(tp,n,REASON_EFFECT)
end
-- 结束阶段回卡组效果 e4 的条件：自己的手卡数量大于对方场上的卡数量＋6
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 比较效果拥有者（e:GetOwnerPlayer()）的手卡数是否严格大于对方场上卡数＋6
	return Duel.GetFieldGroupCount(e:GetOwnerPlayer(),LOCATION_HAND,0)>Duel.GetFieldGroupCount(e:GetOwnerPlayer(),0,LOCATION_ONFIELD)+6
end
-- 结束阶段回卡组效果 e4 的处理：计算相差的手卡数量，随机选择对应数量的自己手卡洗回卡组
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果拥有者的所有手卡卡片组
	local g=Duel.GetFieldGroup(e:GetOwnerPlayer(),LOCATION_HAND,0)
	-- 计算需要返回卡组的手卡差值 d = 自己手卡数 - (对方场上卡数 + 6)
	local d=Duel.GetFieldGroupCount(e:GetOwnerPlayer(),LOCATION_HAND,0)-(Duel.GetFieldGroupCount(e:GetOwnerPlayer(),0,LOCATION_ONFIELD)+6)
	local sg=g:RandomSelect(e:GetOwnerPlayer(),d)
	-- 将随机选出的 d 张手卡以效果原因洗回原持有者的卡组（SEQ_DECKSHUFFLE）
	Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
