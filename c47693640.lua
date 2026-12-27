--ゾンビタイガー
-- 效果：
-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「腐朽的武将」装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用时，装备怪兽的攻击力·守备力上升500点。装备怪兽每次战斗破坏对方怪兽时，对方随机丢弃1张手卡。（1只怪兽可以装备的同盟最多1张。装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
function c47693640.initial_effect(c)
	-- 1回合只有1次在自己的主要阶段可以当作装备卡使用给自己的「腐朽的武将」装备（eqtg中if chkc分支漏写chkc~=e:GetHandler()，见id 16）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47693640,0))  --"装备"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c47693640.eqtg)
	e1:SetOperation(c47693640.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(47693640,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 限定仅在本卡处于同盟装备状态时才能发动解除装备特殊召唤的效果。
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c47693640.sptg)
	e2:SetOperation(c47693640.spop)
	c:RegisterEffect(e2)
	-- 只在这个效果当作装备卡使用时，装备怪兽的攻击力上升500点。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(500)
	-- 限定仅在本卡处于同盟装备状态时，攻击力上升500点的装备效果才生效。
	e3:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e3)
	-- 只在这个效果当作装备卡使用时，装备怪兽的守备力上升500点。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	e4:SetValue(500)
	-- 限定仅在本卡处于同盟装备状态时，守备力上升500点的装备效果才生效。
	e4:SetCondition(aux.IsUnionState)
	c:RegisterEffect(e4)
	-- 装备怪兽每次战斗破坏对方怪兽时，对方随机丢弃1张手卡（缺陷：hdcon未校验被破坏怪兽/装备怪兽的控制者，见id 34）。
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(47693640,2))  --"手牌丢弃"
	e5:SetCategory(CATEGORY_HANDES_OPPO)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCode(EVENT_BATTLE_DESTROYING)
	e5:SetCondition(c47693640.hdcon)
	e5:SetTarget(c47693640.hdtg)
	e5:SetOperation(c47693640.hdop)
	c:RegisterEffect(e5)
	-- （装备怪兽被战斗破坏的场合，作为代替把这张卡破坏。）
	local e6=Effect.CreateEffect(c)
	e6:SetType(EFFECT_TYPE_EQUIP)
	e6:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e6:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 限定仅在本卡处于同盟装备状态时，代替破坏效果才生效。
	e6:SetCondition(aux.IsUnionState)
	e6:SetValue(c47693640.repval)
	c:RegisterEffect(e6)
	-- （1只怪兽可以装备的同盟最多1张。）限定本卡作为同盟怪兽只能装备给「腐朽的武将」（卡号10209545）。
	local e7=Effect.CreateEffect(c)
	e7:SetType(EFFECT_TYPE_SINGLE)
	e7:SetCode(EFFECT_UNION_LIMIT)
	e7:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e7:SetValue(c47693640.eqlimit)
	c:RegisterEffect(e7)
end
c47693640.old_union=true
-- 代破条件判定：仅当破坏原因为战斗破坏（REASON_BATTLE）时可用本卡代替破坏。
function c47693640.repval(e,re,r,rp)
	return bit.band(r,REASON_BATTLE)~=0
end
-- 同盟装备对象限制函数：仅允许装备给卡号为10209545（腐朽的武将）的怪兽。
function c47693640.eqlimit(e,c)
	return c:IsCode(10209545)
end
-- 装备目标过滤函数：要求目标为表侧表示、卡号为10209545（腐朽的武将）且当前未装备同盟怪兽（GetUnionCount()==0）。
function c47693640.filter(c)
	return c:IsFaceup() and c:IsCode(10209545) and c:GetUnionCount()==0
end
-- 装备效果的target函数：校验转对象合法性（漏写chkc~=e:GetHandler()）以及发动条件（flag限制、己方魔陷区空位及可装备对象）。
function c47693640.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷/YGO304】if chkc分支缺少自身排除（chkc~=e:GetHandler()），与下方IsExistingTarget/SelectTarget排除自身不一致；若本卡卡名被改为「腐朽的武将」且当前未装备同盟，暗迁士等转对象效果可能将装备对象转移至本卡自身导致异常。应在chkc分支补上chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c47693640.filter(chkc) end
	-- 检查本卡本回合尚未发动过同盟装卸效果（flag 47693640为0）且己方魔陷区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(47693640)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查己方怪兽区是否存在除本卡自身外至少1只满足filter条件的「腐朽的武将」可作为装备对象。
		and Duel.IsExistingTarget(c47693640.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向玩家tp发送选择提示消息：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家tp在己方怪兽区选择1只除本卡自身外满足filter条件的怪兽作为本次效果的对象。
	local g=Duel.SelectTarget(tp,c47693640.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 登记本次连锁的操作信息：装备分类，目标为所选的1只怪兽g。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(47693640,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 装备效果的operation函数：获取对象怪兽tc，若本卡失去关联或变里侧则返回；若tc失去关联或不再满足filter则将本卡送去墓地；否则执行装备并赋予同盟状态。
function c47693640.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取本次效果发动时选取的装备对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c47693640.filter(tc) then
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
function c47693640.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查本卡本回合尚未发动过同盟装卸效果（flag 47693640为0）且己方怪兽区至少有1个空位。
	if chk==0 then return e:GetHandler():GetFlagEffect(47693640)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,true,false,POS_FACEUP_ATTACK) end
	-- 向对方提示玩家tp发动了本卡的特殊召唤效果。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
	-- 登记本次连锁的操作信息：特殊召唤分类，目标为本卡自身1张。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(47693640,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 特殊召唤效果的operation函数：若本卡仍与效果关联，则将其以表侧攻击表示特殊召唤到己方场上。
function c47693640.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡（忽略召唤条件nocheck=true，不忽略苏生限制nolimit=false）以表侧攻击表示特殊召唤到玩家tp场上。
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 随机弃牌效果的condition函数：检查本卡处于同盟状态且战斗破坏怪兽事件eg的首个对象为装备怪兽（缺陷：未限定对方怪兽，见id 34）。
function c47693640.hdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【真实缺陷/YGO398】卡文明确写着「战斗破坏对方怪兽」，但eqlimit未限定装备对象必须为己方怪兽，且此处仅判断eg:GetFirst()==e:GetHandler():GetEquipTarget()，未校验被破坏怪兽或装备怪兽的控制者；若装备怪兽控制权转移给对方后战斗破坏己方怪兽，本效果仍会误触发令对方弃牌。应补充对战斗破坏对象控制者的校验（如local ec=e:GetHandler():GetEquipTarget()并判断ec:IsControler(tp)或被破坏怪兽ec:GetBattleTarget():IsPreviousControler(1-tp)）。
	return aux.IsUnionState(e) and eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- 随机弃牌效果的target函数：必发效果（chk==0固定返回true），登记让对方丢弃1张手卡的操作信息。
function c47693640.hdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 登记本次连锁的操作信息：对方弃牌分类（CATEGORY_HANDES_OPPO），让对方（1-tp）丢弃1张手卡。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_OPPO,nil,0,1-tp,1)
end
-- 随机弃牌效果的operation函数：获取对方手卡组，若非空则随机选择1张因效果丢弃。
function c47693640.hdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方（1-tp）手卡中的所有卡片组成卡片组g。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g:GetCount()==0 then return end
	local sg=g:RandomSelect(1-tp,1)
	-- 将随机选出的1张对方手卡sg以丢弃且为效果的原因（REASON_DISCARD+REASON_EFFECT）送去墓地。
	Duel.SendtoGrave(sg,REASON_DISCARD+REASON_EFFECT)
end
