--ミドル・シールド・ガードナー
-- 效果：
-- 这张卡1个回合1次可以变成里侧守备表示。以里侧表示的这只怪兽为对象的魔法卡的发动无效。那个时候，这张卡变成表侧守备表示。
function c75487237.initial_effect(c)
	-- 这张卡1个回合1次可以变成里侧守备表示。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75487237,0))
	e1:SetCategory(CATEGORY_POSITION+CATEGORY_MSET)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c75487237.target)
	e1:SetOperation(c75487237.operation)
	c:RegisterEffect(e1)
	-- 以里侧表示的这只怪兽为对象的魔法卡的发动无效。那个时候，这张卡变成表侧守备表示。【缺陷/YGO402】e2 未调用 SetCategory(CATEGORY_NEGATE+CATEGORY_POSITION)（注：关于 YGO310，官方裁定明确无效发动与变成表侧守备表示视为同时处理，并非前成后做）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_F)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL+EFFECT_FLAG_SET_AVAILABLE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c75487237.negcon)
	e2:SetOperation(c75487237.negop)
	c:RegisterEffect(e2)
end
-- ①效果的发动检查函数：检查自身能否变成里侧守备表示且本回合未使用过此效果，同时注册标记并设置变更表示形式的操作信息。
function c75487237.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanTurnSet() and c:GetFlagEffect(75487237)==0 end
	c:RegisterFlagEffect(75487237,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_PHASE+PHASE_END,0,1)
	-- 设置当前连锁的操作信息：声明将变更这张卡自身的表示形式。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,c,1,0,0)
end
-- ①效果的结算处理函数：若自身仍与效果有联系且为表侧表示，则将其变成里侧守备表示。
function c75487237.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 将这张卡自身的表示形式变更为里侧守备表示。
		Duel.ChangePosition(c,POS_FACEDOWN_DEFENSE)
	end
end
-- ②效果的发动条件函数：检查当前连锁是否为魔法卡的发动、取对象且唯一对象是处于里侧表示的这张卡自身。
function c75487237.negcon(e,tp,eg,ep,ev,re,r,rp)
	if re:IsActiveType(TYPE_SPELL) and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then
		-- 获取该连锁（ev）发动时指定的对象卡片组。
		local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
		return tg:GetCount()==1 and tg:GetFirst()==e:GetHandler() and e:GetHandler():IsFacedown()
	else
		return false
	end
end
-- ②效果的结算处理函数：无效该魔法卡的发动，同时若自身仍与效果有联系则变成表侧守备表示。
function c75487237.negop(e,tp,eg,ep,ev,re,r,rp)
	-- 使该魔法卡的发动无效。【真实缺陷/YGO402】e2 未调用 SetCategory，缺少 CATEGORY_NEGATE（及 CATEGORY_POSITION）；【YGO310 判定为误报】官方补充裁定明确「变成表侧守备表示的处理与魔法卡发动无效的处理视为同时进行」，并非依赖 NegateActivation 返回值的前成后做效果，因此不检查返回值仍继续执行 ChangePosition 符合裁定。
	Duel.NegateActivation(ev)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡自身的表示形式变更为表侧守备表示（按官方裁定与无效魔法发动视为同时处理）。
		Duel.ChangePosition(c,POS_FACEUP_DEFENSE)
	end
end
