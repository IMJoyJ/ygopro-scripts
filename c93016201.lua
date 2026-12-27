--王宮の弾圧
-- 效果：
-- 可以支付800基本分，怪兽的特殊召唤以及包含怪兽的特殊召唤的效果无效并破坏。这个效果对方玩家也能使用。
local s,id,o=GetID()
-- 初始化卡片效果：注册永续陷阱通用发动效果（e1）、翻开发动时无效特殊召唤（e2）、双方均可使用的表侧无效特殊召唤（e3）以及双方均可使用的无效含特殊召唤的效果（e4）
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 可以支付800基本分，怪兽的特殊召唤无效并破坏。（翻开发动时适用；脚本缺陷YGO316/YGO402：e2完全省略了SetCategory，应在注册前补充CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))  --"无效特殊召唤"
	e2:SetType(EFFECT_TYPE_ACTIVATE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_SPSUMMON)
	e2:SetCondition(s.con2)
	e2:SetCost(s.cost2)
	e2:SetTarget(s.target2)
	e2:SetOperation(s.activate2)
	c:RegisterEffect(e2)
	-- 可以支付800基本分，怪兽的特殊召唤无效并破坏。这个效果对方玩家也能使用。（脚本缺陷：e3复用s.target2/s.activate2但同样省略了SetCategory，应补充CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))  --"无效特殊召唤"
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_BOTH_SIDE)
	e3:SetCode(EVENT_SPSUMMON)
	e3:SetCondition(s.con2)
	e3:SetCost(s.cost2)
	e3:SetTarget(s.target2)
	e3:SetOperation(s.activate2)
	c:RegisterEffect(e3)
	-- 可以支付800基本分，包含怪兽的特殊召唤的效果无效并破坏。这个效果对方玩家也能使用。（脚本缺陷YGO316/YGO402：e4完全省略了SetCategory，应在注册前补充CATEGORY_DISABLE+CATEGORY_DESTROY）
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,0))  --"无效特殊召唤"
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetRange(LOCATION_SZONE)
	e4:SetProperty(EFFECT_FLAG_BOTH_SIDE)
	e4:SetCode(EVENT_CHAINING)
	e4:SetCondition(s.condition3)
	e4:SetCost(s.cost3)
	e4:SetTarget(s.target3)
	e4:SetOperation(s.activate3)
	c:RegisterEffect(e4)
end
-- e2/e3的发动条件函数：检查当前是否处于可无效召唤/特殊召唤的时点
function s.con2(e,tp,eg,ep,ev,re,r,rp)
	-- 调用aux.NegateSummonCondition()确认当前没有正在处理的连锁（即属于不入连锁的特殊召唤之际）
	return aux.NegateSummonCondition()
end
-- e2/e3的发动代价函数：检查并让发动玩家支付800基本分
function s.cost2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否能支付800点基本分
	if chk==0 then return Duel.CheckLPCost(tp,800) end
	-- 让发动玩家支付800点基本分作为发动代价
	Duel.PayLPCost(tp,800)
end
-- e2/e3的目标函数：声明无效特殊召唤与破坏的操作信息
function s.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明当前连锁将无效eg中的特殊召唤（脚本缺陷/YGO316：target2在顶层无条件声明了CATEGORY_DISABLE_SUMMON，但e2及复用该函数的e3均未调用SetCategory，导致其他卡检测re:IsHasCategory(CATEGORY_DISABLE_SUMMON)时漏判，应补SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,eg:GetCount(),0,0)
	-- 声明当前连锁将破坏eg中被无效特殊召唤的怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,eg:GetCount(),0,0)
end
-- e2/e3的处理函数：无效特殊召唤并破坏对应怪兽
function s.activate2(e,tp,eg,ep,ev,re,r,rp)
	-- 使eg中正在进行的特殊召唤无效
	Duel.NegateSummon(eg)
	-- 将特殊召唤被无效的怪兽以效果原因破坏（脚本缺陷/YGO402：e2及e3均未设置SetCategory，缺少CATEGORY_DESTROY，导致依赖IsHasCategory(CATEGORY_DESTROY)的效果判定失效，应补充SetCategory(CATEGORY_DISABLE_SUMMON+CATEGORY_DESTROY)）
	Duel.Destroy(eg,REASON_EFFECT)
end
-- e4的发动条件函数：检查连锁中的效果是否包含特殊召唤分类且可被无效
function s.condition3(e,tp,eg,ep,ev,re,r,rp)
	-- 判定发动的连锁效果re含有CATEGORY_SPECIAL_SUMMON分类且该连锁ev可被无效
	return re:IsHasCategory(CATEGORY_SPECIAL_SUMMON) and Duel.IsChainDisablable(ev)
end
-- e4的发动代价函数：检查并让发动玩家支付800基本分
function s.cost3(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否能支付800点基本分
	if chk==0 then return Duel.CheckLPCost(tp,800) end
	-- 让发动玩家支付800点基本分作为发动代价
	Duel.PayLPCost(tp,800)
end
-- e4的目标函数：声明无效效果的操作信息，并在对象卡可破坏且与效果有联系时声明破坏操作信息
function s.target3(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明当前连锁将使eg对应的发动效果无效（脚本缺陷/YGO316：target3在顶层无条件声明了CATEGORY_DISABLE，但e4完全省略了SetCategory，导致其他卡检测re:IsHasCategory(CATEGORY_DISABLE)时漏判，应补SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)）
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若re的发动源卡片仍与re保持联系且可被破坏，则声明破坏操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- e4的处理函数：将对应连锁效果无效并在其仍与效果有联系时破坏
function s.activate3(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使连锁ev的效果无效，若无效成功且发动源卡片仍与re保持联系则继续执行破坏
	if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将效果被无效的卡片eg以效果原因破坏（脚本缺陷/YGO402：e4未设置SetCategory，缺少CATEGORY_DESTROY，导致依赖IsHasCategory(CATEGORY_DESTROY)的效果判定失效，应补充SetCategory(CATEGORY_DISABLE+CATEGORY_DESTROY)）
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
