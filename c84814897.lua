--騎竜
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「暗魔界的战士 暗黑之剑」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽的攻击力·守备力上升900点。可以把装备状态的这张卡作为祭品，装备怪兽在这个回合可以直接攻击对方玩家。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c84814897.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「暗魔界的战士 暗黑之剑」装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84814897,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c84814897.eqtg)
	e1:SetOperation(c84814897.eqop)
	c:RegisterEffect(e1)
	-- 1回合只有1次在自己的主要阶段可以把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84814897,1))  --"解除装备状态表侧攻击表示特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限定该效果仅在「骑龙」处于同盟装备状态时才能发动
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c84814897.sptg)
	e2:SetOperation(c84814897.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽的攻击力上升900点。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(900)
	-- 限定该攻击力上升效果仅在「骑龙」处于同盟装备状态时适用
	e3:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e3)
	-- 只在这个效果当作装备卡使用时，装备怪兽的守备力上升900点。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	e4:SetValue(900)
	-- 限定该守备力上升效果仅在「骑龙」处于同盟装备状态时适用
	e4:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e4)
	-- 可以把装备状态的这张卡作为祭品，装备怪兽在这个回合可以直接攻击对方玩家。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(84814897,2))  --"装备怪兽在这个回合可以直接攻击"
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_SZONE)
	-- 限定该直接攻击赋予效果仅在「骑龙」处于同盟装备状态时才能发动
	e5:SetCondition(aux.IsUnionState)
	e5:SetCost(c84814897.atkcost)
	e5:SetOperation(c84814897.atkop)
	-- 【真实缺陷 YGO400】该起动效果仅赋予装备怪兽本回合直接攻击的能力（无其他附带效果），但未检查当前是否能够进入战斗阶段。按 OCG 裁定（同类如「重装甲列车 铁狼」「E·HERO 冰刃侠」等仅赋予直接攻击的起动效果），在先攻第1回合、被跳过战阶的回合以及主要阶段2均不可空发。正确思路应在 SetCondition 中补充能否进入战斗阶段的判定（如 aux.bpcon 或 Duel.IsAbleToEnterBP()）。
	c:RegisterEffect(e5)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_EQUIP)
	e6:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e6:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限定该战斗破坏代替效果仅在「骑龙」处于同盟装备状态时适用
	e6:SetCondition(aux.IsUnionState)
	e6:SetValue(c84814897.repval)
	c:RegisterEffect(e6)
	-- 给自己的「暗魔界的战士 暗黑之剑」装备（1只怪兽可以装备的同盟最多1张。）
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE)
	e7:SetCode(EFFECT_UNION_LIMIT)
	e7:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e7:SetValue(c84814897.eqlimit)
	c:RegisterEffect(e7)
end
c84814897.old_union=true
-- 代替破坏判定函数：仅当破坏原因包含战斗破坏（REASON_BATTLE）时返回 true
function c84814897.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 同盟装备限制函数：仅允许装备给卡号为 11321183（「暗魔界的战士 暗黑之剑」）的怪兽
function c84814897.eqlimit(e,c)
	return c:IsCode(11321183)
end
-- 过滤函数：表侧表示的「暗魔界的战士 暗黑之剑」，且当前未装备任何同盟怪兽
function c84814897.filter(c)
	return c:IsFaceup() and c:IsCode(11321183) and c:GetUnionCount()==0
end
-- 装备效果的对象与发动处理：校验对象合法性、1回合1次标记及魔法与陷阱区域空位，选择装备目标并登记操作信息（注意第68行缺少排除自身）
function c84814897.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷（边界情况）YGO304】对象转移校验 `if chkc` 缺少 `chkc~=e:GetHandler()`，与同函数下方 `Duel.IsExistingTarget`/`Duel.SelectTarget` 排除自身不一致。若「骑龙」自身卡名被改为「暗魔界的战士 暗黑之剑」（11321183），「暗迁士」等转移对象效果可把目标改为本卡自身；而在 ocgcore 的 field::equip 中因 equip_card==target 直接返回 false，导致效果静默失败而非在转对象阶段被正确禁止。正确写法应在条件中补充 `chkc~=e:GetHandler()`。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c84814897.filter(chkc) end
	-- 检查本回合尚未用过同盟装备/解除效果（无 84814897 标记）且自己魔法与陷阱区域至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(84814897)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区域是否存在自身以外可成为对象的合法「暗魔界的战士 暗黑之剑」
		and Duel.IsExistingTarget(c84814897.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向控制者发送提示消息“请选择要装备的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让控制者选择自己怪兽区域自身以外1只合法的「暗魔界的战士 暗黑之剑」作为对象
	local g=Duel.SelectTarget(tp,c84814897.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置本次连锁的装备操作信息
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(84814897,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果的处理函数：检查自身与对象仍有效且符合条件后，将自身装备给目标怪兽并设置为同盟状态；否则将自身送去墓地
function c84814897.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次连锁指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c84814897.filter(tc) then
		-- 当对象不再有效或不再满足装备条件时，以效果原因（REASON_EFFECT）将自身送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将自身作为装备卡装备给目标怪兽，失败则终止处理
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为自身添加同盟装备状态标记与相关属性
	aux.SetUnionState(c)
end
-- 解除装备特殊召唤效果的发动检查：确认本回合未用过同盟效果、自己怪兽区有空位且自身可以表侧攻击表示特殊召唤
function c84814897.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合尚未用过同盟装备/解除效果且自己怪兽区域至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(84814897)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 向对方提示发动了解除装备特殊召唤效果的描述
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置本次连锁的特殊召唤操作信息，对象为自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(84814897,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备特殊召唤效果的处理函数：若自身仍与效果有关联，则以表侧攻击表示特殊召唤到自己场上
function c84814897.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 无视召唤条件（保留苏生限制检查），将自身以表侧攻击表示特殊召唤至自己场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 直接攻击赋予效果的发动代价：确认可解放后记录当时的装备怪兽并将自身作为代价解放
function c84814897.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 向对方提示发动了直接攻击赋予效果的描述
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 通过 SetTargetCard 记录当前装备怪兽，以便解放离场后在处理时仍能追踪到该怪兽
	Duel.SetTargetCard(e:GetHandler():GetEquipTarget())
	-- 以代价原因（REASON_COST）将自身解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- 直接攻击赋予效果的处理函数：若记录的装备怪兽仍表侧表示且与效果有关联，则赋予其本回合直接攻击能力
function c84814897.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取在代价阶段通过 SetTargetCard 记录的原装备怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 装备怪兽在这个回合可以直接攻击对方玩家。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_DIRECT_ATTACK)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
