--コイツ
-- 效果：
-- 1回合只有1次，在自己的主要阶段，场上的这张卡可以当作装备卡使用给「彼者」装备，或者把装备解除以表侧攻击表示特殊召唤。装备怪兽的攻击力上升3000点。装备怪兽攻击守备表示的怪兽时，若攻击力超过那个守备力，给与对方基本分那个数值的战斗伤害。（1只怪兽可以装备的同盟最多1张，装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c69456283.initial_effect(c)
	-- 1回合只有1次，在自己的主要阶段，场上的这张卡可以当作装备卡使用给「彼者」装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69456283,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c69456283.eqtg)
	e1:SetOperation(c69456283.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69456283,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限制仅在自身处于同盟装备状态时才能发动该解除装备并特殊召唤的效果
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c69456283.sptg)
	e2:SetOperation(c69456283.spop)
	c:RegisterEffect(e2)
	-- 装备怪兽的攻击力上升3000点。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(3000)
	-- 限制仅在自身处于同盟装备状态时适用该攻击力上升效果
	e3:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e3)
	-- 装备怪兽攻击守备表示的怪兽时，若攻击力超过那个守备力，给与对方基本分那个数值的战斗伤害。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_PIERCE)
	-- 限制仅在自身处于同盟装备状态时适用该贯穿伤害效果
	e4:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e4)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限制仅在自身处于同盟装备状态时适用该代替破坏效果
	e5:SetCondition(aux.IsUnionState)
	e5:SetValue(c69456283.repval)
	c:RegisterEffect(e5)
	-- （1只怪兽可以装备的同盟最多1张，只能给「彼者」装备。）
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_UNION_LIMIT)
	e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e6:SetValue(c69456283.eqlimit)
	c:RegisterEffect(e6)
end
c69456283.old_union=true
-- 判定破坏原因是否包含战斗破坏（REASON_BATTLE），若是则可以由这张卡代替破坏
function c69456283.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 装备对象限制函数：检查目标怪兽的卡名是否为「彼者」（48202661）
function c69456283.eqlimit(e,c)
	return c:IsCode(48202661)
end
-- 装备目标过滤函数：筛选表侧表示、卡名为「彼者」（48202661）且当前未装备同盟怪兽的怪兽
function c69456283.filter(c)
	return c:IsFaceup() and c:IsCode(48202661) and c:GetUnionCount()==0
end
-- e1装备效果的对象检查与选择函数：检查并选择自己场上1只符合条件的「彼者」作为装备对象，同时记录本回合已使用过同盟效果的标识
function c69456283.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷/YGO304】对象转移校验缺少自身排除（应补充 chkc~=e:GetHandler()）。与同函数第61、63行 IsExistingTarget/SelectTarget 排除自身不一致；若本卡自身因效果被视为「彼者」（48202661）且处于怪兽区，暗迁士等转移对象效果可能将装备对象转移至本卡自身，导致不符合同盟装备规则。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c69456283.filter(chkc) end
	-- 发动前检查：确认本回合未使用过此同盟效果（FlagEffect==0）且自己魔法与陷阱区域仍有空位
	if chk==0 then return e:GetHandler():GetFlagEffect(69456283)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动前检查：确认自己怪兽区存在至少1只自身以外的符合条件的「彼者」作为合法对象
		and Duel.IsExistingTarget(c69456283.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动方玩家显示提示信息：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己怪兽区选择1只自身以外符合条件的「彼者」并设为连锁对象
	local g=Duel.SelectTarget(tp,c69456283.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置连锁操作信息：本次效果将执行装备（CATEGORY_EQUIP）操作，目标数量为1
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(69456283,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- e1装备效果的处理函数：校验自身与目标仍有效后，将这张卡作为装备卡装备给目标「彼者」并赋予同盟状态
function c69456283.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c69456283.filter(tc) then
		-- 若装备对象已失去联系或不满足条件，则将这张卡送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将自身作为装备卡装备给目标怪兽（保持原有表示形式），若装备失败则中止处理
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为这张卡设置同盟装备状态标识
	aux.SetUnionState(c)
end
-- e2解除装备特殊召唤效果的发动检查函数：检查本回合未使用过同盟效果、怪兽区有空位且自身可表侧攻击表示特殊召唤
function c69456283.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查：确认本回合未使用过此同盟效果且自己怪兽区至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(69456283)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 设置连锁操作信息：本次效果将把自身特殊召唤（CATEGORY_SPECIAL_SUMMON）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(69456283,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- e2解除装备特殊召唤效果的处理函数：若自身仍与效果有联系，则以表侧攻击表示特殊召唤到自己场上
function c69456283.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将自身以表侧攻击表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
