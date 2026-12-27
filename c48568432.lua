--トライゴン
-- 效果：
-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的机械族怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，从自己墓地选择1只机械族·光属性·4星以下的怪兽特殊召唤。（1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
function c48568432.initial_effect(c)
	-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的机械族怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(48568432,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c48568432.eqtg)
	e1:SetOperation(c48568432.eqop)
	c:RegisterEffect(e1)
	-- 或者（1回合1次，自己的主要阶段时）把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(48568432,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 条件检查：仅当这张卡处于同盟装备状态时才能发动解除装备并特殊召唤的效果
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c48568432.sptg)
	e2:SetOperation(c48568432.spop)
	c:RegisterEffect(e2)
	-- （1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 条件检查：仅当这张卡处于同盟装备状态时才提供代替破坏效果
	e3:SetCondition(aux.IsUnionState)
	-- 替代破坏过滤函数：仅在装备怪兽将被战斗或效果破坏时由这张卡代替破坏
	e3:SetValue(aux.UnionReplaceFilter)
	c:RegisterEffect(e3)
	-- 仅可作为同盟装备给机械族怪兽
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_UNION_LIMIT)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetValue(c48568432.eqlimit)
	c:RegisterEffect(e4)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，从自己墓地选择1只机械族·光属性·4星以下的怪兽特殊召唤。（注：spcon2未校验被破坏怪兽是否为对方怪兽，详见第87行诊断）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(48568432,2))
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_TRIGGER_F+EFFECT_TYPE_FIELD)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCode(EVENT_BATTLE_DESTROYING)
	e5:SetCondition(c48568432.spcon2)
	e5:SetTarget(c48568432.sptg2)
	e5:SetOperation(c48568432.spop2)
	c:RegisterEffect(e5)
end
c48568432.old_union=true
-- 同盟装备限制函数：仅允许机械族怪兽装备此卡
function c48568432.eqlimit(e,c)
	return c:IsRace(RACE_MACHINE)
end
-- 装备对象过滤器：筛选表侧表示、机械族且当前未装备同盟怪兽的怪兽
function c48568432.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_MACHINE) and c:GetUnionCount()==0
end
-- ①装备效果的对象处理函数：校验chkc合法性、确认本回合未使用过同盟装卸效果、魔陷区有空位并选择除自身外的自己场上机械族怪兽
function c48568432.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 / YGO304】对象转移校验 `if chkc then` 漏写了自身排除条件（`chkc~=e:GetHandler()`），而同函数第58行与第60行的 IsExistingTarget / SelectTarget 均排除了 `e:GetHandler()`。实际影响：暗迁士等转移对象效果可能将装备对象转移至三角火龙自身，与原选对象范围不一致。正确思路：补充 `and chkc~=e:GetHandler()`
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c48568432.filter(chkc) end
	-- 检查这张卡本回合是否未通过FlagEffect标记使用过装卸效果，且自己魔陷区至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(48568432)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 并且检查自己怪兽区是否存在至少1只除这张卡自身以外的符合装备条件的机械族怪兽
		and Duel.IsExistingTarget(c48568432.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家选择要装备的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只除这张卡自身以外的符合条件怪兽作为装备对象
	local g=Duel.SelectTarget(tp,c48568432.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置操作信息：执行装备操作（指向对象怪兽g）
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(48568432,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- ①装备效果的效果处理函数：若自身失联或里侧则结束；若对象失联或不满足条件则将自身送墓；否则装备并设为同盟状态
function c48568432.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c48568432.filter(tc) then
		-- 当对象怪兽不再与效果关联或不满足装备条件时，将这张卡自身以效果送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 尝试将这张卡装备给对象怪兽tc（保持表侧），失败则直接返回
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为这张卡设置同盟装备状态标志
	aux.SetUnionState(c)
end
-- ②解除装备效果的目标检查函数：检查本回合未使用过装卸效果、自己怪兽区有空位且自身可表侧攻击表示特殊召唤
function c48568432.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查这张卡本回合是否未使用过装卸效果且自己怪兽区至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(48568432)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	-- 设置操作信息：将这张卡自身特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(48568432,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- ②解除装备效果的效果处理函数：确认自身仍与效果关联后以表侧攻击表示特殊召唤到自己怪兽区
function c48568432.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡自身以表侧攻击表示特殊召唤到自己怪兽区（无视召唤条件参数为true）
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- ⑤效果的发动条件函数：检查处于同盟状态且装备怪兽在EVENT_BATTLE_DESTROYING事件中（存在缺陷，见第87行）
function c48568432.spcon2(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷 / YGO398】卡文写明「装备怪兽战斗破坏对方怪兽的场合」，但 `eqlimit` 未限定仅装备给己方怪兽，且此处仅判断 `aux.IsUnionState(e) and eg:GetFirst()==e:GetHandler():GetEquipTarget()`，未校验被战斗破坏怪兽的控制者（如 `ec:GetBattleTarget():IsPreviousControler(1-tp)` 或 `ec:IsControler(tp)`）。实际影响：装备怪兽控制权转移给对方后破坏己方（tp）怪兽，或装备给对方机械族怪兽时，会误触发墓地特召效果。正确思路：取出 `ec=e:GetHandler():GetEquipTarget()` 与被破坏怪兽 `bc=ec:GetBattleTarget()`，校验 `bc` 为对方原控制怪兽（`bc:IsPreviousControler(1-tp)`）且 `eg:IsContains(ec)`
	return aux.IsUnionState(e) and eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- ⑤效果的特殊召唤过滤器：筛选4星以下、机械族、光属性且可特殊召唤的怪兽
function c48568432.spfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsRace(RACE_MACHINE) and c:IsAttribute(ATTRIBUTE_LIGHT)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ⑤效果的对象处理函数（必发）：校验chkc合法性、从自己墓地选择1只4星以下光属性机械族怪兽作为对象并设置操作信息
function c48568432.sptg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c48568432.spfilter(chkc,e,tp) end
	if chk==0 then return true end
	-- 提示玩家选择要特殊召唤的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己墓地选择1只4星以下光属性机械族怪兽作为对象
	local g=Duel.SelectTarget(tp,c48568432.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置操作信息：将对象怪兽g特殊召唤
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ⑤效果的效果处理函数：确认对象仍与效果关联后将其以表侧表示特殊召唤到自己怪兽区
function c48568432.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己怪兽区
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
