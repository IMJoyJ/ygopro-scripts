--漆黒の闘龍
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「暗魔界的战士 暗黑之剑」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽的攻击力·守备力上升400点。装备怪兽攻击守备表示的怪兽时，若攻击力超过那个守备力，给与对方那个数值的战斗伤害。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c47415292.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「暗魔界的战士 暗黑之剑」装备（eqtg中if chkc分支漏写chkc~=e:GetHandler()，卡名被改写后转对象效果可能误选本卡自身）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47415292,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c47415292.eqtg)
	e1:SetOperation(c47415292.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47415292,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限定仅在本卡处于同盟装备状态时才能发动解除装备特殊召唤的效果。
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c47415292.sptg)
	e2:SetOperation(c47415292.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽的攻击力上升400点。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(400)
	-- 限定仅在本卡处于同盟装备状态时，攻击力上升400点的装备效果才生效。
	e3:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e3)
	local e4=e3:Clone()
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e4)
	-- 装备怪兽攻击守备表示的怪兽时，若攻击力超过那个守备力，给与对方那个数值的战斗伤害。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetCode(EFFECT_PIERCE)
	-- 限定仅在本卡处于同盟装备状态时，贯穿伤害效果才生效。
	e5:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e5)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_EQUIP)
	e6:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e6:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限定仅在本卡处于同盟装备状态时，代替破坏效果才生效。
	e6:SetCondition(aux.IsUnionState)
	e6:SetValue(c47415292.repval)
	c:RegisterEffect(e6)
	-- （1只怪兽可以装备的同盟最多1张。）限定本卡作为同盟怪兽只能装备给「暗魔界的战士 暗黑之剑」（卡号11321183）。
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE)
	e7:SetCode(EFFECT_UNION_LIMIT)
	e7:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e7:SetValue(c47415292.eqlimit)
	c:RegisterEffect(e7)
end
c47415292.old_union=true
-- 代破条件判定：仅当破坏原因为战斗破坏（REASON_BATTLE）时可用本卡代替破坏。
function c47415292.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 同盟装备对象限制函数：仅允许装备给卡号为11321183（暗魔界的战士 暗黑之剑）的怪兽。
function c47415292.eqlimit(e,c)
	return c:IsCode(11321183)
end
-- 装备目标过滤函数：要求目标为表侧表示、卡号为11321183（暗魔界的战士 暗黑之剑）且当前未装备同盟怪兽（GetUnionCount()==0）。
function c47415292.filter(c)
	return c:IsFaceup() and c:IsCode(11321183) and c:GetUnionCount()==0
end
-- 装备效果的target函数：校验转对象合法性（chkc分支漏写chkc~=e:GetHandler()）以及发动条件（本回合未使用过flag限制、己方魔陷区有空位且己方怪兽区存在可装备目标）。
function c47415292.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】if chkc分支缺少自身排除（chkc~=e:GetHandler()），与下方IsExistingTarget/SelectTarget排除自身不一致；若本卡卡名被效果改为「暗魔界的战士 暗黑之剑」且当前未装备同盟，暗迁士等转对象效果可能将装备对象转移至本卡自身导致逻辑异常。应在chkc分支补上chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c47415292.filter(chkc) end
	-- 检查本卡本回合尚未发动过同盟装卸效果（flag 47415292为0）且己方魔陷区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(47415292)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查己方怪兽区是否存在除本卡自身外至少1只满足filter条件的「暗魔界的战士 暗黑之剑」可作为装备对象。
		and Duel.IsExistingTarget(c47415292.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向玩家tp发送选择提示消息：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家tp在己方怪兽区选择1只除本卡自身外满足filter条件的怪兽作为本次效果的对象。
	local g=Duel.SelectTarget(tp,c47415292.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记本次连锁的操作信息：装备分类，目标为所选的1只怪兽g。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(47415292,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果的operation函数：获取对象怪兽tc，若本卡不再与效果关联或已变里侧则返回；若tc失去关联或不再满足filter则将本卡送去墓地；否则执行装备并赋予同盟状态。
function c47415292.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次效果发动时选取的装备对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c47415292.filter(tc) then
		-- 若对象tc已不再与效果关联或不满足装备条件，按规则将本卡因效果送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将本卡以表侧（保持原表示形式参数false）装备给对象怪兽tc；若装备失败则直接返回。
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为已装备的本卡设置同盟怪兽状态标识（使aux.IsUnionState返回true）。
	aux.SetUnionState(c)
end
-- 特殊召唤效果的target函数：检查本回合未使用过装卸效果、己方怪兽区有空位且本卡可无视召唤条件以表侧攻击表示特殊召唤。
function c47415292.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本卡本回合尚未发动过同盟装卸效果（flag 47415292为0）且己方怪兽区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(47415292)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 登记本次连锁的操作信息：特殊召唤分类，目标为本卡自身1张。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(47415292,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 特殊召唤效果的operation函数：若本卡仍与效果关联，则将其以表侧攻击表示特殊召唤到己方场上。
function c47415292.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡（忽略召唤条件nocheck=true，不忽略苏生限制nolimit=false）以表侧攻击表示特殊召唤到玩家tp场上。
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
