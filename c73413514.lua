--夢幻吸収体
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：对方把手卡·墓地·除外状态的怪兽的效果发动的场合才能发动。这张卡从手卡·墓地特殊召唤。这个效果特殊召唤的这张卡在结束阶段破坏。
-- ②：只要这张卡在怪兽区域存在，每次对方把怪兽的效果发动，这张卡的攻击力上升1000。
local s,id,o=GetID()
-- 注册《梦幻吸收体》的全部4个效果：e1为①效果（在对方于手卡·墓地·除外状态发动怪兽效果的连锁处理后，从手卡·墓地特殊召唤自身）；e2/e3/e4协同实现②效果（以不入连锁的方式，在对方每次发动怪兽效果处理后使自身攻击力上升1000；注：e4的SetLabelObject误指向了e2而非e3）。
function s.initial_effect(c)
	-- 这个卡名的①的效果1回合只能使用1次。①：对方把手卡·墓地·除外状态的怪兽的效果发动的场合才能发动。这张卡从手卡·墓地特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_CHAIN_SOLVED)
	e1:SetRange(LOCATION_HAND+LOCATION_GRAVE)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.spcon)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：只要这张卡在怪兽区域存在，每次对方把怪兽的效果发动，这张卡的攻击力上升1000。（辅助效果e2：在任意效果发动时给自身打上连锁内临时标记，标记不会被无效）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetOperation(s.regop)
	c:RegisterEffect(e2)
	-- ②：只要这张卡在怪兽区域存在，每次对方把怪兽的效果发动，这张卡的攻击力上升1000。（主体效果e3：在对方怪兽效果连锁处理结束后适用攻击力上升1000）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVED)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.atkcon)
	e3:SetOperation(s.atkop)
	c:RegisterEffect(e3)
	-- ②：只要这张卡在怪兽区域存在，每次对方把怪兽的效果发动，这张卡的攻击力上升1000。（辅助效果e4：监听对方怪兽效果发动被无效的事件，试图把ev写入LabelObject的Label以阻止加攻；注：因第41行误设为e4:SetLabelObject(e2)而非e3，该写入未与e3对接）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_CHAIN_NEGATED)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(s.regcon)
	e4:SetOperation(s.regop1)
	c:RegisterEffect(e4)
	e4:SetLabelObject(e2)
end
-- 定义①效果的发动条件函数：获取触发该EVENT_CHAIN_SOLVED事件的连锁发动位置，检查发动方是否为对方、发动类型是否为怪兽效果，且发动位置是否属于手卡·墓地·除外状态之一。
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁序号ev对应的效果发动时的所在位置（CHAININFO_TRIGGERING_LOCATION）。
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	-- 【误报/代码风格建议 / YGO104】判定对方发动且发动位置属于手卡·墓地·除外状态之一。核查 ocgcore/processor.cpp:4507 可知，EVENT_CHAIN_SOLVED 派发时固定传入 cait->triggering_player 作为 ep/rp（只会是玩家0或1，不会是 PLAYER_NONE），因此当前 rp~=tp 在运行时不会误触发；但从防御性编码规范出发，建议统一改写为 rp==1-tp（同文件第86、99行的 ep~=tp 亦同）。
	return rp~=tp and re:IsActiveType(TYPE_MONSTER) and loc and bit.band(loc,LOCATION_HAND+LOCATION_GRAVE+LOCATION_REMOVED)~=0
end
-- 定义①效果的发动校验与目标登记函数：检查我方怪兽区是否有空位且自身可被特殊召唤，并登记特殊召唤的操作信息。
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前校验：确认我方主要怪兽区仍有至少1格可用空位，且这张卡能够被本效果正规特殊召唤。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记当前连锁的预期操作信息为特殊召唤自身（1只）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 定义①效果的处理函数：确认自身仍与效果有联系且不受王家长眠之谷影响后，将其表侧表示特殊召唤到我方场上，同时附加结束阶段破坏自己的延迟自毁效果。
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 确认这张卡仍与当前效果有联系、可通过王家长眠之谷（NecroValley）检测，并分步将自身以表侧表示特殊召唤到我方怪兽区。
	if c:IsRelateToEffect(e) and aux.NecroValleyFilter()(c) and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		local fid=e:GetHandler():GetFieldID()
		c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,0,1,fid)
		-- 这个效果特殊召唤的这张卡在结束阶段破坏。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
		e1:SetCode(EVENT_PHASE+PHASE_END)
		e1:SetCountLimit(1)
		e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
		e1:SetLabel(fid)
		e1:SetLabelObject(c)
		e1:SetCondition(s.descon)
		e1:SetOperation(s.desop)
		-- 在玩家tp上注册该结束阶段自毁的全局持续效果e1。
		Duel.RegisterEffect(e1,tp)
	end
	-- 完成分步特殊召唤流程（触发召唤成功等相关时点与状态结算）。
	Duel.SpecialSummonComplete()
