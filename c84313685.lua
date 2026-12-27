--ヴァイロン・テセラクト
-- 效果：
-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的名字带有「大日」的怪兽装备，或者把装备解除以表侧攻击表示特殊召唤。只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，可以从自己墓地选择1只4星以下的名字带有「大日」的怪兽特殊召唤。（1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
function c84313685.initial_effect(c)
	-- 1回合1次，自己的主要阶段时可以当作装备卡使用给自己场上的名字带有「大日」的怪兽装备，
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(84313685,0))  --"变成装备卡"
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c84313685.eqtg)
	e1:SetOperation(c84313685.eqop)
	c:RegisterEffect(e1)
	-- 或者把装备解除以表侧攻击表示特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(84313685,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	-- 检查这张卡是否处于同盟装备状态
	e2:SetCondition(aux.IsUnionState)
	e2:SetTarget(c84313685.sptg)
	e2:SetOperation(c84313685.spop)
	c:RegisterEffect(e2)
	-- （1只怪兽可以装备的同盟最多1张。装备怪兽被破坏的场合，作为代替把这张卡破坏。）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e3:SetCode(EFFECT_DESTROY_SUBSTITUTE)
	-- 检查这张卡是否处于同盟装备状态
	e3:SetCondition(aux.IsUnionState)
	-- 设置代破适用条件：装备怪兽因战斗或效果被破坏时适用代替破坏
	e3:SetValue(aux.UnionReplaceFilter)
	c:RegisterEffect(e3)
	-- 只在这个效果当作装备卡使用的场合，装备怪兽战斗破坏对方怪兽的场合，可以从自己墓地选择1只4星以下的名字带有「大日」的怪兽特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(84313685,2))  --"墓地特殊召唤"
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e4:SetRange(LOCATION_SZONE)
	e4:SetCondition(c84313685.gspcon)
	e4:SetTarget(c84313685.gsptg)
	e4:SetOperation(c84313685.gspop)
	c:RegisterEffect(e4)
	-- （1只怪兽可以装备的同盟最多1张）限制这张卡的同盟装备对象必须是名字带有「大日」的怪兽
	local e5=Effect.CreateEffect(c)
	e5:SetType(EFFECT_TYPE_SINGLE)
	e5:SetCode(EFFECT_UNION_LIMIT)
	e5:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e5:SetValue(c84313685.eqlimit)
	c:RegisterEffect(e5)
end
c84313685.old_union=true
-- 同盟装备限制函数：判定目标怪兽是否为名字带有「大日」的怪兽（注意：未校验控制者是否为己方，与效果④条件缺口叠加）
function c84313685.eqlimit(e,c)
	return c:IsSetCard(0x30)
end
-- 装备目标过滤：表侧表示、名字带有「大日」且当前未装备同盟怪兽（旧同盟规则下最多1张）
function c84313685.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x30) and c:GetUnionCount()==0
end
-- 效果①的发动校验与取对象处理：校验1回合1次标记、魔陷区空位及己方怪兽区存在可装备的其他「大日」怪兽，选择1只并登记装备操作信息
function c84313685.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验 if chkc then 缺少排除自身条件（chkc~=e:GetHandler()），与下方 Duel.IsExistingTarget/Duel.SelectTarget 排除自身不一致。若受暗迁士等转移对象效果影响，可能将装备对象错误转移至本卡自身。应补上 and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c84313685.filter(chkc) end
	-- 发动前提检查：本回合尚未使用过装备/解除效果（flag==0）且自己魔陷区域存在至少1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(84313685)==0 and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己怪兽区域除这张卡自身外是否存在至少1只满足filter的怪兽可成为效果对象
		and Duel.IsExistingTarget(c84313685.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向自己玩家发送提示：请选择要装备的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己从己方怪兽区域选择1只除自身外满足filter的怪兽并设为效果对象
	local g=Duel.SelectTarget(tp,c84313685.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置当前连锁的操作信息：装备所选的1张对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g,1,0,0)
	e:GetHandler():RegisterFlagEffect(84313685,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 效果①的效果处理：确认自身表侧且与效果保持联系，若目标失格则将自身送去墓地，否则将自身装备给目标怪兽并设为同盟状态
function c84313685.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前连锁指定的装备对象怪兽
	local tc=Duel.GetFirstTarget()
	if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
	if not tc:IsRelateToEffect(e) or not c84313685.filter(tc) then
		-- 当目标怪兽不再与效果保持联系或不满足装备条件时，将这张卡以效果原因送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将这张卡作为自己魔陷区的装备卡装备给目标怪兽tc，若装备失败则终止
	if not Duel.Equip(tp,c,tc,false) then return end
	-- 为这张卡添加同盟怪兽装备状态
	aux.SetUnionState(c)
end
-- 效果②的发动校验：检查1回合1次标记、自己怪兽区空位以及自身是否能表侧攻击表示特殊召唤
function c84313685.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前提检查：本回合尚未使用过装备/解除效果（flag==0）且自己怪兽区域存在至少1个空位
	if chk==0 then return e:GetHandler():GetFlagEffect(84313685)==0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_ATTACK) end
	-- 设置当前连锁的操作信息：特殊召唤这张卡自身
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
	e:GetHandler():RegisterFlagEffect(84313685,RESET_EVENT+0x7e0000+RESET_PHASE+PHASE_END,0,1)
end
-- 效果②的效果处理：若自身仍与该效果保持联系，则将自身以表侧攻击表示特殊召唤到自己场上
function c84313685.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将这张卡以表侧攻击表示特殊召唤到自己场上（nocheck=true）
	Duel.SpecialSummon(c,0,tp,tp,true,false,POS_FACEUP_ATTACK)
end
-- 效果④的发动条件：自身处于同盟装备状态，且本次触发战斗破坏的怪兽是自己的装备怪兽
function c84313685.gspcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO398】卡文写明「装备怪兽战斗破坏对方怪兽的场合」，但 eqlimit 未限制控制者且此处仅校验 GetEquipTarget()==eg:GetFirst()，未校验被破坏怪兽或装备怪兽的控制者（如 ec:GetBattleTarget():IsPreviousControler(1-tp) 或 ec:IsControler(tp)）。若装备怪兽控制权转移至对方场上或战斗破坏了己方怪兽，也会误触发苏生效果。
	return aux.IsUnionState(e) and e:GetHandler():GetEquipTarget()==eg:GetFirst()
end
-- 墓地苏生目标过滤：4星以下、名字带有「大日」且可以被自己特殊召唤的怪兽
function c84313685.gfilter(c,e,tp)
	return c:IsLevelBelow(4) and c:IsSetCard(0x30) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果④的发动校验与取对象处理：检查自己怪兽区空位及墓地是否存在满足gfilter的目标，选择1只并登记特殊召唤操作信息
function c84313685.gsptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c84313685.gfilter(chkc,e,tp) end
	-- 发动前提检查：自己怪兽区域存在至少1个空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己墓地是否存在至少1只满足gfilter且可成为效果对象的怪兽
		and Duel.IsExistingTarget(c84313685.gfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向自己玩家发送提示：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从己方墓地选择1只满足gfilter的怪兽并设为效果对象
	local g=Duel.SelectTarget(tp,c84313685.gfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 设置当前连锁的操作信息：特殊召唤所选的1张对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- 效果④的效果处理：获取目标怪兽，若仍与效果保持联系则将其表侧表示特殊召唤到自己场上
function c84313685.gspop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的墓地苏生对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
