--ハイドロプレッシャーカノン
-- 效果：
-- 3星以下的水属性怪兽才能装备。装备怪兽战斗破坏对方怪兽的场合，对方手卡随机1张送去墓地。
function c12174035.initial_effect(c)
	-- 3星以下的水属性怪兽才能装备。（卡的发动与装备对象选择）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c12174035.target)
	e1:SetOperation(c12174035.operation)
	c:RegisterEffect(e1)
	-- 3星以下的水属性怪兽才能装备。（持续装备限制）
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetValue(c12174035.eqlimit)
	c:RegisterEffect(e2)
	-- 装备怪兽战斗破坏对方怪兽的场合，对方手卡随机1张送去墓地。（注：hdcon未校验控制者，装备给对方怪兽或控制权转移后破坏己方怪兽可能误触发，见第51行诊断）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(12174035,0))  --"送墓"
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetCode(EVENT_BATTLE_DESTROYING)
	e3:SetCondition(c12174035.hdcon)
	e3:SetTarget(c12174035.hdtg)
	e3:SetOperation(c12174035.hdop)
	c:RegisterEffect(e3)
end
-- 装备限制条件：限定装备对象必须是3星以下的水属性怪兽。
function c12174035.eqlimit(e,c)
	return c:IsLevelBelow(3) and c:IsAttribute(ATTRIBUTE_WATER)
end
-- 过滤函数：筛选表侧表示且为3星以下的水属性怪兽。
function c12174035.filter(c)
	return c:IsFaceup() and c:IsLevelBelow(3) and c:IsAttribute(ATTRIBUTE_WATER)
end
-- 装备魔法卡发动时的对象校验与选择函数：允许选择双方怪兽区满足filter的1只怪兽作为对象。
function c12174035.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c12174035.filter(chkc) end
	-- 检查双方场上是否存在至少1只可作为装备对象的3星以下水属性表侧怪兽。
	if chk==0 then return Duel.IsExistingTarget(c12174035.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己玩家发送提示：请选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让自己在双方怪兽区选择1只满足filter的怪兽作为装备对象。
	Duel.SelectTarget(tp,c12174035.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：将这张卡本身以CATEGORY_EQUIP方式装备。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备魔法卡发动的处理函数：若自身与对象怪兽仍关联且对象为表侧表示，则将这张卡装备给对象。
function c12174035.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 由自己玩家将这张卡装备到对象怪兽上。
		Duel.Equip(tp,c,tc)
	end
end
-- 效果③的发动条件：检查战斗破坏者是否为装备怪兽且双方控制者不同（STATUS_OPPO_BATTLE）。
function c12174035.hdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 【脚本缺陷/YGO398】ocgcore中STATUS_OPPO_BATTLE仅校验战斗双方控制者不同（pa!=pd），虽排除了同控制者战斗，但因e1允许装备给对方怪兽且hdcon未校验控制者（如ec:IsControler(tp)或被破坏怪兽属于1-tp），当本卡装备给对方怪兽或装备怪兽控制权转移后，其战斗破坏本卡控制者tp自己的怪兽时仍会误触发并丢弃对方手卡。
	return eg:GetFirst()==e:GetHandler():GetEquipTarget() and eg:GetFirst():IsStatus(STATUS_OPPO_BATTLE)
end
-- 效果③的发动检测与信息设置函数：必发效果（chk==0返回true），设置对方手卡1张送墓的操作信息。
function c12174035.hdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 设置操作信息：预计将对方（1-tp）手卡的1张卡以CATEGORY_TOGRAVE送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,1-tp,LOCATION_HAND)
end
-- 效果③的处理函数：若对方有手卡，则随机选择1张送去墓地。
function c12174035.hdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方（1-tp）手卡的卡片组。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g:GetCount()==0 then return end
	local sg=g:RandomSelect(tp,1)
	-- 以效果原因将随机选中的1张对方手卡送去墓地。
	Duel.SendtoGrave(sg,REASON_EFFECT)
end
