--武神帝－カグツチ
-- 效果：
-- 兽战士族4星怪兽×2
-- 这张卡超量召唤成功时，从自己卡组上面把5张卡送去墓地。这张卡的攻击力上升这个效果送去墓地的名字带有「武神」的卡数量×100的数值。此外，自己场上的名字带有「武神」的兽战士族怪兽被战斗或者卡的效果破坏的场合，可以作为那1只破坏的怪兽的代替而把这张卡1个超量素材取除。「武神帝-迦具土」在自己场上只能有1只表侧表示存在。
function c1855932.initial_effect(c)
	c:SetUniqueOnField(1,0,1855932)
	-- 指定超量召唤素材：兽战士族4星怪兽×2
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsRace,RACE_BEASTWARRIOR),4,2)
	c:EnableReviveLimit()
	-- 这张卡超量召唤成功时，从自己卡组上面把5张卡送去墓地。这张卡的攻击力上升这个效果送去墓地的名字带有「武神」的卡数量×100的数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(1855932,0))  --"攻击上升"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e1:SetCategory(CATEGORY_DECKDES)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c1855932.discon)
	e1:SetTarget(c1855932.distg)
	e1:SetOperation(c1855932.disop)
	c:RegisterEffect(e1)
	-- 此外，自己场上的名字带有「武神」的兽战士族怪兽被战斗或者卡的效果破坏的场合，可以作为那1只破坏的怪兽的代替而把这张卡1个超量素材取除。（真实脚本缺陷 YGO312：repfilter/reptg 缺少 not c:IsReason(REASON_REPLACE) 校验，可能对已被代替破坏的卡引发非法的嵌套/链式破坏代替）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(c1855932.reptg)
	e2:SetValue(c1855932.repval)
	c:RegisterEffect(e2)
end
-- e1发动条件：自身以超量召唤方式特殊召唤成功
function c1855932.discon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- e1目标设置：必发效果始终返回 true，并登记从自己卡组顶送5张卡去墓地的操作信息
function c1855932.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记从自己卡组最上面把5张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DECKDES,nil,0,tp,5)
end
-- e1效果处理：从自己卡组最上面把5张卡送去墓地，若自身仍表侧在场且与效果相关联，则按实际送墓的「武神」卡数量×100永久提升自身攻击力
function c1855932.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 以效果原因将自己卡组最上面的5张卡送去墓地
	Duel.DiscardDeck(tp,5,REASON_EFFECT)
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 统计上一步送去墓地的卡片中字段为「武神」（0x88）的卡片数量
		local ct=Duel.GetOperatedGroup():FilterCount(Card.IsSetCard,nil,0x88)
		if ct>0 then
			-- 这张卡的攻击力上升这个效果送去墓地的名字带有「武神」的卡数量×100的数值。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetValue(ct*100)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
			c:RegisterEffect(e1)
		end
	end
end
-- 过滤函数：筛选自己怪兽区表侧表示的「武神」兽战士族怪兽（真实脚本缺陷 YGO312：缺少 and not c:IsReason(REASON_REPLACE) 校验）
function c1855932.repfilter(c,tp)
	return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsSetCard(0x88) and c:IsRace(RACE_BEASTWARRIOR)
end
-- 破坏代替目标函数：检查被破坏卡组中是否有符合 repfilter 的怪兽，若有且玩家选择适用则取除自身1个超量素材并记录被代替的1只怪兽（真实脚本缺陷 YGO312：缺少 not c:IsReason(REASON_REPLACE) 校验，当目标已因破坏代替而破坏时会引发非法的嵌套/链式破坏代替）
function c1855932.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c1855932.repfilter,1,nil,tp) end
	-- 检查自身能否因效果取除1个超量素材，并询问玩家是否适用破坏代替效果
	if e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_EFFECT) and Duel.SelectEffectYesNo(tp,e:GetHandler(),96) then
		e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_EFFECT)
		local g=eg:Filter(c1855932.repfilter,nil,tp)
		if g:GetCount()==1 then
			e:SetLabelObject(g:GetFirst())
		else
			-- 向自己玩家发送提示：请选择要代替破坏的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)  --"请选择要代替破坏的卡"
			local cg=g:Select(tp,1,1,nil)
			e:SetLabelObject(cg:GetFirst())
		end
		return true
	else return false end
end
-- 破坏代替判定值函数：仅对先前通过 SetLabelObject 指定的目标怪兽生效
function c1855932.repval(e,c)
	return c==e:GetLabelObject()
end
