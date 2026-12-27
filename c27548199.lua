--ヴァレルロード・S・ドラゴン
-- 效果：
-- 调整＋调整以外的怪兽1只以上
-- 这个卡名的③的效果1回合只能使用1次。
-- ①：这张卡同调召唤成功的场合才能发动。从自己墓地选1只连接怪兽当作装备卡使用给这张卡装备，那个连接标记数量的枪管指示物给这张卡放置。
-- ②：这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力一半数值。
-- ③：对方的效果发动时，把这张卡1个枪管指示物取除才能发动。那个发动无效。
function c27548199.initial_effect(c)
	c:EnableCounterPermit(0x4b)
	-- 同调素材要求：调整＋调整以外的怪兽1只以上。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	c:EnableReviveLimit()
	-- ①：这张卡同调召唤成功的场合才能发动。从自己墓地选1只连接怪兽当作装备卡使用给这张卡装备，那个连接标记数量的枪管指示物给这张卡放置。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetDescription(aux.Stringid(27548199,0))
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCondition(c27548199.eqcon)
	e1:SetTarget(c27548199.eqtg)
	e1:SetOperation(c27548199.eqop)
	c:RegisterEffect(e1)
	-- ③：对方的效果发动时，把这张卡1个枪管指示物取除才能发动。那个发动无效。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(27548199,1))
	e2:SetCategory(CATEGORY_NEGATE)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_CHAINING)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,27548199)
	e2:SetCondition(c27548199.discon)
	e2:SetCost(c27548199.discost)
	e2:SetTarget(c27548199.distg)
	e2:SetOperation(c27548199.disop)
	c:RegisterEffect(e2)
end
c27548199.mentioned_counter={
	[0x4b]=true,
}
-- ①效果的发动条件判断函数：确认这张卡是以同调召唤（SUMMON_TYPE_SYNCHRO）方式特殊召唤的。
function c27548199.eqcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- ①效果的装备怪兽过滤函数：检查卡片是连接怪兽、符合自己场上唯一性检查、未被禁止，且这张卡能放置其连接标记数量的枪管指示物（0x4b）。
function c27548199.eqfilter(c,tp,mc)
	return c:IsType(TYPE_LINK) and c:CheckUniqueOnField(tp) and not c:IsForbidden() and mc:IsCanAddCounter(0x4b,c:GetLink())
end
-- ①效果的目标检查函数：确认自己魔法·陷阱区有空位且自己墓地存在满足eqfilter条件的连接怪兽。
function c27548199.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检测自己魔法·陷阱区（LOCATION_SZONE）是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 且自己墓地存在至少1只满足装备与放置指示物条件的连接怪兽。
		and Duel.IsExistingMatchingCard(c27548199.eqfilter,tp,LOCATION_GRAVE,0,1,nil,tp,e:GetHandler()) end
	-- 设置涉及墓地离开的操作信息。【真实缺陷 YGO384】第6参数误写为0而非LOCATION_GRAVE；全库仅王家长眠之谷（c47355498）会读取CATEGORY_LEAVE_GRAVE且严格校验第6参数等于LOCATION_GRAVE，传0使该行在引擎内成为死代码，应改为LOCATION_GRAVE。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- ①效果的处理函数：从自己墓地选1只连接怪兽装备给这张卡，放置连接标记数量的枪管指示物，并赋予装备卡限制及攻击力上升装备怪兽攻击力一半的效果。
function c27548199.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 效果处理时若自己魔法·陷阱区已无空位，则直接终止处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 向自己（tp）发送选择卡片提示：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在自己墓地（经王家长眠之谷过滤）选择1只满足条件的连接怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c27548199.eqfilter),tp,LOCATION_GRAVE,0,1,1,nil,tp,c)
	local tc=g:GetFirst()
	if tc then
		-- 将该连接怪兽作为装备卡装备给这张卡，若装备失败则终止后续处理。
		if not Duel.Equip(tp,tc,c) then return end
		local lk=tc:GetLink()
		if lk>0 then
			c:AddCounter(0x4b,lk)
		end
		-- 注册装备限制效果：限定这张装备卡只能装备给其效果拥有者（即这张「装弹枪管狞猛龙」）。
		local e1=Effect.CreateEffect(c)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c27548199.eqlimit)
		tc:RegisterEffect(e1)
		local atk=tc:GetAttack()
		if atk>0 then
			-- ②：这张卡的攻击力上升这张卡的效果装备的怪兽的攻击力一半数值。（按math.ceil向上取整）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_EQUIP)
			e2:SetProperty(EFFECT_FLAG_OWNER_RELATE+EFFECT_FLAG_IGNORE_IMMUNE)
			e2:SetCode(EFFECT_UPDATE_ATTACK)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD)
			e2:SetValue(math.ceil(atk/2))
			tc:RegisterEffect(e2)
		end
	end
end
-- 装备限制数值函数：仅当被装备怪兽与该效果拥有者（e:GetOwner()）相同时返回true。
function c27548199.eqlimit(e,c)
	return e:GetOwner()==c
end
-- ③效果的发动条件判断函数：确认是对方（1-tp）发动效果、这张卡未被战斗破坏且该连锁可以被无效。
function c27548199.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查发动玩家为对方、这张卡未处于战斗破坏待移动状态，且目标连锁ev可被无效发动。
	return rp==1-tp and not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and Duel.IsChainNegatable(ev)
end
-- ③效果的代价函数：检测并从这张卡取除1个枪管指示物（0x4b）作为发动代价。
function c27548199.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsCanRemoveCounter(tp,0x4b,1,REASON_COST) end
	e:GetHandler():RemoveCounter(tp,0x4b,1,REASON_COST)
end
-- ③效果的目标检查函数：总是可发动，并设置发动无效的操作信息。
function c27548199.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置连锁操作信息：将触发连锁的卡/效果eg标记为发动无效对象。
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
end
-- ③效果的处理函数：使触发连锁ev的发动无效。
function c27548199.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 使对应连锁ev的发动无效。
	Duel.NegateActivation(ev)
end
