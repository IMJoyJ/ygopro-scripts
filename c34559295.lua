--アイアンドロー
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上的怪兽只有机械族效果怪兽2只的场合才能发动。自己从卡组抽2张。这张卡的发动后，直到回合结束时自己只能有1次把怪兽特殊召唤。
function c34559295.initial_effect(c)
	-- 启用全局特殊召唤次数计数标记 GLOBALFLAG_SPSUMMON_COUNT，供本卡限制回合内剩余特殊召唤次数使用
	Duel.EnableGlobalFlag(GLOBALFLAG_SPSUMMON_COUNT)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上的怪兽只有机械族效果怪兽2只的场合才能发动。自己从卡组抽2张。这张卡的发动后，直到回合结束时自己只能有1次把怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	-- 【真实脚本缺陷 YGO263】卡文明文「这个卡名的卡在1回合只能发动1张。」（卡片发动次数限制），但此处 SetCountLimit(1,34559295) 缺少 +EFFECT_COUNT_CODE_OATH。错误原因：缺少 OATH 标记时引擎按普通效果使用次数计次；实际影响：若本卡的发动被《神之宣告》等效果无效，仍会被错误计次导致本回合无法发动第2张；正确写法应为 e1:SetCountLimit(1,34559295+EFFECT_COUNT_CODE_OATH)。
	e1:SetCountLimit(1,34559295)
	e1:SetCondition(c34559295.condition)
	e1:SetTarget(c34559295.target)
	e1:SetOperation(c34559295.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：判定怪兽 c 是否表侧表示、属于效果怪兽且种族为机械族
function c34559295.filter(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT) and c:IsRace(RACE_MACHINE)
end
-- ①效果的发动条件：检查自己怪兽区恰好有2只怪兽，且全部满足机械族·表侧表示·效果怪兽的条件
function c34559295.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区内的所有怪兽卡片组
	local g=Duel.GetMatchingGroup(nil,tp,LOCATION_MZONE,0,nil)
	return g:GetCount()==2 and g:FilterCount(c34559295.filter,nil)==2
end
-- ①效果的发动合法性检查与操作信息设置：确认自己能抽2张卡，设置对象玩家、抽卡数参数及 OperationInfo
function c34559295.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己是否可以从卡组抽2张卡（卡组不足2张或受不能抽卡影响时不可发动）
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 将本次连锁的对象玩家设置为发动者 tp
	Duel.SetTargetPlayer(tp)
	-- 将本次连锁的对象参数设置为 2（抽卡张数）
	Duel.SetTargetParam(2)
	-- 声明本次连锁将执行抽卡操作（CATEGORY_DRAW），目标玩家 tp，参数 2
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- ①效果的处理函数：让玩家抽2张卡，并在属于卡的发动（非单纯复制效果）时为自己施加本回合剩余特殊召唤次数最多1次的限制
function c34559295.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中读取对象玩家 p 与对象参数 d
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 让玩家 p 因效果（REASON_EFFECT）从卡组抽 d（2）张卡
	Duel.Draw(p,d,REASON_EFFECT)
	if not e:IsHasType(EFFECT_TYPE_ACTIVATE) then return end
	-- 这张卡的发动后，直到回合结束时自己只能有1次把怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_COUNT_LIMIT)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetValue(1)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 为自己玩家注册上述持续至回合结束时的特殊召唤次数限制效果 e1
	Duel.RegisterEffect(e1,tp)
end
