--ヴァイロン・ペンタクロ
-- 效果：
-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的名字带有「大日」的怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，可以选择对方场上1张卡破坏。（1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
function c47228077.initial_effect(c)
	-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的名字带有「大日」的怪兽装备（注册怪兽区起动效果e1）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47228077,0))  --"变成装备卡"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c47228077.eqtg)
	e1:SetOperation(c47228077.eqop)
	c:RegisterEffect(e1)
	-- 1回合1次，自己的主要阶段时可以把装备解除以表侧攻击表示特殊召唤（注册魔法与陷阱区起动效果e2）。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47228077,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- e2发动条件：检查本卡是否处于同盟装备状态。
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c47228077.sptg)
	e2:SetOperation(c47228077.spop)
	c:RegisterEffect(e2)
	-- （1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）注册装备怪兽的代替破坏效果e3。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- e3适用条件：仅当本卡处于同盟装备状态时生效。
	e3:SetCondition(aux.IsUnionState)
	-- e3替代过滤函数：仅在战斗或效果破坏时由本卡代替破坏。
	e3:SetValue(aux.UnionReplaceFilter)
	c:RegisterEffect(e3)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，可以选择对方场上1张卡破坏。注册诱发选发效果e4。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(47228077,2))  --"对方场上的1张卡破坏"
	e4:SetCategory(CATEGORY_DESTROY)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c47228077.descon)
	e4:SetTarget(c47228077.destg)
	e4:SetOperation(c47228077.desop)
	c:RegisterEffect(e4)
	-- 注册同盟怪兽装备限制效果e5，不可被无效，限制可装备的对象范围。[关联缺陷/YGO398] eqlimit未限定为自己场上怪兽，配合descon缺失控制者校验会导致破坏己方怪兽时误触发e4。
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_UNION_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c47228077.eqlimit)
	c:RegisterEffect(e5)
end
c47228077.old_union=true
-- 同盟装备限制函数：判定目标怪兽卡名是否含有「大日」（0x30）。[真实缺陷/YGO398] 未限定目标为自己场上怪兽（缺少c:IsControler(e:GetHandlerPlayer())），与卡文“给自己场上的名字带有「大日」的怪兽装备”不符。
function c47228077.eqlimit(e,c)
	return c:IsSetCard(0x30)
end
-- 装备对象筛选函数：筛选表侧表示、卡名含有「大日」（0x30）且当前未装备其他同盟怪兽的卡。
function c47228077.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x30) and c:GetUnionCount()==0
end
-- e1发动目标与对象校验函数：检查发动条件与对象有效性。[真实缺陷/YGO304] chkc分支未排除本卡自身，与IsExistingTarget/SelectTarget排除自身不一致。
function c47228077.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验：检查chkc是否在自己怪兽区且符合filter条件。[真实缺陷/YGO304] 缺少chkc~=e:GetHandler()，与下方IsExistingTarget和SelectTarget排除e:GetHandler()不一致；在暗迁士等转移对象效果影响下可能将装备对象错误转移至本卡自身。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c47228077.filter(chkc) end
	-- 发动检查：确认本回合未使用过同盟装卸效果（FlagEffect为0）且自己魔法与陷阱区有空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(47228077)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动检查：确认自己怪兽区除本卡外存在至少1只符合filter条件的「大日」怪兽。
		and Duel.IsExistingTarget(c47228077.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动者tp发送提示，要求选择要装备的目标怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动者tp从自己怪兽区除本卡外选择1只符合filter条件的「大日」怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c47228077.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：执行装备操作（CATEGORY_EQUIP）。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(47228077,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- e1效果处理函数：确认自身与目标仍有效后将本卡装备给目标怪兽并赋予同盟状态；若目标失效则将本卡送去墓地。
function c47228077.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次发动所指定的装备目标怪兽tc。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c47228077.filter(tc) then
		-- 当目标怪兽不再与效果关联或不再满足filter条件时，以效果将本卡送去墓地。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡以原表示形式作为tp的装备卡装备给目标怪兽tc，失败则返回。
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为已装备的本卡添加同盟状态标志与相关属性。
	aux.SetUnionState(c)
end
-- e2发动目标函数：检查本回合未使用过同盟装卸效果、自己怪兽区有空位且本卡可表侧攻击表示特殊召唤。
function c47228077.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动检查：确认本回合FlagEffect计数为0且自己怪兽区域至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(47228077)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	-- 设置当前连锁的操作信息：特殊召唤本卡（CATEGORY_SPECIAL_SUMMON）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(47228077,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- e2效果处理函数：若本卡仍与效果关联，则将其以表侧攻击表示特殊召唤到自己场上。
function c47228077.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧攻击表示特殊召唤到自己怪兽区域（无视召唤条件但检查苏生限制）。
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- e4发动条件函数：判定本卡处于同盟状态且装备怪兽战斗破坏了怪兽。[真实缺陷/YGO398] 未校验装备怪兽或被破坏怪兽的控制者。
function c47228077.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查本卡处于同盟状态且装备怪兽等于eg中的战破者。[真实缺陷/YGO398] 卡文限定为「战斗破坏对方怪兽」，但此条件仅比对GetEquipTarget()==eg:GetFirst()，且eqlimit未限定自己场上怪兽，未校验ec:IsControler(tp)或ec:GetBattleTarget():IsPreviousControler(1-tp)；控制权转移或装备给对方怪兽后破坏己方怪兽也会误触发。
	return aux.IsUnionState(e) and e:GetHandler():GetEquipTarget()==eg:GetFirst()
end
-- e4发动目标函数：以对方场上1张卡为对象，设置破坏操作信息。
function c47228077.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 发动检查：确认对方场上至少存在1张卡片。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 向发动者tp发送提示，要求选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让发动者tp从对方场上选择1张卡作为破坏对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,1,nil)
	-- 设置当前连锁的操作信息：破坏所选对象卡g（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- e4效果处理函数：若对象卡仍与效果关联则以效果将其破坏。
function c47228077.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次发动所指定的破坏目标卡tc。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果破坏对象卡tc。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