end
-- 定义结束阶段自毁效果的条件函数：比对这张卡上的FlagEffectLabel与注册时记录的场ID是否一致；若已离场或变为里侧导致标记丢失/变化，则重置并销毁该延迟效果。
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(id)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 定义结束阶段自毁效果的处理函数：以效果原因破坏记录的这张卡。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果破坏（REASON_EFFECT）方式破坏被延迟效果追踪的这张卡。
	Duel.Destroy(e:GetLabelObject(),REASON_EFFECT)
end
-- 定义②效果辅助监听e2的操作函数：每当有效果发动时，给这张卡登记一个在本次连锁结束或离场时重置的标记（含EFFECT_FLAG_CANNOT_DISABLE，用于确认该连锁发动时此卡已在场上）。
function s.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET+RESET_CHAIN,0,1)
end
-- 定义②效果主体e3的适用条件函数：读取并清零e3自身的Label，判断当前解决的连锁是否为对方发动的怪兽效果、此卡在连锁发动时已有标记，且ev不等于v（注：e4误将ev写入了e2而非e3，因此v实际始终为0；不过在ocgcore/processor.cpp:4419中发动被无效时直接跳至step=9不派发EVENT_CHAIN_SOLVED，故正常情况下不会错误加攻）。
function s.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local v=e:GetLabel()
	e:SetLabel(0)
	local c=e:GetHandler()
	return re:IsActiveType(TYPE_MONSTER) and ep~=tp and c:GetFlagEffect(id)~=0 and (not v or v==0 or ev~=v)
end
-- 定义②效果主体e3的处理函数：提示卡片动画并给自身注册一个永久上升1000攻击力的单卡效果（注：第92行与第94行存在严重缺陷，见id 25）。
function s.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 向双方提示触发了《梦幻吸收体》的卡片效果动画（不入连锁的永续效果适用提示）。
	Duel.Hint(HINT_CARD,0,id)
	-- 这张卡的攻击力上升1000。（注：该效果错误设置了EFFECT_FLAG_CANNOT_DISABLE且缺少RESET_DISABLE，见id 25）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	-- 【真实缺陷 / YGO401】违反官方 OCG FAQ 18191：该效果是仅作用于自身的怪兽攻守变化永续效果，但第92行错误设置了 EFFECT_FLAG_CANNOT_DISABLE 且本行缺少 +RESET_DISABLE。核查 ocgcore/effect.cpp:76,353 可知，owner==handler 且带有 EFFECT_FLAG_CANNOT_DISABLE 时即使卡片处于 STATUS_DISABLED 状态效果仍继续生效——导致《梦幻吸收体》在被《无限泡影》《效果遮蒙者》《技能抽取》等无效期间，已上升的攻击力完全不会归零！并且若仅移除 CANNOT_DISABLE 而未补 +RESET_DISABLE，临时无效结束后攻守还会错误回弹。正确做法：移除 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE) 并将本行改为 e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)。
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(1000)
	e:GetHandler():RegisterEffect(e1)
end
-- 定义②效果辅助监听e4的条件函数：判断被无效发动的连锁是否为对方发动的怪兽效果。
function s.regcon(e,tp,eg,ep,ev,re,r,rp)
	return re:IsActiveType(TYPE_MONSTER) and ep~=tp
end
-- 定义②效果辅助监听e4的操作函数：将被无效连锁的序号ev写入e4:GetLabelObject()的Label（注：第41行误将e4:SetLabelObject指向了e2而非e3，造成该Label未被e3的atkcon读取）。
function s.regop1(e,tp,eg,ep,ev,re,r,rp)
	e:GetLabelObject():SetLabel(ev)
end
