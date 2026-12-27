--大進化薬
-- 效果：
-- 把自己场上1只恐龙族怪兽解放才能把这张卡发动。这张卡发动后继续留在场上，用对方回合计算的第3回合的对方结束阶段破坏。
-- ①：只要这张卡在魔法与陷阱区域存在，自己在5星以上的恐龙族怪兽召唤的场合需要的解放可以不用。
function c84808313.initial_effect(c)
	-- 把自己场上1只恐龙族怪兽解放才能把这张卡发动。这张卡发动后继续留在场上，用对方回合计算的第3回合的对方结束阶段破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCost(c84808313.cost)
	e1:SetTarget(c84808313.target)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在魔法与陷阱区域存在，自己在5星以上的恐龙族怪兽召唤的场合需要的解放可以不用。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84808313,0))  --"使用「大进化药」的效果不用解放召唤"
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_SUMMON_PROC)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTargetRange(LOCATION_HAND,0)
	e2:SetCondition(c84808313.ntcon)
	e2:SetTarget(c84808313.nttg)
	c:RegisterEffect(e2)
	-- 赋予这张卡发动后留在场上的效果（EFFECT_REMAIN_FIELD）。【脚本缺陷/YGO368】：e3 缺少 EFFECT_FLAG_CANNOT_DISABLE 标志，导致此卡被无效化时会被引擎错误自动送去墓地，详见第23行注释。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	-- 设置留场效果代码 EFFECT_REMAIN_FIELD。【脚本缺陷/YGO368】：e3 未设置 e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)；经查 ocgcore/processor.cpp 第4276行，引擎在魔法卡发动时通过 phandler->is_affected_by_effect(EFFECT_REMAIN_FIELD) 判断是否免置 STATUS_LEAVE_CONFIRMED，若此卡被无效化，该判断返回 false，导致本应留在场上的卡被引擎错误自动送墓。正确写法应补充 e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
	e3:SetCode(EFFECT_REMAIN_FIELD)
	c:RegisterEffect(e3)
end
-- 发动代价函数：检查自己场上是否存在可解放的恐龙族怪兽，让玩家选择1只解放。
function c84808313.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：确认自己场上是否存在至少1只可解放的恐龙族怪兽。
	if chk==0 then return Duel.CheckReleaseGroup(tp,Card.IsRace,1,nil,RACE_DINOSAUR) end
	-- 让发动玩家从自己场上选择1只恐龙族怪兽用于解放。
	local g=Duel.SelectReleaseGroup(tp,Card.IsRace,1,1,nil,RACE_DINOSAUR)
	-- 将选中的恐龙族怪兽以代价原因（REASON_COST）解放。
	Duel.Release(g,REASON_COST)
end
-- 发动时的目标与计数器初始化函数：将回合计数器清零，并在自己卡上注册一个每到对方结束阶段递增计数、计满3次时规则破坏自身的永续不入连锁效果。
function c84808313.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local c=e:GetHandler()
	c:SetTurnCounter(0)
	-- 这张卡发动后继续留在场上，用对方回合计算的第3回合的对方结束阶段破坏。（注册不可被无效的回合结束时点连续效果用于计数与第3回合自毁）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EVENT_PHASE+PHASE_END)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_SZONE)
	e1:SetCondition(c84808313.descon)
	e1:SetOperation(c84808313.desop)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e1)
end
-- 自毁计数效果的触发条件：仅在当前回合玩家为对方（~=tp）时满足。
function c84808313.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方玩家。
	return Duel.GetTurnPlayer()~=tp
end
-- 自毁计数效果的处理函数：读取并递增这张卡的回合计数器，达到3时以规则原因（REASON_RULE）破坏这张卡。
function c84808313.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ct=c:GetTurnCounter()
	ct=ct+1
	c:SetTurnCounter(ct)
	if ct==3 then
		-- 计满3个对方回合的结束阶段时，以规则原因（无视破坏抗性）破坏这张卡。
		Duel.Destroy(c,REASON_RULE)
	end
end
-- 无需解放召唤效果的条件函数：在枚举可选对象时返回 true，实际判定时要求自身作为魔法卡存在、无需额外最小解放数且怪兽区有空位。
function c84808313.ntcon(e,c,minc)
	if c==nil then return true end
	return e:GetHandler():GetType()==TYPE_SPELL
		-- 检查该次召唤是否允许0解放（minc==0）且怪兽控制者场上仍有可用怪兽格。
		and minc==0 and Duel.GetLocationCount(c:GetControler(),LOCATION_MZONE)>0
end
-- 无需解放召唤效果的目标过滤函数：仅适用于等级5以上且种族为恐龙族的怪兽。
function c84808313.nttg(e,c)
	return c:IsLevelAbove(5) and c:IsRace(RACE_DINOSAUR)
end
