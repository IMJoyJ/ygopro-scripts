--白の咆哮
-- 效果：
-- ①：自己场上有水属性怪兽存在的场合，以对方墓地1张魔法卡为对象才能发动。那张卡除外，这个回合，对方场上的魔法卡的效果无效化。
function c62487836.initial_effect(c)
	-- ①：自己场上有水属性怪兽存在的场合，以对方墓地1张魔法卡为对象才能发动。那张卡除外，这个回合，对方场上的魔法卡的效果无效化。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c62487836.condition)
	e1:SetTarget(c62487836.target)
	e1:SetOperation(c62487836.activate)
	c:RegisterEffect(e1)
end
-- 过滤条件：表侧表示且属性为水属性的怪兽
function c62487836.cfilter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_WATER)
end
-- 发动条件检查：确认自己场上存在至少1只表侧表示的水属性怪兽
function c62487836.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区（LOCATION_MZONE）是否存在至少1只满足 cfilter 条件的怪兽
	return Duel.IsExistingMatchingCard(c62487836.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 过滤条件：魔法卡且可以被除外
function c62487836.filter(c)
	return c:IsType(TYPE_SPELL) and c:IsAbleToRemove()
end
-- 取对象与发动检查：以对方墓地1张可除外的魔法卡为对象，并登记除外操作信息
function c62487836.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_GRAVE) and c62487836.filter(chkc) end
	-- 发动前确认：检查对方墓地是否存在至少1张满足 filter 条件的魔法卡可作为对象
	if chk==0 then return Duel.IsExistingTarget(c62487836.filter,tp,0,LOCATION_GRAVE,1,nil) end
	-- 向自己发送选卡提示「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从对方墓地选择1张满足 filter 条件的魔法卡作为连锁对象
	local g=Duel.SelectTarget(tp,c62487836.filter,tp,0,LOCATION_GRAVE,1,1,nil)
	-- 设置连锁操作信息：预告将对方墓地选中的1张对象卡除外
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,1-tp,LOCATION_GRAVE)
end
-- 效果处理：若对象卡仍与效果有联系且成功除外至除外区，则在对方场上注册本回合无效魔法卡效果的 e2（场地永续无效）与 e3（连锁处理时无效）
function c62487836.activate(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时取对象的那张对方墓地魔法卡
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡仍与当前效果有联系，并以效果原因将其表侧表示除外且至少成功除外1张
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0
		and tc:IsLocation(LOCATION_REMOVED) then
		-- 这个回合，对方场上的魔法卡的效果无效化。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_FIELD)
		e2:SetCode(EFFECT_DISABLE)
		e2:SetTargetRange(0,LOCATION_SZONE)
		e2:SetTarget(c62487836.distg)
		e2:SetReset(RESET_PHASE+PHASE_END)
		-- 将持续至回合结束的 EFFECT_DISABLE 场地效果注册给 tp，目标范围为对方魔陷区（ocgcore/field.cpp 中 list_szone 含场地区与灵摆区，覆盖仍在场上的对方魔法卡）
		Duel.RegisterEffect(e2,tp)
		-- 这个回合，对方场上的魔法卡的效果无效化。【缺陷提示：第57行 disop 使用 loc==LOCATION_SZONE 精确比较触发位置，会漏判场地区（0x108）与灵摆区（0x208）在离场后处理的魔法效果；且第46行 e3:SetRange(LOCATION_MZONE) 在 Duel.RegisterEffect 下属无效冗余代码（EFFECT_FLAG_FIELD_ONLY 会跳过范围检查）】
		local e3=Effect.CreateEffect(c)
		e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e3:SetCode(EVENT_CHAIN_SOLVING)
		e3:SetRange(LOCATION_MZONE)
		e3:SetOperation(c62487836.disop)
		e3:SetReset(RESET_PHASE+PHASE_END)
		-- 将监听 EVENT_CHAIN_SOLVING 的持续效果 e3 注册给 tp（持续至回合结束；注：Duel.RegisterEffect 会强制置位 EFFECT_FLAG_FIELD_ONLY，第46行 SetRange(LOCATION_MZONE) 实际会被忽略）
		Duel.RegisterEffect(e3,tp)
	end
end
-- e2 的适用过滤：仅作用于类型包含魔法（TYPE_SPELL）的卡片
function c62487836.distg(e,c)
	return c:IsType(TYPE_SPELL)
end
-- 连锁处理时无效化对方在魔陷区发动的魔法效果【真实缺陷：第57行精确比较 loc==LOCATION_SZONE，导致离场后处理的对方场地魔法/灵摆区魔法效果漏判而未被无效】
function c62487836.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁 ev 的触发位置（loc）和发动玩家（p）
	local loc,p=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION,CHAININFO_TRIGGERING_PLAYER)
	-- [Warning/YGO120 真实缺陷] 使用 loc==LOCATION_SZONE 精确比较 CHAININFO_TRIGGERING_LOCATION 是错误写法。依据 ocgcore/field.cpp:32-35，场地区触发位置为 LOCATION_SZONE|LOCATION_FZONE（0x108），灵摆区为 LOCATION_SZONE|LOCATION_PZONE（0x208）；结合官方 FAQ 21647（明确场地魔法及离场发动的魔法卡效果均应被白之咆哮无效）与 ocgcore/processor.cpp:4452，仍在场上的魔法可由 e2 赋予 STATUS_DISABLED 无效，但一旦场地魔法或灵摆区魔法在效果处理前离场（如作为代价送墓或被炸），e2 失效且全靠 e3 的 Duel.NegateEffect(ev)，此时精确比较会漏判 0x108 与 0x208，导致其效果未被无效。正确做法是改为位与判断 (loc&LOCATION_SZONE)~=0 或 bit.band(loc,LOCATION_SZONE)~=0。
	if loc==LOCATION_SZONE and p~=tp and re:IsActiveType(TYPE_SPELL) then
		-- 使满足条件的对方连锁 ev 的效果无效
		Duel.NegateEffect(ev)
	end
end
