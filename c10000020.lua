--オシリスの天空竜
-- 效果：
-- 这张卡通常召唤的场合，必须把3只解放作召唤。
-- ①：这张卡的召唤不会被无效化。
-- ②：在这张卡的召唤成功时双方不能把卡的效果发动。
-- ③：这张卡的攻击力·守备力上升自己手卡数量×1000。
-- ④：每次对方场上有怪兽攻击表示召唤·特殊召唤发动。那些怪兽的攻击力下降2000。变成0的场合那怪兽破坏。
-- ⑤：这张卡特殊召唤的场合，结束阶段发动。这张卡送去墓地。
function c10000020.initial_effect(c)
	-- 这张卡通常召唤的场合，必须把3只解放作召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(10000020,2))  --"把3只解放作召唤"
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_LIMIT_SUMMON_PROC)
	e1:SetCondition(c10000020.ttcon)
	e1:SetOperation(c10000020.ttop)
	e1:SetValue(SUMMON_TYPE_ADVANCE)
	c:RegisterEffect(e1)
	-- （通常召唤规则补充）这张卡不能里侧守备表示覆盖（通常放置）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_LIMIT_SET_PROC)
	e2:SetCondition(c10000020.setcon)
	c:RegisterEffect(e2)
	-- ①：这张卡的召唤不会被无效化。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_CANNOT_DISABLE_SUMMON)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	c:RegisterEffect(e3)
	-- ②：在这张卡的召唤成功时双方不能把卡的效果发动。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_SUMMON_SUCCESS)
	e4:SetOperation(c10000020.sumsuc)
	c:RegisterEffect(e4)
	-- ⑤：这张卡特殊召唤的场合，结束阶段发动。这张卡送去墓地。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(10000020,0))  --"送去墓地"
	e5:SetCategory(CATEGORY_TOGRAVE)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e5:SetRange(LOCATION_MZONE)
	e5:SetCountLimit(1)
	e5:SetCode(EVENT_PHASE+PHASE_END)
	e5:SetCondition(c10000020.tgcon)
	e5:SetTarget(c10000020.tgtg)
	e5:SetOperation(c10000020.tgop)
	c:RegisterEffect(e5)
	-- ③：这张卡的攻击力·守备力上升自己手卡数量×1000。（此为攻击力部分，e7 克隆后为守备力部分）
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_UPDATE_ATTACK)
	e6:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e6:SetRange(LOCATION_MZONE)
	e6:SetValue(c10000020.adval)
	c:RegisterEffect(e6)
	local e7=e6:Clone()
	e7:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e7)
	-- ④：每次对方场上有怪兽攻击表示召唤·特殊召唤发动。那些怪兽的攻击力下降2000。变成0的场合那怪兽破坏。（注：脚本缺陷 YGO402——e8 及其克隆 e9 的 SetCategory 仅设置了 CATEGORY_ATKCHANGE，漏写了 CATEGORY_DESTROY，应为 CATEGORY_ATKCHANGE+CATEGORY_DESTROY）
	local e8=Effect.CreateEffect(c)
	e8:SetDescription(aux.Stringid(10000020,1))  --"攻击下降"
	e8:SetCategory(CATEGORY_ATKCHANGE)
	e8:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e8:SetRange(LOCATION_MZONE)
	e8:SetCode(EVENT_SUMMON_SUCCESS)
	e8:SetTarget(c10000020.atktg)
	e8:SetOperation(c10000020.atkop)
	c:RegisterEffect(e8)
	local e9=e8:Clone()
	e9:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e9)
end
-- 通常召唤手续条件函数：当 c 为 nil 时直接返回 true，否则检查最小祭品数是否不超过 3 且场上存在 3 只可解放作祭品的怪兽。
function c10000020.ttcon(e,c,minc)
	if c==nil then return true end
	-- 判定通常召唤所需最小祭品数是否小于等于 3，且存在 3 只可供上级召唤解放的祭品。
	return minc<=3 and Duel.CheckTribute(c,3)
