--灼岩魔獣
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「冰岩魔兽」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽对对方造成战斗伤害的场合，破坏场上1张表侧表示的魔法或者陷阱卡。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c59364406.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「冰岩魔兽」装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(59364406,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c59364406.eqtg)
	e1:SetOperation(c59364406.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(59364406,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限制仅在作为同盟装备卡装备中的状态（aux.IsUnionState）下才可发动解除装备特殊召唤的效果。
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c59364406.sptg)
	e2:SetOperation(c59364406.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽对对方造成战斗伤害的场合，破坏场上1张表侧表示的魔法或者陷阱卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(59364406,2))  --"破坏"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCode(EVENT_BATTLE_DAMAGE)
	e3:SetCondition(c59364406.descon)
	e3:SetTarget(c59364406.destg)
	e3:SetOperation(c59364406.desop)
	c:RegisterEffect(e3)
	-- 装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e4:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限制仅在作为同盟装备卡装备中的状态下才适用战斗代破效果。
	e4:SetCondition(aux.IsUnionState)
	e4:SetValue(c59364406.repval)
	c:RegisterEffect(e4)
	-- 1只怪兽可以装备的同盟最多1张。（限定这张卡只能装备给「冰岩魔兽」85359414）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_UNION_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c59364406.eqlimit)
	c:RegisterEffect(e5)
end
c59364406.old_union=true
-- 代破判定回调：仅当破坏原因包含战斗破坏（REASON_BATTLE）时返回 true。
function c59364406.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 同盟装备对象限制回调：仅允许装备给卡号为 85359414（「冰岩魔兽」）的怪兽。
function c59364406.eqlimit(e,c)
	return c:IsCode(85359414)
end
-- 装备目标过滤函数：筛选表侧表示、卡名为「冰岩魔兽」且尚未装备同盟怪兽（GetUnionCount()==0）的怪兽。
function c59364406.filter(c)
	return c:IsFaceup() and c:IsCode(85359414) and c:GetUnionCount()==0
end
-- ①装备效果的 target 函数：校验转移对象、检查本回合未用过同盟切换标记及魔陷区有空位，选取1只「冰岩魔兽」作为对象并注册同盟使用标记。
function c59364406.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 YGO304】对象转移校验 if chkc then 缺少 chkc~=e:GetHandler() and 排除自身，与同函数下方 Duel.IsExistingTarget / Duel.SelectTarget 排除自身不一致；若本卡卡名被效果改为「冰岩魔兽」(85359414)，暗迁士等转对象效果可能将装备对象非法转移至本卡自身。应在条件开头补上 chkc~=e:GetHandler() and。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c59364406.filter(chkc) end
	-- 发动前提检查：本卡本回合尚未登记过同盟效果使用标记(59364406)，且自己魔陷区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(59364406)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 确认自己怪兽区存在本卡以外的可装备「冰岩魔兽」作为对象。
		and Duel.IsExistingTarget(c59364406.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向玩家发送'请选择要装备的卡'提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择本卡以外的1只符合条件的「冰岩魔兽」作为对象。
	local g=Duel.SelectTarget(tp,c59364406.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：预计将本卡装备给对象怪兽。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(59364406,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- ①装备效果的 operation 函数：确认自身与对象状态有效，执行装备并设置同盟状态；若对象无效则将自身送去墓地。
function c59364406.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c59364406.filter(tc) then
		-- 若对象已不在场或不再符合装备条件，则将这张卡送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡作为装备卡装备给对象怪兽（保持原表侧状态），失败则返回。
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为这张卡设置同盟怪兽的装备状态标记与相关属性。
	aux.SetUnionState(c)
end
-- ①解除装备特殊召唤效果的 target 函数：检查本回合未用过同盟切换标记、怪兽区有空位且自身可表侧攻击表示特殊召唤。
function c59364406.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：本卡本回合尚未登记过同盟效果使用标记(59364406)，且自己怪兽区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(59364406)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 向对方玩家提示发动的是特殊召唤效果描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 设置当前连锁的操作信息：预计将自身特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(59364406,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- ①解除装备特殊召唤效果的 operation 函数：确认自身仍与效果有关联后将其以表侧攻击表示特殊召唤。
function c59364406.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧攻击表示特殊召唤到自己场上（无视召唤条件）。
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- ③破坏效果的发动条件函数：确认处于同盟状态、对方受到战斗伤害，且造成伤害的是装备怪兽。
function c59364406.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 判定 aux.IsUnionState(e)、受伤害玩家 ep~=tp，且伤害来源怪兽等于装备目标。
	return aux.IsUnionState(e) and ep~=tp and eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- 破坏目标过滤函数：筛选表侧表示的魔法或陷阱卡。
function c59364406.desfilter(c)
	return c:IsFaceup() and c:IsType(TYPE_SPELL+TYPE_TRAP)
end
-- ③破坏效果的 target 函数：因是必发诱发效果，chk==0 直接返回 true；若场上有表侧魔陷则选择1张为对象并设置破坏操作信息。
function c59364406.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and c59364406.desfilter(chkc) end
	if chk==0 then return true end
	-- 向玩家发送'请选择要破坏的卡'提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让玩家从双方场上选择1张表侧表示的魔法或陷阱卡作为破坏对象。
	local g=Duel.SelectTarget(tp,c59364406.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：预计破坏选中的卡片。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- ③破坏效果的 operation 函数：获取对象卡并确认其表侧表示且与效果有关联后将其破坏。
function c59364406.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的破坏对象卡。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 用效果破坏对象卡片。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
