--ハネクリボー LV10
-- 效果：
-- 这张卡不能通常召唤。这张卡只能通过「进化之翼」的效果特殊召唤。可以把自己场上表侧表示存在的这张卡作祭品，对方场上攻击表示的怪兽全部破坏，给与对方基本分破坏怪兽的原本的攻击力合计的数值的伤害。这个效果在对方战斗阶段中才能发动。
function c98585345.initial_effect(c)
	c:EnableReviveLimit()
	-- 这张卡不能通常召唤。这张卡只能通过「进化之翼」的效果特殊召唤。（禁止一切常规特殊召唤条件，且不可被复制或无效）
	local e1=Effect.CreateEffect(c)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_SPSUMMON_CONDITION)
	-- 设置特殊召唤条件值为 aux.FALSE，表示无法以任何常规方式特殊召唤（只能靠无视召唤条件的「进化之翼」效果特召）
	e1:SetValue(aux.FALSE)
	c:RegisterEffect(e1)
	-- 可以把自己场上表侧表示存在的这张卡作祭品，对方场上攻击表示的怪兽全部破坏，给与对方基本分破坏怪兽的原本的攻击力合计的数值的伤害。这个效果在对方战斗阶段中才能发动。（【真实缺陷/YGO402】e2:SetCategory 漏写 CATEGORY_DAMAGE，详见第54行说明）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98585345,0))  --"破坏并伤害"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(TIMING_BATTLE_PHASE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c98585345.descon)
	e2:SetCost(c98585345.descost)
	e2:SetTarget(c98585345.destg)
	e2:SetOperation(c98585345.desop)
	c:RegisterEffect(e2)
end
c98585345.lvdn={33776734,48486809}
-- 定义发动条件函数，判定是否处于对方战斗阶段
function c98585345.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 确认当前回合玩家为对方，且当前阶段处于战斗阶段开始至战斗阶段之间
	return Duel.GetTurnPlayer()~=tp and (Duel.GetCurrentPhase()>=PHASE_BATTLE_START and Duel.GetCurrentPhase()<=PHASE_BATTLE)
end
-- 定义发动代价函数，检查并解放这张卡自身
function c98585345.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将自己场上表侧表示存在的这张卡作为发动代价解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 定义破坏目标过滤函数，筛选攻击表示的怪兽
function c98585345.dfilter(c)
	return c:IsAttackPos()
end
-- 定义发动检查与操作信息设置函数，确认对方场上存在攻击表示怪兽并登记破坏与伤害信息
function c98585345.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认对方怪兽区域至少存在1只攻击表示的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c98585345.dfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区域所有攻击表示的怪兽卡片组
	local g=Duel.GetMatchingGroup(c98585345.dfilter,tp,0,LOCATION_MZONE,nil)
	-- 登记操作信息：破坏对方场上所有攻击表示怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
	-- 登记操作信息：给予对方基本分效果伤害（伤害值处理时确定）
	Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
end
-- 定义效果处理函数，破坏对方场上全部攻击表示怪兽并计算原本攻击力合计给予对方伤害
function c98585345.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取处理时对方怪兽区域所有攻击表示的怪兽
	local g=Duel.GetMatchingGroup(c98585345.dfilter,tp,0,LOCATION_MZONE,nil)
	-- 以效果破坏所获取的全部攻击表示怪兽
	Duel.Destroy(g,REASON_EFFECT)
	-- 获取本次 Duel.Destroy 实际成功破坏的怪兽卡片组
	local dg=Duel.GetOperatedGroup()
	local tc=dg:GetFirst()
	local dam=0
	while tc do
		local atk=tc:GetTextAttack()
		if atk<0 then atk=0 end
		dam=dam+atk
		tc=dg:GetNext()
	end
	-- 【真实缺陷/YGO402】e2 的 Operation 调用了 Duel.Damage 给予对方合计原本攻击力的效果伤害，且 destg 第40行已调用 SetOperationInfo(0,CATEGORY_DAMAGE,...)，但第14行 e2:SetCategory(CATEGORY_DESTROY) 未包含 CATEGORY_DAMAGE；会导致依赖效果分类的判定/UI无法识别该效果包含伤害分类，应改为 CATEGORY_DESTROY+CATEGORY_DAMAGE。
	Duel.Damage(1-tp,dam,REASON_EFFECT)
end