end
-- 通常召唤手续操作函数：让玩家选择 3 只祭品怪兽，设置为召唤素材并作为召唤素材解放。
function c10000020.ttop(e,tp,eg,ep,ev,re,r,rp,c)
	-- 让控制者从场上选择 3 只用于通常召唤这张卡的祭品怪兽。
	local g=Duel.SelectTribute(tp,c,3,3)
	c:SetMaterial(g)
	-- 将选中的 3 只祭品怪兽以召唤及素材原因解放。
	Duel.Release(g,REASON_SUMMON+REASON_MATERIAL)
end
-- 里侧放置条件函数：c 为 nil 时返回 true，否则恒返回 false，从而禁止通常放置。
function c10000020.setcon(e,c,minc)
	if not c then return true end
	return false
end
-- 召唤成功时的无连锁处理函数：直到连锁结束为止禁止双方发动任何卡的效果。
function c10000020.sumsuc(e,tp,eg,ep,ev,re,r,rp)
	-- 设定连锁限制，直到当前连锁结束为止双方不能发动卡的效果。
	Duel.SetChainLimitTillChainEnd(aux.FALSE)
end
-- 结束阶段送墓效果的发动条件：这张卡是以特殊召唤的方式出场的。
function c10000020.tgcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SPECIAL)
end
-- 结束阶段送墓效果的发动处理函数：无条件允许发动，并登记将自身送去墓地的操作信息。
function c10000020.tgtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计将效果处理卡自身（1 张）送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,e:GetHandler(),1,0,0)
end
-- 结束阶段送墓效果的效果处理函数：若这张卡仍与效果有联系且为表侧表示，则送去墓地。
function c10000020.tgop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 以效果原因将这张卡送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
	end
end
-- 攻守增益数值计算函数：返回这张卡控制者手卡数量乘以 1000。
function c10000020.adval(e,c)
	-- 获取这张卡控制者的手卡数量并乘以 1000 作为攻击力·守备力的上升值。
	return Duel.GetFieldGroupCount(c:GetControler(),LOCATION_HAND,0)*1000
end
-- 过滤函数：筛选由指定玩家控制且处于表侧攻击表示的怪兽。
function c10000020.atkfilter(c,tp)
	return c:IsControler(tp) and c:IsPosition(POS_FACEUP_ATTACK)
end
-- 降攻破坏效果的发动处理函数：检查事件组中除自身外是否存在对方控制的表侧攻击表示怪兽，并将这些怪兽设为广义对象。
function c10000020.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c10000020.atkfilter,1,e:GetHandler(),1-tp) end
	local g=eg:Filter(c10000020.atkfilter,e:GetHandler(),1-tp)
	-- 将满足条件的对方表侧攻击表示怪兽设为当前连锁的处理对象。
	Duel.SetTargetCard(g)
end
-- 降攻破坏效果的处理函数：对仍与连锁相关且表侧表示的对象怪兽各降低 2000 攻击力，若原本攻击力不为 0 且下降后变为 0 则加入破坏组并破坏。（注：脚本缺陷 YGO402——此处执行 Duel.Destroy，但效果 e8/e9 的 SetCategory 未包含 CATEGORY_DESTROY）
function c10000020.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中仍保持关联且为表侧表示的所有对象怪兽。
	local g=Duel.GetTargetsRelateToChain():Filter(Card.IsFaceup,nil)
	local dg=Group.CreateGroup()
	local c=e:GetHandler()
	local tc=g:GetFirst()
	while tc do
		local preatk=tc:GetAttack()
		-- 那些怪兽的攻击力下降2000。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-2000)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		if preatk~=0 and tc:IsAttack(0) then dg:AddCard(tc) end
		tc=g:GetNext()
	end
	-- 变成0的场合那怪兽破坏。（真实脚本缺陷 YGO402：e8 及其克隆 e9 的 SetCategory 仅写了 CATEGORY_ATKCHANGE，漏写 CATEGORY_DESTROY；导致依赖 GetCategory 判定破坏效果的相关逻辑可能无法正确识别此效果包含破坏处理，应补上 CATEGORY_DESTROY）
	Duel.Destroy(dg,REASON_EFFECT)
end
