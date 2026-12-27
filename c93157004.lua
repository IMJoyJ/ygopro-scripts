--ヴァイロン・オメガ
-- 效果：
-- 调整2只＋调整以外的名字带有「大日」的怪兽1只
-- 这张卡同调召唤成功时，场上表侧表示存在的通常召唤的怪兽全部破坏。1回合1次，可以选择自己墓地存在的1只名字带有「大日」的怪兽当作装备卡使用给这张卡装备。效果怪兽的效果发动时，可以把这张卡装备的1张装备卡送去墓地让那个发动无效并破坏。
function c93157004.initial_effect(c)
	-- 调整2只＋调整以外的名字带有「大日」的怪兽1只
	aux.AddSynchroMixProcedure(c,aux.Tuner(nil),aux.Tuner(nil),nil,aux.NonTuner(Card.IsSetCard,0x30),1,1)
	c:EnableReviveLimit()
	-- 这张卡同调召唤成功时，场上表侧表示存在的通常召唤的怪兽全部破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(93157004,0))  --"通常召唤的怪兽全部破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCondition(c93157004.descon)
	e2:SetTarget(c93157004.destg)
	e2:SetOperation(c93157004.desop)
	c:RegisterEffect(e2)
	-- 1回合1次，可以选择自己墓地存在的1只名字带有「大日」的怪兽当作装备卡使用给这张卡装备。（脚本缺陷YGO301：本效果实际取对象，e3却漏写e3:SetProperty(EFFECT_FLAG_CARD_TARGET)）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(93157004,1))  --"装备"
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	-- 【脚本缺陷/YGO301】目标函数c93157004.eqtg调用了Duel.IsExistingTarget/Duel.SelectTarget且eqop调用了Duel.GetFirstTarget，卡文亦为取对象效果，但e3未设置EFFECT_FLAG_CARD_TARGET属性；实际影响：引擎不会将e3视为取对象效果，依赖IsHasProperty(EFFECT_FLAG_CARD_TARGET)的防取对象/响应取对象判定会失效；正确写法：补充e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetTarget(c93157004.eqtg)
	e3:SetOperation(c93157004.eqop)
	c:RegisterEffect(e3)
	-- 效果怪兽的效果发动时，可以把这张卡装备的1张装备卡送去墓地让那个发动无效并破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(93157004,2))  --"效果怪兽的效果发动无效并破坏"
	e4:SetCategory(CATEGORY_NEGATE+CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DAMAGE_CAL)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCondition(c93157004.discon)
	e4:SetCost(c93157004.discost)
	e4:SetTarget(c93157004.distg)
	e4:SetOperation(c93157004.disop)
	c:RegisterEffect(e4)
	-- 为「欧米伽大日」登记同调素材专用标志效果（21142671，不可无效不可复制）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e5:SetCode(21142671)
	c:RegisterEffect(e5)
end
-- 破坏效果的发动条件函数：仅在这张卡通过同调召唤出场时触发
function c93157004.descon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 破坏过滤器：检查是否是表侧表示且经过通常召唤出场的怪兽
function c93157004.desfilter(c)
	return c:IsFaceup() and c:IsSummonType(SUMMON_TYPE_NORMAL)
end
-- 破坏效果的目标函数：必发效果，获取双方怪兽区所有符合条件的怪兽并声明破坏操作信息
function c93157004.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取双方怪兽区域所有表侧表示且通常召唤的怪兽卡片组
	local g=Duel.GetMatchingGroup(c93157004.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	-- 设置当前连锁的操作信息：声明将破坏g中所有满足条件的怪兽
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 破坏效果的处理函数：重新获取双方场上表侧通常召唤的怪兽并全部破坏
function c93157004.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取双方怪兽区域所有表侧表示且通常召唤的怪兽卡片组
	local g=Duel.GetMatchingGroup(c93157004.desfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if g:GetCount()>0 then
		-- 将满足条件的怪兽全部以效果原因破坏
		Duel.Destroy(g,REASON_EFFECT)
	end
end
-- 装备过滤器：检查是否是墓地中未被禁止的「大日」怪兽
function c93157004.eqfilter(c)
	return c:IsSetCard(0x30) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end
-- 装备效果的目标函数：检查己方魔陷区有空位且墓地存在可取对象的「大日」怪兽
function c93157004.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查己方魔法与陷阱区域是否有至少1个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查己方墓地是否存在至少1只可成为对象的「大日」怪兽
		and Duel.IsExistingTarget(c93157004.eqfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向控制者显示提示信息“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从己方墓地选择1只「大日」怪兽作为本效果的对象
	local g=Duel.SelectTarget(tp,c93157004.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置当前连锁的操作信息：声明该效果涉及墓地卡片的移动（CATEGORY_LEAVE_GRAVE）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
end
-- 装备效果的处理函数：取得对象怪兽，若仍与效果保持联系则装备给这张卡并附加装备限制
function c93157004.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的墓地「大日」怪兽对象
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 尝试将对象怪兽作为装备卡装备给这张卡，若装备失败则中止后续处理
		if not Duel.Equip(tp,tc,c) then return end
		-- 为装备的「大日」怪兽赋予装备对象限制效果，使其只能装备给这张卡（当作装备卡使用给这张卡装备）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_OWNER_RELATE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c93157004.eqlimit)
		tc:RegisterEffect(e1)
	end
end
-- 装备限制判定函数：仅允许装备给效果所有者（即这张卡自身）
function c93157004.eqlimit(e,c)
	return e:GetOwner()==c
end
-- 无效并破坏效果的发动条件函数：自身未处于被战斗破坏状态、连锁效果为怪兽效果且该发动可被无效
function c93157004.discon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and re:IsActiveType(TYPE_MONSTER)
		-- 检查连锁ev的发动能否被无效
		and Duel.IsChainNegatable(ev)
end
-- 无效并破坏效果的发动代价函数：从这张卡装备的装备卡中选择1张送去墓地
function c93157004.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetEquipGroup():IsExists(Card.IsAbleToGraveAsCost,1,nil) end
	-- 向控制者显示提示信息“请选择要送去墓地的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	local g=e:GetHandler():GetEquipGroup():FilterSelect(tp,Card.IsAbleToGraveAsCost,1,1,nil)
	-- 将选中的装备卡以代价原因送去墓地
	Duel.SendtoGrave(g,REASON_COST)
end
-- 无效并破坏效果的目标函数：声明无效发动的操作信息，并在对象卡仍与效果保持联系且可破坏时声明破坏操作信息
function c93157004.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 声明当前连锁将使eg对应怪兽的效果发动无效
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then
		-- 若发动效果的怪兽仍与re保持联系且可被破坏，则声明破坏操作信息
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
	end
end
-- 无效并破坏效果的处理函数：无效该效果发动，若成功且原卡仍与效果保持联系则将其破坏
function c93157004.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 尝试使连锁ev的发动无效，若无效成功且发动源卡片仍与re保持联系则继续破坏
	if Duel.NegateActivation(ev) and re:GetHandler():IsRelateToEffect(re) then
		-- 将效果发动被无效的怪兽eg以效果原因破坏
		Duel.Destroy(eg,REASON_EFFECT)
	end
end
