--メタル化寄生生物－ソルタイト
-- 效果：
-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽不会成为对方的效果怪兽的效果的对象，不会被对方的效果怪兽的效果破坏。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c87564935.initial_effect(c)
	-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的怪兽装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(87564935,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c87564935.eqtg)
	e1:SetOperation(c87564935.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(87564935,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限制仅在此卡处于同盟装备状态时才能发动解除装备特殊召唤效果
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c87564935.sptg)
	e2:SetOperation(c87564935.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽不会成为对方的效果怪兽的效果的对象
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	-- 限制仅在此卡处于同盟装备状态时才适用不会成为对象抗性
	e3:SetCondition(aux.IsUnionState)
	e3:SetValue(c87564935.efilter1)
	c:RegisterEffect(e3)
	-- （只在这个效果当作装备卡使用的场合，装备怪兽）不会被对方的效果怪兽的效果破坏
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 限制仅在此卡处于同盟装备状态时才适用不会被效果破坏抗性
	e4:SetCondition(aux.IsUnionState)
	e4:SetValue(c87564935.efilter2)
	c:RegisterEffect(e4)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_EQUIP)
	e5:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e5:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限制仅在此卡处于同盟装备状态时才适用代替战斗破坏效果
	e5:SetCondition(aux.IsUnionState)
	e5:SetValue(c87564935.repval)
	c:RegisterEffect(e5)
	-- （1只怪兽可以装备的同盟最多1张。）设置同盟装备限制为任意怪兽均可装备
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_SINGLE)
	e6:SetCode(EFFECT_UNION_LIMIT)
	e6:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e6:SetValue(1)
	c:RegisterEffect(e6)
end
c87564935.old_union=true
-- 判定破坏原因是否包含战斗破坏（REASON_BATTLE），作为代替破坏的触发条件
function c87564935.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 过滤条件：表侧表示且当前未装备同盟怪兽（GetUnionCount()==0）
function c87564935.filter(c)
	return c:IsFaceup() and c:GetUnionCount()==0
end
-- 装备效果的Target函数，检查发动条件、处理对象转移校验并选取装备目标
function c87564935.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷 YGO304】对象转移校验 `if chkc then` 漏写了排除自身条件（chkc~=e:GetHandler()），与下方 IsExistingTarget/SelectTarget 排除自身不一致；若对方连锁发动暗迁士等转移对象的效果，理论上可能将装备目标转移至本卡自身，正确写法应补充 `and chkc~=e:GetHandler()`
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c87564935.filter(chkc) end
	-- 检查发动条件：本回合未使用过此同盟标识效果且自己魔法与陷阱区至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(87564935)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己主要怪兽区是否存在至少1张满足filter条件且不是本卡自身的怪兽
		and Duel.IsExistingTarget(c87564935.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向控制者tp发送选择装备对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让控制者tp从自己主要怪兽区选择1张满足filter且不是本卡自身的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c87564935.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：将选中的目标卡作为CATEGORY_EQUIP处理
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(87564935,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果的Operation函数，验证关系后执行装备并赋予同盟状态，否则送墓
function c87564935.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的装备对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c87564935.filter(tc) then
		-- 若对象卡失去关联或不再满足条件，将本卡因效果送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 以保持原本表示形式的方式（up=false）将本卡装备给tc，失败则直接返回
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为本卡设置同盟装备状态标记（aux.SetUnionState）
	aux.SetUnionState(c)
end
-- 解除装备特殊召唤效果的Target函数，检查次数限制、怪兽区空位及能否特召
function c87564935.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合未使用过此同盟标识效果且自己主要怪兽区有至少1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(87564935)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 设置当前连锁的操作信息：将本卡作为CATEGORY_SPECIAL_SUMMON处理
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(87564935,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备特殊召唤效果的Operation函数，将本卡以表侧攻击表示特殊召唤
function c87564935.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡无视召唤条件但遵循苏生限制地以表侧攻击表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 不会成为对象的值函数：对方发动的怪兽效果（rp~=控制者且为TYPE_MONSTER）
function c87564935.efilter1(e,re,rp)
	return rp==1-e:GetHandlerPlayer() and re:IsActiveType(TYPE_MONSTER)
end
-- 不会被效果破坏的值函数：对方的怪兽效果（拥有者~=控制者且为TYPE_MONSTER）
function c87564935.efilter2(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer() and te:IsActiveType(TYPE_MONSTER)
end
