--メタル化寄生生物－ルナタイト
-- 效果：
-- 1回合只有1次，在自己的主要阶段，场上的这张卡可以当作装备卡使用给自己场上的表侧表示怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。装备怪兽不受对方所控制的魔法卡效果的影响。（1只怪兽可以装备的同盟最多1张，装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c7369217.initial_effect(c)
	-- 1回合只有1次，在自己的主要阶段，场上的这张卡可以当作装备卡使用给自己场上的表侧表示怪兽装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(7369217,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c7369217.eqtg)
	e1:SetOperation(c7369217.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(7369217,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限定仅在这张卡处于同盟装备状态（aux.IsUnionState）时才可发动解除装备并特殊召唤的效果。
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c7369217.sptg)
	e2:SetOperation(c7369217.spop)
	c:RegisterEffect(e2)
	-- 装备怪兽不受对方所控制的魔法卡效果的影响。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_IMMUNE_EFFECT)
	-- 限定仅在这张卡处于同盟装备状态时，才赋予装备怪兽对对方魔法卡的抗性。
	e3:SetCondition(aux.IsUnionState)
	e3:SetValue(c7369217.efilter)
	c:RegisterEffect(e3)
	-- 装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限定仅在这张卡处于同盟装备状态时，代破效果才会生效。
	e5:SetCondition(aux.IsUnionState)
	e5:SetValue(c7369217.repval)
	c:RegisterEffect(e5)
	-- （1只怪兽可以装备的同盟最多1张，）通过 EFFECT_UNION_LIMIT 注册本卡作为同盟怪兽的装备限制（设为 1 表示任意表侧表示怪兽均可装备）。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_UNION_LIMIT)
	e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e6:SetValue(1)
	c:RegisterEffect(e6)
end
c7369217.old_union=true
-- 定义战斗破坏代替条件函数：判定破坏原因是否包含战斗破坏（REASON_BATTLE）。
function c7369217.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 定义装备目标筛选函数：表侧表示且当前未装备同盟卡的怪兽。
function c7369217.filter(c)
	return c:IsFaceup() and c:GetUnionCount()==0
end
-- 定义装备效果的目标处理函数：校验/选择自己场上除本卡外 1 只可装备同盟的表侧表示怪兽，并打上本回合使用标记（【缺陷提醒】第 51 行 chkc 校验漏写排除自身）。
function c7369217.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 / YGO304】对象转移校验缺少排除本卡自身（chkc~=e:GetHandler()），与同函数 Duel.IsExistingTarget/Duel.SelectTarget 排除自身不一致；若暗迁士等转移效果对象将目标重定为本卡自身，会导致校验误放行。应改为 if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c7369217.filter(chkc) and chkc~=e:GetHandler() end。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c7369217.filter(chkc) end
	-- 发动前检查：确认本卡本回合尚未发动过同盟装备/解除效果（GetFlagEffect==0）且自己魔法与陷阱区至少有 1 个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(7369217)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动前检查：确认自己怪兽区存在至少 1 只除本卡自身外满足 filter 条件的怪兽。
		and Duel.IsExistingTarget(c7369217.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己玩家发送选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在自己怪兽区选择 1 只除本卡自身外的表侧表示怪兽作为装备对象。
	local g=Duel.SelectTarget(tp,c7369217.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记当前连锁将执行装备（CATEGORY_EQUIP）的操作信息，目标为选中的怪兽 g。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(7369217,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 定义装备效果的实际处理函数：检查本卡与目标状态，若有效则装备并赋予同盟状态，否则送去墓地。
function c7369217.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的唯一对象怪兽 tc。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c7369217.filter(tc) then
		-- 当对象怪兽已不再有效或不再满足 filter 条件时，将本卡以效果送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将本卡作为装备卡装备给目标怪兽 tc，失败则返回。
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为已成功装备的本卡设置同盟怪兽状态（aux.SetUnionState）。
	aux.SetUnionState(c)
end
-- 定义解除装备特召效果的目标处理函数：检查本回合使用标记、怪兽区空位以及本卡能否表侧攻击表示特殊召唤。
function c7369217.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认本卡本回合尚未发动过同盟装备/解除效果且自己怪兽区至少有 1 个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(7369217)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 登记当前连锁将特殊召唤本卡自身的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(7369217,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 定义解除装备特召效果的实际处理函数：将本卡以表侧攻击表示特殊召唤回自己场上。
function c7369217.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧攻击表示特殊召唤到自己场上（无视召唤条件）。
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 定义免疫效果过滤函数：仅免疫对方控制/拥有（te:GetOwnerPlayer()~=e:GetHandlerPlayer()）的魔法卡效果（TYPE_SPELL）。
function c7369217.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActiveType(TYPE_SPELL)
end
