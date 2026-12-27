--起動指令 ギア・フォース
-- 效果：
-- ①：自己场上的怪兽只有机械族怪兽的场合，自己或者对方的怪兽的攻击宣言时才能发动。选最多有自己场上的机械族怪兽数量的对方场上的攻击表示怪兽破坏。
function c9715126.initial_effect(c)
	-- ①：自己场上的怪兽只有机械族怪兽的场合，自己或者对方的怪兽的攻击宣言时才能发动。选最多有自己场上的机械族怪兽数量的对方场上的攻击表示怪兽破坏。（注：target 函数第23-24行存在 LUA106 真缺陷，详见对应行注释。）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetCondition(c9715126.condition)
	e1:SetTarget(c9715126.target)
	e1:SetOperation(c9715126.activate)
	c:RegisterEffect(e1)
end
-- 筛选反例怪兽：里侧表示或非机械族的怪兽，用于判断己方场上是否仅存在表侧机械族怪兽。
function c9715126.cfilter(c)
	return c:IsFacedown() or not c:IsRace(RACE_MACHINE)
end
-- ①效果的发动条件函数：要求自己场上有怪兽且全都是表侧表示的机械族怪兽。
function c9715126.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 确认自己怪兽区域至少存在1只怪兽。
	return Duel.GetFieldGroupCount(tp,LOCATION_MZONE,0)~=0
		-- 确认自己怪兽区域不存在里侧表示或非机械族的怪兽。
		and not Duel.IsExistingMatchingCard(c9715126.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- ①效果的发动检测与操作信息登记函数：确认对方场上有攻击表示怪兽并登记破坏信息（注：第23行误用 GetMatchingGroupCount 返回整数而非 Group，导致第24行触发 LUA106 真缺陷，详见第23-24行注释）。
function c9715126.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件预检：确认对方怪兽区域存在至少1只攻击表示怪兽（本效果不取对象，破坏对象在处理时选定）。
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsPosition,tp,0,LOCATION_MZONE,1,nil,POS_ATTACK) end
	-- 【真缺陷关联 / LUA106】此处误用了返回整数数量的 Duel.GetMatchingGroupCount，而非返回卡片组的 Duel.GetMatchingGroup，导致变量 g 为 int 并在第24行作为 Card|Group 参数传入 Duel.SetOperationInfo 时发生类型不匹配；应改为 Duel.GetMatchingGroup(Card.IsPosition,tp,0,LOCATION_MZONE,nil,POS_ATTACK)（或第24行直接传 nil）。
	local g=Duel.GetMatchingGroupCount(Card.IsPosition,tp,0,LOCATION_MZONE,nil,POS_ATTACK)
	-- 【真缺陷 / LUA106】登记破坏（CATEGORY_DESTROY）操作信息，第3参数 targets 期望 Card|Group|nil，却因第23行误用 GetMatchingGroupCount 而实际传入整数 int。据 ocgcore/libduel.cpp:3543-3573，duel_set_operation_info 会以 optional=TRUE 依次检查 PARAM_TYPE_CARD 和 PARAM_TYPE_GROUP，均不匹配时静默将 pg 置为 nullptr，故运行时不会报错，但操作信息中的 targets 被静默丢弃为 nil（仅保留数量1），可能影响依赖 GetOperationInfo 检测潜在破坏对象的效果交互。应将第23行改为 Duel.GetMatchingGroup 或此处直接传 nil。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- 筛选计数用怪兽：自己场上表侧表示的机械族怪兽。
function c9715126.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE)
end
-- ①效果的处理函数：按处理时自己场上表侧机械族怪兽数量为上限，从对方攻击表示怪兽中选取并破坏。
function c9715126.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 统计效果处理时自己怪兽区域表侧表示的机械族怪兽数量，作为最多可破坏的数量上限。
	local ct=Duel.GetMatchingGroupCount(c9715126.filter,tp,LOCATION_MZONE,0,nil)
	if ct==0 then return end
	-- 提示己方玩家选择要破坏的怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 不取对象地从对方怪兽区域选择1至 ct 只攻击表示怪兽。
	local g=Duel.SelectMatchingCard(tp,Card.IsPosition,tp,0,LOCATION_MZONE,1,ct,nil,POS_ATTACK)
	if g:GetCount()>0 then
		-- 为选定的怪兽播放被选中的提示动画（非取对象选择）。
		Duel.HintSelection(g)
		-- 以效果原因破坏所选的对方攻击表示怪兽。
		Duel.Destroy(g,REASON_EFFECT)
	end
end
