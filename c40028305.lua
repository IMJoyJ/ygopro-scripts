--超重武者装留シャイン・クロー
-- 效果：
-- 「超重武者装留 光爪」的②的效果1回合只能使用1次。
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作攻击力·守备力上升500的装备卡使用给那只自己怪兽装备。装备怪兽不会被战斗破坏。
-- ②：这张卡的效果让这张卡装备中的场合才能发动。装备的这张卡特殊召唤。
function c40028305.initial_effect(c)
	-- 对应卡片效果原文：①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作攻击力·守备力上升500的装备卡使用给那只自己怪兽装备。装备怪兽不会被战斗破坏。注册起动效果e1。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c40028305.eqtg)
	e1:SetOperation(c40028305.eqop)
	c:RegisterEffect(e1)
end
-- 定义装备对象的过滤函数：筛选表侧表示的「超重武者」（0x9a）怪兽。
function c40028305.eqfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- 效果①的发动检查函数eqtg：校验对象转移合法性（chkc），并检查己方魔陷区是否有空位且自己场上存在除本卡外可成为对象的「超重武者」怪兽。【缺陷/YGO304】第20行chkc分支缺少自身排除（chkc~=e:GetHandler()），与下方IsExistingTarget/SelectTarget不一致。
function c40028305.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验if chkc then缺少chkc~=e:GetHandler()排除本卡自身，而同函数第22行Duel.IsExistingTarget和第24行Duel.SelectTarget均排除了e:GetHandler()；若连锁中遭遇暗迁士等转移效果对象的效果，可能将对象非法转移至本卡自身（尝试把自己装备给自己）。应补充chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c40028305.eqfilter(chkc) end
	-- 发动时检查己方魔陷区至少有1个空位用于放置当作装备卡的本卡。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己主要怪兽区是否存在除本卡自身以外的、可成为本效果对象的表侧表示「超重武者」怪兽。
		and Duel.IsExistingTarget(c40028305.eqfilter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向己方玩家发送提示信息「请选择要装备的卡」。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己怪兽区选择1只除本卡自身以外的「超重武者」怪兽作为装备对象。
	Duel.SelectTarget(tp,c40028305.eqfilter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- 效果①的处理函数eqop：确认本卡与效果仍有联系且若在怪兽区则非里侧；若无法装备（魔陷区无空位、对象控制权改变、变为里侧或失去联系）则将本卡效果送墓；否则装备给对象并赋予装备限制、攻守上升500、战破抗性及②效果。
function c40028305.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取发动时指定的装备对象tc。
	local tc=Duel.GetFirstTarget()
	-- 检查装备前是否发生异常：己方魔陷区已无空位、对象控制权转移给对方、对象变为里侧表示，或对象已与本效果失去联系。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 上述任一装备条件不再满足时，将本卡以效果为原因送去墓地并结束处理。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为己方的装备卡装备给对象怪兽tc。
	Duel.Equip(tp,c,tc)
	-- 对应卡片效果原文：当作……装备卡使用给那只自己怪兽装备。为本卡注册不可无效的装备限制效果EFFECT_EQUIP_LIMIT，绑定目标为tc。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c40028305.eqlimit)
	e1:SetLabelObject(tc)
	c:RegisterEffect(e1)
	-- 对应卡片效果原文：攻击力·守备力上升500的装备卡。为本卡注册装备效果e2使装备怪兽攻击力上升500（随后克隆为e3使守备力上升500）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(500)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EFFECT_UPDATE_DEFENSE)
	c:RegisterEffect(e3)
	-- 对应卡片效果原文：装备怪兽不会被战斗破坏。为本卡注册装备效果e4赋予装备怪兽战斗破坏抗性。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e4:SetReset(RESET_EVENT+RESETS_STANDARD)
	e4:SetValue(1)
	c:RegisterEffect(e4)
	-- 对应卡片效果原文：「超重武者装留 光爪」的②的效果1回合只能使用1次。②：这张卡的效果让这张卡装备中的场合才能发动。装备的这张卡特殊召唤。通过动态注册在魔陷区生效的起动效果e5来实现②效果并限制同名卡1回合1次。
	local e5=Effect.CreateEffect(c)
	e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e5:SetType(EFFECT_TYPE_IGNITION)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCountLimit(1,40028305)
	e5:SetTarget(c40028305.sptg)
	e5:SetOperation(c40028305.spop)
	e5:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e5)
end
-- 定义装备限制判定函数eqlimit：仅允许装备在LabelObject记录的那只怪兽上。
function c40028305.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- 效果②的发动检查函数sptg：检查自己怪兽区是否有空位且本卡可以被特殊召唤。
function c40028305.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动时检查自己怪兽区至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记本次特殊召唤效果的操作信息：预计特殊召唤本卡1张。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的处理函数spop：确认本卡仍与本效果有联系后，将其表侧表示特殊召唤到自己场上。
function c40028305.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	-- 将本卡以表侧表示特殊召唤到己方场上。
	Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
end
