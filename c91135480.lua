--クロノダイバー・ダブルバレル
-- 效果：
-- 4星怪兽×2
-- 这个卡名的效果1回合只能使用1次。
-- ①：对方把效果发动时才能发动。这张卡的超量素材最多3种类（怪兽·魔法·陷阱）取除。那之后，以下适用。
-- ●怪兽：这张卡的攻击力上升400。
-- ●魔法：选对方场上1只表侧表示怪兽直到结束阶段得到控制权。这个回合，那只怪兽不能攻击宣言，不能把效果发动。
-- ●陷阱：选场上1只效果怪兽，那个效果直到回合结束时无效。
function c91135480.initial_effect(c)
	c:EnableReviveLimit()
	-- 添加超量召唤手续：使用2只4星怪兽进行超量召唤。
	aux.AddXyzProcedure(c,nil,4,2)
	-- 这个卡名的效果1回合只能使用1次。①：对方把效果发动时才能发动。这张卡的超量素材最多3种类（怪兽·魔法·陷阱）取除。那之后，以下适用。●怪兽：这张卡的攻击力上升400。●魔法：选对方场上1只表侧表示怪兽直到结束阶段得到控制权。这个回合，那只怪兽不能攻击宣言，不能把效果发动。●陷阱：选场上1只效果怪兽，那个效果直到回合结束时无效。【缺陷/YGO402】SetCategory未包含CATEGORY_TOGRAVE（尽管第66行调用Duel.SendtoGrave以效果取除超量素材送墓）；且第67行手动触发EVENT_DETACH_MATERIAL缺少全局事件RaiseEvent。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91135480,0))
	e1:SetCategory(CATEGORY_DISABLE+CATEGORY_ATKCHANGE+CATEGORY_CONTROL)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,91135480)
	e1:SetCondition(c91135480.condition)
	e1:SetTarget(c91135480.target)
	e1:SetOperation(c91135480.operation)
	c:RegisterEffect(e1)
