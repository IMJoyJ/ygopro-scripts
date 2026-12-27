--セコンド・ゴブリン
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「巨大兽人」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽的表示形式1回合只有1次可以变更。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c19086954.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「巨大兽人」装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(19086954,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c19086954.eqtg)
	e1:SetOperation(c19086954.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。（使用本卡同一回合限1次的FlagEffect与装备效果共用次数）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(19086954,1))  --"解除装备状态表侧攻击表示特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 检查本卡是否处于同盟装备状态。
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c19086954.sptg)
	e2:SetOperation(c19086954.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽的表示形式1回合只有1次可以变更。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(19086954,2))  --"改变装备怪兽的表示形式"
	e3:SetCategory(CATEGORY_POSITION)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	-- 检查本卡是否处于同盟装备状态。
	e3:SetCondition(aux.IsUnionState)
	e3:SetTarget(c19086954.postg)
	e3:SetOperation(c19086954.posop)
	c:RegisterEffect(e3)
	-- 装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 检查本卡是否处于同盟装备状态。
	e5:SetCondition(aux.IsUnionState)
	e5:SetValue(c19086954.repval)
	c:RegisterEffect(e5)
	-- 定义同盟装备限制：只能装备给卡名为「巨大兽人」(73698349)的怪兽。
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_UNION_LIMIT)
	e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e6:SetValue(c19086954.eqlimit)
	c:RegisterEffect(e6)
end
c19086954.old_union=true
-- 定义代替破坏判断函数：仅在战斗破坏（REASON_BATTLE）时适用代替破坏。
function c19086954.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 定义同盟装备目标条件函数：仅限卡号为73698349（巨大兽人）的怪兽。
function c19086954.eqlimit(e,c)
	return c:IsCode(73698349)
end
-- 定义装备目标过滤函数：表侧表示的「巨大兽人」且当前未装备同盟怪兽。
function c19086954.filter(c)
	return c:IsFaceup() and c:IsCode(73698349) and c:GetUnionCount()==0
end
-- 装备效果目标函数：处理对象转移校验、检查同盟次数标记与魔陷区空位，选择1只自己的巨大兽人并标记本回合已使用同盟效果。（注：第58行 chkc 校验缺少排除自身，详见该行诊断说明）
function c19086954.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：检查新对象是否在自己主要怪兽区且满足 filter 条件。（真实缺陷 YGO304：缺少 chkc~=e:GetHandler() 排除自身，与第60/62行 IsExistingTarget/SelectTarget 排除自身不一致；若遭遇暗迁士等转移对象效果且本卡因改名等条件满足 filter，可能将装备对象错误转移至本卡自身，应补加 chkc~=e:GetHandler()）
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c19086954.filter(chkc) end
	-- 检查本卡本回合尚未发动过装备/解除装备的同盟效果（FlagEffect==0）且自己魔陷区有空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(19086954)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己主要怪兽区是否存在至少1只本卡以外的符合 filter 条件的怪兽。
		and Duel.IsExistingTarget(c19086954.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向控制者发送选择提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让控制者选择自己主要怪兽区1只本卡以外符合条件的怪兽作为对象。
	local g=Duel.SelectTarget(tp,c19086954.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：装备目标怪兽g。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(19086954,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果处理函数：检查本卡与对象是否有效，无效则将本卡送去墓地；有效则作为装备卡装备并赋予同盟状态。
function c19086954.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c19086954.filter(tc) then
		-- 若对象不再与效果有联系或不再符合条件，则将本卡因效果送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为装备卡装备给对象怪兽（不改变表示形式），若失败则结束处理。
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 调用 aux.SetUnionState(c) 为本卡赋予同盟装备状态标记。
	aux.SetUnionState(c)
end
-- 解除装备特殊召唤效果的目标函数：检查本回合尚未发动过装备/解除装备效果、自己怪兽区有空位且本卡可以表侧攻击表示特殊召唤。
function c19086954.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本卡本回合尚未发动过同盟切换效果（FlagEffect==0）且自己主要怪兽区有空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(19086954)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 向对方提示控制者选择了“解除装备状态表侧攻击表示特殊召唤”效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置当前连锁的操作信息：特殊召唤本卡自身。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(19086954,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备特殊召唤效果的处理函数：若本卡仍与效果有联系，则表侧攻击表示特殊召唤。
function c19086954.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧攻击表示特殊召唤至自己场上。
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 变更表示形式效果的目标函数：提示对方并设置变更装备怪兽表示形式的操作信息。
function c19086954.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 向对方提示控制者选择了“改变装备怪兽的表示形式”效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置当前连锁的操作信息：变更本卡当前装备怪兽的表示形式。
	Duel.SetOperationInfo(0,CATEGORY_POSITION,e:GetHandler():GetEquipTarget(),1,0,0)
end
-- 变更表示形式效果的处理函数：若本卡仍与效果有联系，则将装备怪兽在表侧攻击表示与表侧守备表示间切换。
function c19086954.posop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将装备怪兽从表侧攻击变为表侧守备，或从表侧守备变为表侧攻击。
		Duel.ChangePosition(c:GetEquipTarget(),POS_FACEUP_DEFENSE,0,POS_FACEUP_ATTACK,0)
	end
end
