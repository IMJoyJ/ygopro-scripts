--LL－バード・ストライク
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：自己场上有「抒情歌鸲」怪兽存在的场合才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效化。
function c56619778.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：自己场上有「抒情歌鸲」怪兽存在的场合才能发动。对方场上的全部表侧表示怪兽的效果直到回合结束时无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DISABLE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,56619778+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c56619778.condition)
	e1:SetTarget(c56619778.target)
	e1:SetOperation(c56619778.activate)
	c:RegisterEffect(e1)
end
-- 过滤函数：筛选表侧表示且带有「抒情歌鸲」(0xf7)字段的怪兽
function c56619778.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0xf7)
end
-- 发动条件函数：检查自己怪兽区是否存在表侧表示的「抒情歌鸲」怪兽
function c56619778.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己场上是否至少有1只表侧表示的「抒情歌鸲」怪兽
	return Duel.IsExistingMatchingCard(c56619778.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- target 函数：检查对方场上是否存在可被无效的表侧表示效果怪兽，并登记无效化操作信息
function c56619778.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检测：检查对方怪兽区是否存在至少1只满足 aux.NegateMonsterFilter（表侧且未被无效的效果怪兽）的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方怪兽区全部表侧表示且未被无效的效果怪兽组成卡片组 g
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
	-- 登记对卡片组 g 的全部怪兽进行效果无效化(CATEGORY_DISABLE)的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,g:GetCount(),0,0)
end
-- activate 处理函数：遍历对方场上全部可被无效的表侧表示效果怪兽，赋予直到回合结束时的 EFFECT_DISABLE 与 EFFECT_DISABLE_EFFECT 效果
function c56619778.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果处理时对方场上全部表侧表示且未被无效的效果怪兽组成卡片组 g
	local g=Duel.GetMatchingGroup(aux.NegateMonsterFilter,tp,0,LOCATION_MZONE,nil)
	-- 使用 aux.Next 迭代器遍历卡片组 g 中的每一只对方怪兽 tc
	for tc in aux.Next(g) do
		-- 对方场上的全部表侧表示怪兽的效果直到回合结束时无效化。（给 tc 注册持续到回合结束或离场/变里侧重置的 EFFECT_DISABLE 效果）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
		-- 对方场上的全部表侧表示怪兽的效果直到回合结束时无效化。（脚本缺陷/YGO307：e2 注册了 EFFECT_DISABLE_EFFECT 但缺少 e2:SetValue(RESET_TURN_SET)；经查 ocgcore processor.cpp，tc 发动效果时派生的 EFFECT_DISABLE_CHAIN 会以 RESET_EVENT | deffect->get_value() 作为重置标志，缺少该 SetValue 会导致怪兽发动效果后被变为里侧表示时无法重置无效状态）
		local e2=Effect.CreateEffect(e:GetHandler())
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 设置效果代码为 EFFECT_DISABLE_EFFECT。（真缺陷/YGO307：缺少 e2:SetValue(RESET_TURN_SET)。根据 ocgcore processor.cpp 第 2067/4115 行，由 EFFECT_DISABLE_EFFECT 派生的 EFFECT_DISABLE_CHAIN 使用 deffect->get_value() 作为 reset_flag；漏写时 get_value() 返回 0，怪兽发动效果后变为里侧表示仍不会被重置无效，应补上 e2:SetValue(RESET_TURN_SET)）
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e2)
	end
end
