--アーマー・ブレイカー
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己场上的战士族怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽给与对方基本分战斗伤害时，场上存在的1张卡破坏。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c87798440.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己场上的战士族怪兽装备
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(87798440,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c87798440.eqtg)
	e1:SetOperation(c87798440.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(87798440,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限制仅在此卡处于同盟装备状态时才能发动解除装备特殊召唤效果
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c87798440.sptg)
	e2:SetOperation(c87798440.spop)
	c:RegisterEffect(e2)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限制仅在此卡处于同盟装备状态时才适用代替战斗破坏效果
	e3:SetCondition(aux.IsUnionState)
	e3:SetValue(c87798440.repval)
	c:RegisterEffect(e3)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽给与对方基本分战斗伤害时，场上存在的1张卡破坏。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(87798440,2))  --"破坏"
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_BATTLE_DAMAGE)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c87798440.descon)
	e4:SetTarget(c87798440.destg)
	e4:SetOperation(c87798440.desop)
	c:RegisterEffect(e4)
	-- 设置同盟装备限制为战士族怪兽（RACE_WARRIOR）
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_UNION_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c87798440.eqlimit)
	c:RegisterEffect(e5)
end
c87798440.old_union=true
-- 判定破坏原因是否包含战斗破坏（REASON_BATTLE），作为代替破坏的触发条件
function c87798440.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 同盟装备限制判断函数：仅限战士族怪兽
function c87798440.eqlimit(e,c)
	return c:IsRace(RACE_WARRIOR)
end
-- 装备对象过滤函数：表侧表示、战士族且当前未装备同盟怪兽（GetUnionCount()==0）
function c87798440.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_WARRIOR) and c:GetUnionCount()==0
end
-- 装备效果的Target函数，检查发动条件、处理对象转移校验并选取装备目标
function c87798440.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷 YGO304】对象转移校验 `if chkc then` 漏写了排除自身条件（chkc~=e:GetHandler()），与下方 IsExistingTarget/SelectTarget 排除自身不一致；若对方连锁发动暗迁士等转移对象的效果，理论上可能将装备目标转移至本卡自身，正确写法应补充 `and chkc~=e:GetHandler()`
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c87798440.filter(chkc) end
	-- 检查发动条件：本回合未使用过此同盟标识效果且自己魔法与陷阱区至少有1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(87798440)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己主要怪兽区是否存在至少1张满足filter条件且不是本卡自身的战士族怪兽
		and Duel.IsExistingTarget(c87798440.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向控制者tp发送选择装备对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让控制者tp从自己主要怪兽区选择1张满足filter且不是本卡自身的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,c87798440.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：将选中的目标卡作为CATEGORY_EQUIP处理
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(87798440,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果的Operation函数，验证关系后执行装备并赋予同盟状态，否则送墓
function c87798440.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的装备对象怪兽tc
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c87798440.filter(tc) then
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
function c87798440.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本回合未使用过此同盟标识效果且自己主要怪兽区有至少1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(87798440)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 设置当前连锁的操作信息：将本卡作为CATEGORY_SPECIAL_SUMMON处理
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(87798440,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 解除装备特殊召唤效果的Operation函数，将本卡以表侧攻击表示特殊召唤
function c87798440.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡无视召唤条件但遵循苏生限制地以表侧攻击表示特殊召唤到自己场上
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 破坏效果的发动条件：对方受到战斗伤害、造成伤害的怪兽是装备怪兽且本卡处于同盟状态
function c87798440.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 校验ep~=tp、装备怪兽等于eg:GetFirst()且aux.IsUnionState(e)为真
	return ep~=tp and e:GetHandler():GetEquipTarget()==eg:GetFirst() and aux.IsUnionState(e)
end
-- 破坏效果的Target函数：校验转移对象并选择场上1张卡作为破坏对象
function c87798440.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	if chk==0 then return true end
	-- 向控制者tp发送选择破坏对象的提示信息
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让控制者tp从双方场上选择1张卡作为破坏对象
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：将选中的卡作为CATEGORY_DESTROY处理
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,g:GetCount(),0,0)
end
-- 破坏效果的Operation函数：确认对象仍关联效果后将其破坏
function c87798440.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的破坏对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 以效果原因破坏选中的目标卡tc
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
