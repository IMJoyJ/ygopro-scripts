--No.107 銀河眼の時空竜
-- 效果：
-- 8星怪兽×2
-- ①：自己战斗阶段开始时，把这张卡1个超量素材取除才能发动。这张卡以外的场上的全部表侧表示怪兽的效果无效化，那些攻击力·守备力变成原本数值。这个效果发动过的回合的战斗阶段中每次对方把魔法·陷阱·怪兽的效果发动，这张卡的攻击力直到战斗阶段结束时上升1000，这个回合，这张卡在同1次的战斗阶段中可以作2次攻击。
function c88177324.initial_effect(c)
	-- 定义超量召唤手续：使用2只8星怪兽叠放超量召唤（8星怪兽×2）
	aux.AddXyzProcedure(c,nil,8,2)
	c:EnableReviveLimit()
	-- ①：自己战斗阶段开始时，把这张卡1个超量素材取除才能发动。这张卡以外的场上的全部表侧表示怪兽的效果无效化，那些攻击力·守备力变成原本数值。这个效果发动过的回合的战斗阶段中每次对方把魔法·陷阱·怪兽的效果发动，这张卡的攻击力直到战斗阶段结束时上升1000，这个回合，这张卡在同1次的战斗阶段中可以作2次攻击。（注：negop 中 e2 漏写 SetValue(RESET_TURN_SET)，详见第60行）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(88177324,0))  --"效果无效化"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c88177324.negcon)
	e1:SetCost(c88177324.negcost)
	e1:SetTarget(c88177324.negtg)
	e1:SetOperation(c88177324.negop)
	c:RegisterEffect(e1)
	-- 这个效果发动过的回合的战斗阶段中每次对方把魔法·陷阱·怪兽的效果发动，这张卡的攻击力直到战斗阶段结束时上升1000，这个回合，这张卡在同1次的战斗阶段中可以作2次攻击。（不入连锁的永续类触发监听：仅当这张卡带有本回合①效果注册的 Flag 且由对方连锁处理完毕时生效）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetCondition(c88177324.regcon)
	e2:SetOperation(c88177324.regop)
	c:RegisterEffect(e2)
end
-- 标记该卡为「No.」系列107号超量怪兽（供「No.」相关效果检索/判定）
aux.xyz_number[88177324]=107
-- 效果①的发动条件函数：仅在自己的回合才能发动
function c88177324.negcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为控制者自己（tp）
	return Duel.GetTurnPlayer()==tp
end
-- 效果①的发动代价函数：检查并取除这张卡的1个超量素材
function c88177324.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 过滤函数：筛选场上表侧表示且当前攻击力或守备力与原本数值不同的怪兽
function c88177324.filter2(c)
	return c:IsFaceup() and (not c:IsAttack(c:GetBaseAttack()) or not c:IsDefense(c:GetBaseDefense()))
end
-- 过滤函数：筛选场上表侧表示的效果怪兽
function c88177324.filter3(c)
	return c:IsFaceup() and c:IsType(TYPE_EFFECT)
end
-- 效果①的目标函数：检查场上除自身外是否存在可无效的效果怪兽，或攻守与原本数值不同的表侧表示怪兽
function c88177324.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return
		-- 检查除自身外的双方怪兽区是否存在可被无效的表侧表示效果怪兽
		Duel.IsExistingMatchingCard(aux.NegateEffectMonsterFilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler())
		-- 或检查除自身外的双方怪兽区是否存在攻击力或守备力与原本数值不同的表侧表示怪兽
		or Duel.IsExistingMatchingCard(c88177324.filter2,tp,LOCATION_MZONE,LOCATION_MZONE,1,e:GetHandler())
	end
