--ドイツ
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「他者」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽的攻击力上升2500点。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c57062206.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「他者」装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(57062206,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c57062206.eqtg)
	e1:SetOperation(c57062206.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(57062206,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限定解除装备并特殊召唤的效果仅在本卡处于同盟装备状态时可发动。
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c57062206.sptg)
	e2:SetOperation(c57062206.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽的攻击力上升2500点。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(2500)
	-- 限定攻击力上升2500点的装备效果仅在本卡作为同盟怪兽装备时生效。
	e3:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e3)
	-- 装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限定战斗破坏代替效果仅在本卡作为同盟怪兽装备时生效。
	e5:SetCondition(aux.IsUnionState)
	e5:SetValue(c57062206.repval)
	c:RegisterEffect(e5)
	-- 同盟怪兽装备限制：这张卡只能装备给「他者」(60246171)。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_UNION_LIMIT)
	e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e6:SetValue(c57062206.eqlimit)
	c:RegisterEffect(e6)
end
c57062206.old_union=true
-- 破坏代替判定函数：当破坏原因为战斗破坏(REASON_BATTLE)时返回 true，允许用本卡代替破坏。
function c57062206.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 同盟装备对象限制函数：仅允许装备给卡号为「他者」(60246171)的怪兽。
function c57062206.eqlimit(e,c)
	return c:IsCode(60246171)
end
-- 装备对象过滤函数：要求为表侧表示、卡号为「他者」(60246171)且当前尚未装备同盟怪兽(GetUnionCount()==0)。
function c57062206.filter(c)
	return c:IsFaceup() and c:IsCode(60246171) and c:GetUnionCount()==0
end
-- ①装备效果的发动校验函数：检验本回合未使用过同盟切换标记、魔法与陷阱区有空位，且自己场上存在除自身以外符合条件的「他者」。
function c57062206.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【边界缺陷/YGO304】if chkc 校验缺少 chkc~=e:GetHandler() 自身排除，与下方 Duel.IsExistingTarget/SelectTarget 明确排除 e:GetHandler() 不一致。常规情况下因 filter 限定卡号为「他者」(60246171)不会选到本卡自身；但在极端情况下若本卡被改名为「他者」且未装备同盟，暗迁士等转移对象效果可能将对象转移到本卡自身。建议补充 and chkc~=e:GetHandler() 以保持严格一致。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c57062206.filter(chkc) end
	-- 发动前检查本卡本回合尚未发动过同盟装备/解除效果（标记57062206计数为0），且自己魔法与陷阱区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(57062206)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动前检查自己怪兽区是否存在除本卡自身以外、满足 filter 条件且可成为本效果对象的「他者」。
		and Duel.IsExistingTarget(c57062206.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己发送「请选择要装备的卡」的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在自己怪兽区选择1只除自身以外满足 filter 条件的「他者」作为装备对象。
	local g=Duel.SelectTarget(tp,c57062206.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记操作信息：本效果将对所选的对象怪兽执行装备操作。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(57062206,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- ①装备效果的处理函数：校验本卡仍关联且为表侧表示；若对象失效则将本卡送去墓地，否则将其装备给对象并设置同盟装备状态。
function c57062206.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁中指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c57062206.filter(tc) then
		-- 若对象怪兽已不再与连锁关联或不满足装备条件（如离场、里侧或已有同盟），则把本卡以效果送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将本卡装备给对象怪兽（保持原表侧状态），若装备失败则直接返回。
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为已装备的本卡设置同盟怪兽装备状态标记。
	aux.SetUnionState(c)
end
-- ②解除装备并特殊召唤效果的发动校验函数：检验本回合未使用过同盟切换标记、自己怪兽区有空位且本卡可以表侧攻击表示特殊召唤。
function c57062206.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查本卡本回合尚未发动过同盟装备/解除效果，且自己怪兽区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(57062206)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 登记操作信息：本效果将把这张卡自身特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(57062206,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- ②解除装备并特殊召唤效果的处理函数：若本卡仍与连锁关联，则将其以表侧攻击表示特殊召唤。
function c57062206.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡无视召唤条件（但遵循苏生限制）以表侧攻击表示特殊召唤到自己场上。
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