end
-- 定义发动条件函数：仅在对方（rp==1-tp）发动效果时允许发动。
function c91135480.condition(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
-- 效果①的Target函数：chk==0时检查本卡能否以效果取除至少1个超量素材，且至少有1种素材满足其对应的后续效果适用条件（怪兽直接可适用；魔法需对方有可夺控制权的表侧怪兽；陷阱需场上有可无效的效果怪兽）。
function c91135480.target(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local c=e:GetHandler()
		if not c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) then return false end
		local g=c:GetOverlayGroup()
		if g:IsExists(Card.IsType,1,nil,TYPE_MONSTER)
			then return true end
		if g:IsExists(Card.IsType,1,nil,TYPE_SPELL)
			-- 检查对方怪兽区域是否存在至少1只满足ctfilter条件（表侧表示且可改变控制权）的怪兽。
			and Duel.IsExistingMatchingCard(c91135480.ctfilter,tp,0,LOCATION_MZONE,1,nil) then return true end
		if g:IsExists(Card.IsType,1,nil,TYPE_TRAP)
			-- 检查双方怪兽区域是否存在至少1只满足aux.NegateEffectMonsterFilter条件（表侧表示、未被无效的效果怪兽）的怪兽。
			and Duel.IsExistingMatchingCard(aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) then return true end
		return false
	end
end
-- 定义SelectSubGroup的种类检查函数：所选素材组中怪兽、魔法、陷阱每种最多只能选1张。
function c91135480.check(g)
	return g:FilterCount(Card.IsType,nil,TYPE_MONSTER)<=1
		and g:FilterCount(Card.IsType,nil,TYPE_SPELL)<=1
		and g:FilterCount(Card.IsType,nil,TYPE_TRAP)<=1
end
-- 定义可夺取控制权怪兽的过滤函数：必须是表侧表示且控制权可以改变。
function c91135480.ctfilter(c)
	return c:IsFaceup() and c:IsControlerCanBeChanged()
end
-- 效果①的Operation函数：确认本卡仍在场关联且能取除素材后，收集当前可适用效果对应的素材种类，让玩家选1~3张不同种类的素材送墓并触发取除素材事件，再按取除种类依次通过BreakEffect适用怪兽加攻、魔法夺控制权、陷阱无效怪兽效果。
function c91135480.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) or not c:CheckRemoveOverlayCard(tp,1,REASON_EFFECT) then return end
	local g=c:GetOverlayGroup()
	local tg=Group.CreateGroup()
	if c:IsFaceup() then
		tg:Merge(g:Filter(Card.IsType,nil,TYPE_MONSTER))
	end
	-- 若对方场上存在可夺取控制权的表侧表示怪兽，则将超量素材中的魔法卡加入可选取集合tg。
	if Duel.IsExistingMatchingCard(c91135480.ctfilter,tp,0,LOCATION_MZONE,1,nil) then
		tg:Merge(g:Filter(Card.IsType,nil,TYPE_SPELL))
	end
	-- 若双方场上存在可被无效的效果怪兽，则将超量素材中的陷阱卡加入可选取集合tg。
	if Duel.IsExistingMatchingCard(aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) then
		tg:Merge(g:Filter(Card.IsType,nil,TYPE_TRAP))
	end
	-- 向操作玩家tp发送提示消息，提示其选择要取除的超量素材。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)  --"请选择要取除的超量素材"
	local sg=tg:SelectSubGroup(tp,c91135480.check,false,1,3)
	if not sg then return end
	-- 以效果原因将选中的超量素材sg送去墓地。【缺陷/YGO402】本行以REASON_EFFECT执行了Duel.SendtoGrave，但e1:SetCategory(第14行)仅设置了CATEGORY_DISABLE+CATEGORY_ATKCHANGE+CATEGORY_CONTROL，未包含CATEGORY_TOGRAVE；这会使依赖IsHasCategory(CATEGORY_TOGRAVE)的判定无法识别该效果包含送墓类别；若需严格对齐静态检查与分类语义，应在SetCategory中补上CATEGORY_TOGRAVE。
	Duel.SendtoGrave(sg,REASON_EFFECT)
	-- 手动为本卡触发单体事件EVENT_DETACH_MATERIAL。【缺陷/YGO365】此处仅调用了Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)，缺少配套的全局事件Duel.RaiseEvent(...,EVENT_DETACH_MATERIAL,...)，且reason与reason_player均传了0而非REASON_EFFECT与tp；对比ocgcore/operations.cpp中GLOBALFLAG_DETACH_EVENT分支会同时触发single与global事件，本写法会导致监听全局去除超量素材事件的效果在未启用该全局标记或依赖手动补发时漏触发；应补齐配套Duel.RaiseEvent并传入正确原因与玩家。
	Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,0,0,0,0)
	if sg:IsExists(Card.IsType,1,nil,TYPE_MONSTER) then
		-- 执行BreakEffect中断，使取除素材与后续攻击力上升效果视为不同时处理。
		Duel.BreakEffect()
		-- ●怪兽：这张卡的攻击力上升400。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		e1:SetValue(400)
		c:RegisterEffect(e1)
	end
	if sg:IsExists(Card.IsType,1,nil,TYPE_SPELL) then
		-- 执行BreakEffect中断，使之前的处理与夺取控制权效果视为不同时处理。
		Duel.BreakEffect()
		-- 向操作玩家tp发送提示消息，提示其选择要改变控制权的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONTROL)  --"请选择要改变控制权的怪兽"
		-- 让玩家tp从对方怪兽区域选择1只满足ctfilter条件（表侧表示且可改变控制权）的怪兽。
		local g=Duel.SelectMatchingCard(tp,c91135480.ctfilter,tp,0,LOCATION_MZONE,1,1,nil)
		-- 为选中的怪兽显示被选择的动画提示。
		Duel.HintSelection(g)
		local tc=g:GetFirst()
		-- 将选中怪兽tc的控制权转移给玩家tp直到本次结束阶段，并判断转移是否成功。
		if Duel.GetControl(tc,tp,PHASE_END,1)~=0 then
			-- ●魔法：选对方场上1只表侧表示怪兽直到结束阶段得到控制权。这个回合，那只怪兽不能攻击宣言，不能把效果发动。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e1:SetCode(EFFECT_CANNOT_ATTACK_ANNOUNCE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_CANNOT_TRIGGER)
			tc:RegisterEffect(e2)
		end
	end
	if sg:IsExists(Card.IsType,1,nil,TYPE_TRAP) then
		-- 执行BreakEffect中断，使之前的处理与无效怪兽效果视为不同时处理。
		Duel.BreakEffect()
		-- 向操作玩家tp发送提示消息，提示其选择要无效的效果怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISABLE)  --"请选择要无效的卡"
		-- 让玩家tp从双方怪兽区域选择1只可被无效的表侧表示效果怪兽。
		local g=Duel.SelectMatchingCard(tp,aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
		if g:GetCount()>0 then
			local tc=g:GetFirst()
			-- 使与对象怪兽tc关联的当前连锁效果无效化（变为里侧表示时重置）。
			Duel.NegateRelatedChain(tc,RESET_TURN_SET)
			-- ●陷阱：选场上1只效果怪兽，那个效果直到回合结束时无效。（注册EFFECT_DISABLE效果）
			local e3=Effect.CreateEffect(c)
			e3:SetType(EFFECT_TYPE_SINGLE)
			e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e3:SetCode(EFFECT_DISABLE)
			e3:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e3)
			-- ●陷阱：选场上1只效果怪兽，那个效果直到回合结束时无效。（注册EFFECT_DISABLE_EFFECT效果）
			local e4=Effect.CreateEffect(c)
			e4:SetType(EFFECT_TYPE_SINGLE)
			e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
			e4:SetCode(EFFECT_DISABLE_EFFECT)
			e4:SetValue(RESET_TURN_SET)
			e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			tc:RegisterEffect(e4)
		end
	end
end