end
-- 效果①的处理函数：先无效除自身外场上所有表侧表示效果怪兽的效果并刷新场地状态，再将攻守与原本数值不同的表侧表示怪兽的攻守变回原本数值，最后给自身注册战斗阶段结束重置的标记
function c88177324.negop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取需要排除的卡片：若自身与效果e有联系则返回自身，否则返回nil
	local exc=aux.ExceptThisCard(e)
	-- 获取双方怪兽区除自身外的所有表侧表示效果怪兽卡片组
	local g=Duel.GetMatchingGroup(c88177324.filter3,tp,LOCATION_MZONE,LOCATION_MZONE,exc)
	local tc=g:GetFirst()
	while tc do
		-- 这张卡以外的场上的全部表侧表示怪兽的效果无效化（注册EFFECT_DISABLE使其效果无效，离场或里侧表示时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
		-- 这张卡以外的场上的全部表侧表示怪兽的效果无效化（注册EFFECT_DISABLE_EFFECT使其发动的效果无效；【脚本缺陷 YGO307】漏写 e2:SetValue(RESET_TURN_SET)，见第60行）
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_SINGLE)
		-- 【真实缺陷 / YGO307】此处 EFFECT_DISABLE_EFFECT 缺少 e2:SetValue(RESET_TURN_SET)。错误原因：ocgcore/processor.cpp（2067/4115行）在为受影响的卡生成派生 EFFECT_DISABLE_CHAIN 时，会将 deffect->get_value() 作为 RESET_EVENT 掩码（reset_flag = RESET_EVENT | deffect->get_value()）；未设置时 get_value() 返回 0。实际影响：虽然 e2 自身带 RESET_EVENT+RESETS_STANDARD 会在变里侧时重置，但其在 new_ochain/new_fchain 阶段派生的 EFFECT_DISABLE_CHAIN（第2067行无 RESET_CHAIN）不会在 RESET_TURN_SET 时正确重置。正确写法：在 RegisterEffect 前补上 e2:SetValue(RESET_TURN_SET)。
		e2:SetCode(EFFECT_DISABLE_EFFECT)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e2)
		tc=g:GetNext()
	end
	-- 手动刷新场上受这张卡影响的卡片状态，使无效效果立即生效（以便后续重新读取受到永续效果影响后的攻守数值）
	Duel.AdjustInstantly(c)
	-- 重新获取双方怪兽区除自身外攻击力或守备力与原本数值不同的表侧表示怪兽
	g=Duel.GetMatchingGroup(c88177324.filter2,tp,LOCATION_MZONE,LOCATION_MZONE,exc)
	tc=g:GetFirst()
	while tc do
		if not tc:IsAttack(tc:GetBaseAttack()) then
			-- 那些攻击力变成原本数值（注册EFFECT_SET_ATTACK_FINAL将攻击力设为原本攻击力）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_ATTACK_FINAL)
			e1:SetValue(tc:GetBaseAttack())
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
		if not tc:IsDefense(tc:GetBaseDefense()) then
			-- 那些守备力变成原本数值（注册EFFECT_SET_DEFENSE_FINAL将守备力设为原本守备力）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_SET_DEFENSE_FINAL)
			e1:SetValue(tc:GetBaseDefense())
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			tc:RegisterEffect(e1)
		end
		tc=g:GetNext()
	end
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		c:RegisterFlagEffect(88177324,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE,0,1)
	end
end
-- 监听效果e2的条件函数：对方效果连锁处理完毕，且这张卡在本回合战斗阶段已发动过①效果（带有标记88177324）
function c88177324.regcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and e:GetHandler():GetFlagEffect(88177324)>0
end
-- 监听效果e2的处理函数：不入连锁地为这张卡增加1000点攻击力（直到战斗阶段结束）并赋予同一次战斗阶段中可以作2次攻击的能力
function c88177324.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这张卡的攻击力直到战斗阶段结束时上升1000
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetValue(1000)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_BATTLE)
	c:RegisterEffect(e1)
	-- 这个回合，这张卡在同1次的战斗阶段中可以作2次攻击（设为可追加1次攻击，且不会被无效）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCode(EFFECT_EXTRA_ATTACK)
	e2:SetValue(1)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
	c:RegisterEffect(e2)
end
