--SPYRAL GEAR－エクストラアームズ
-- 效果：
-- 「秘旋谍-花公子」才能装备。
-- ①：装备怪兽的攻击力上升1000。
-- ②：装备怪兽战斗破坏对方怪兽的场合才能发动。选对方场上1张卡，那张卡和破坏的怪兽除外。
-- ③：场上的表侧表示的这张卡被破坏送去墓地时，以自己墓地1只「秘旋谍-花公子」为对象才能发动。那只怪兽特殊召唤。
function c73828446.initial_effect(c)
	-- 「秘旋谍-花公子」才能装备。创建并注册装备魔法卡的发动效果，取双方怪兽区1只表侧表示「秘旋谍-花公子」为对象并将其装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c73828446.target)
	e1:SetOperation(c73828446.operation)
	c:RegisterEffect(e1)
	-- ①：装备怪兽的攻击力上升1000。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(1000)
	c:RegisterEffect(e2)
	-- 「秘旋谍-花公子」才能装备。注册装备对象限制效果，仅允许装备于卡号41091257「秘旋谍-花公子」。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_EQUIP_LIMIT)
	e3:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e3:SetValue(c73828446.eqlimit)
	c:RegisterEffect(e3)
	-- ②：装备怪兽战斗破坏对方怪兽的场合才能发动。选对方场上1张卡，那张卡和破坏的怪兽除外。注意：本效果误设了EFFECT_FLAG_PLAYER_TARGET，且rmcon存在漏校验控制者的缺陷。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(73828446,0))
	e4:SetCategory(CATEGORY_REMOVE)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_BATTLE_DESTROYING)
	e4:SetRange(LOCATION_SZONE)
	e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e4:SetCondition(c73828446.rmcon)
	e4:SetTarget(c73828446.rmtg)
	e4:SetOperation(c73828446.rmop)
	c:RegisterEffect(e4)
	-- ③：场上的表侧表示的这张卡被破坏送去墓地时，以自己墓地1只「秘旋谍-花公子」为对象才能发动。那只怪兽特殊召唤。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetDescription(aux.Stringid(73828446,1))
	e5:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e5:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e5:SetCode(EVENT_TO_GRAVE)
	e5:SetCondition(c73828446.spcon)
	e5:SetTarget(c73828446.sptg)
	e5:SetOperation(c73828446.spop)
	c:RegisterEffect(e5)
end
-- 装备对象限制函数：仅允许装备于卡号为41091257（「秘旋谍-花公子」）的怪兽（未限定仅限自己场上）。
function c73828446.eqlimit(e,c)
	return c:IsCode(41091257)
end
-- 装备对象过滤函数：要求为表侧表示的「秘旋谍-花公子」。
function c73828446.filter(c)
	return c:IsFaceup() and c:IsCode(41091257)
end
-- 发动时的目标函数：检查对象合法性及是否存在可装备怪兽，选择双方场上1只表侧表示「秘旋谍-花公子」为对象并设置装备操作信息。
function c73828446.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c73828446.filter(chkc) end
	-- 发动条件检查：双方怪兽区至少存在1只可成为对象的表侧表示「秘旋谍-花公子」。
	if chk==0 then return Duel.IsExistingTarget(c73828446.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向发动玩家发送选择要装备的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动玩家从双方怪兽区选择1只表侧表示「秘旋谍-花公子」作为装备对象。
	Duel.SelectTarget(tp,c73828446.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 登记本次连锁的装备操作信息（将本卡装备给目标怪兽）。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 发动处理函数：若本卡和对象怪兽仍与本效果相关且对象为表侧表示，则将本卡装备给该怪兽。
function c73828446.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 执行装备操作，将本卡作为发动玩家tp的装备卡装备给tc。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ②效果的发动条件函数：检查此次战斗破坏怪兽的怪兽是否为本卡的装备怪兽（注意：缺少控制者校验，见下一行说明）。
function c73828446.rmcon(e,tp,eg,ep,ev,re,r,rp)
	-- [缺陷 YGO398] 卡文写明「装备怪兽战斗破坏对方怪兽的场合」，但本行仅比对了eg:GetFirst()==e:GetHandler():GetEquipTarget()，未校验被破坏怪兽的控制者（如bc:IsPreviousControler(1-tp)）或装备怪兽控制者（ec:IsControler(tp)）；由于装备限制未限定己方怪兽，本卡装备给对方怪兽或控制权转移后破坏己方怪兽也会误触发②效果。正确思路：补充控制者校验，确保是己方装备怪兽破坏了对方怪兽。
	return eg:GetFirst()==e:GetHandler():GetEquipTarget()
end
-- ②效果的目标函数：获取被战斗破坏的怪兽bc并用SetLabelObject记录；发动检查时确认bc可除外且对方场上存在至少1张除bc外可除外的卡。
function c73828446.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=eg:GetFirst():GetBattleTarget()
	e:SetLabelObject(bc)
	if chk==0 then return bc:IsAbleToRemove()
		-- 检查对方场上是否存在除bc外至少1张可以除外的卡。
		and Duel.IsExistingMatchingCard(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,1,bc) end
	-- 登记除外操作信息，标记bc为预计除外的对象（注意：未计入另一张待选的对方场上卡）。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,bc,1,bc:GetControler(),LOCATION_GRAVE)
end
-- ②效果的处理函数：若bc仍可除外，则从对方场上选1张除bc外的可除外卡，提示被选后连同bc一起表侧除外。
function c73828446.rmop(e,tp,eg,ep,ev,re,r,rp)
	local bc=e:GetLabelObject()
	if bc:IsAbleToRemove() then
		-- 获取对方场上除bc之外所有可以被除外的卡组成的卡片组。
		local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_ONFIELD,bc)
		if g:GetCount()==0 then return end
		-- 向发动玩家发送选择要除外的卡的提示消息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local sg=g:Select(tp,1,1,nil)
		-- 为选中的对方场上1张卡播放被选中的高亮动画。
		Duel.HintSelection(sg)
		sg:AddCard(bc)
		-- 将选中的对方场上1张卡与被战斗破坏的怪兽bc一同表侧表示效果除外。
		Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)
	end
end
-- ③效果的发动条件函数：检查本卡是否因被破坏而从场上表侧表示状态送去墓地。
function c73828446.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsReason(REASON_DESTROY) and c:IsPreviousLocation(LOCATION_ONFIELD) and c:IsPreviousPosition(POS_FACEUP)
end
-- ③效果的苏生过滤函数：要求是「秘旋谍-花公子」且能由tp以本效果通常特殊召唤。
function c73828446.spfilter(c,e,tp)
	return c:IsCode(41091257) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ③效果的目标函数：检查对象合法性及己方怪兽区有空位，从自己墓地选1只可特召的「秘旋谍-花公子」为对象并登记特召操作信息。
function c73828446.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c73828446.spfilter(chkc,e,tp) end
	-- 发动条件检查：自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 并且自己墓地至少有1只可成为对象并被特殊召唤的「秘旋谍-花公子」。
		and Duel.IsExistingTarget(c73828446.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向发动玩家发送选择要特殊召唤的卡的提示消息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只符合条件的「秘旋谍-花公子」作为特殊召唤对象。
	local g=Duel.SelectTarget(tp,c73828446.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	-- 登记本次连锁的特殊召唤操作信息（对象为g，数量1）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ③效果的处理函数：获取墓地对象怪兽，若仍与本效果相关则表侧表示特殊召唤到自己场上。
function c73828446.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时在墓地选择的「秘旋谍-花公子」对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
