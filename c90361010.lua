--超重武者装留イワトオシ
-- 效果：
-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。
-- ②：用这张卡的效果把这张卡装备的怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
-- ③：这张卡从场上送去墓地的场合才能发动。从卡组把「超重武者装留 岩融」以外的1只「超重武者」怪兽加入手卡。
function c90361010.initial_effect(c)
	-- ①：自己主要阶段以自己场上1只「超重武者」怪兽为对象才能发动。从自己的手卡·场上把这只怪兽当作装备卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(90361010,0))  --"给「超重武者」怪兽装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c90361010.eqtg)
	e1:SetOperation(c90361010.eqop)
	c:RegisterEffect(e1)
	-- ③：这张卡从场上送去墓地的场合才能发动。从卡组把「超重武者装留 岩融」以外的1只「超重武者」怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(90361010,1))  --"卡组检索"
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c90361010.thcon)
	e2:SetTarget(c90361010.thtg)
	e2:SetOperation(c90361010.thop)
	c:RegisterEffect(e2)
end
-- 装备对象过滤函数：判定目标是否为表侧表示的「超重武者」（0x9a）怪兽。
function c90361010.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x9a)
end
-- ①效果的目标检查与取对象函数：校验或选择自己怪兽区除本卡自身外1只表侧表示「超重武者」怪兽作为装备对象。【脚本缺陷 YGO304】第 31 行 if chkc 分支缺少自身排除 chkc~=e:GetHandler()，与 chk==0 / SelectTarget 不一致。
function c90361010.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷 YGO304】对象转移校验 if chkc 分支缺少自身排除（chkc~=e:GetHandler()），而同函数第 33/35 行的 Duel.IsExistingTarget 与 Duel.SelectTarget 均排除了 e:GetHandler()。若暗迁士等转移对象效果将目标转移至场上表侧表示的本卡自身，将错误通过校验并尝试把自己装备给自己；应改为 chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc~=e:GetHandler() and c90361010.filter(chkc)。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c90361010.filter(chkc) end
	-- 发动条件检查之一：确认自己魔法与陷阱区域至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动条件检查之二：确认自己怪兽区存在至少1只除本卡自身（e:GetHandler()）外的表侧表示「超重武者」怪兽可供作为对象。
		and Duel.IsExistingTarget(c90361010.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 向发动玩家提示选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让发动玩家选择自己怪兽区除本卡自身外的1只表侧表示「超重武者」怪兽作为效果对象。
	Duel.SelectTarget(tp,c90361010.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
end
-- ①效果的处理函数：确认本卡仍与效果关联（在怪兽区时须为表侧），检查魔陷区空位及对象有效性（否则本卡送墓），执行装备并赋予装备对象限制与贯穿战斗伤害效果。
function c90361010.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取本连锁指定的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 检查处理时自己魔陷区是否已无空位，或对象控制权已变更、变为里侧表示、不再与本效果关联。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 若无法完成装备，则以效果原因将本卡送去墓地并结束处理。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为发动玩家的装备卡装备给对象怪兽 tc。
	Duel.Equip(tp,c,tc)
	-- 为装备状态的本卡注册装备对象限制（EFFECT_EQUIP_LIMIT），仅允许装备在「超重武者」（0x9a）怪兽上。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetValue(c90361010.eqlimit)
	c:RegisterEffect(e1)
	-- ②：用这张卡的效果把这张卡装备的怪兽向守备表示怪兽攻击的场合，给与对方为攻击力超过那个守备力的数值的战斗伤害。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_PIERCE)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
-- 装备对象限制判定函数：返回目标怪兽是否属于「超重武者」（0x9a）字段。
function c90361010.eqlimit(e,c)
	return c:IsSetCard(0x9a)
end
-- ③效果的发动条件函数：确认本卡送去墓地前的上一个位置是场上（怪兽区或魔陷区）。
function c90361010.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 检索过滤函数：判定卡片是否为「超重武者装留 岩融」（90361010）以外、可以加入手卡的「超重武者」（0x9a）怪兽。
function c90361010.thfilter(c)
	return c:IsSetCard(0x9a) and not c:IsCode(90361010) and c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ③效果的目标检查函数：确认卡组存在符合检索条件的卡，并登记从卡组加入1张手卡的操作信息。
function c90361010.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己卡组存在至少1只满足 thfilter 条件的「超重武者」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c90361010.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 登记当前连锁从自己卡组将1张卡加入手卡（CATEGORY_TOHAND）的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果的处理函数：从自己卡组选1只符合条件的「超重武者」怪兽加入手卡并向对方公开确认。
function c90361010.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动玩家提示选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动玩家从卡组选择1只符合 thfilter 条件的怪兽。
	local g=Duel.SelectMatchingCard(tp,c90361010.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的怪兽以效果原因加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的怪兽向对方（1-tp）公开确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
