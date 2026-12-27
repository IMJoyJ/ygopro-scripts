--黒鋼竜
-- 效果：
-- ①：以自己场上1只「真红眼」怪兽为对象才能发动。从自己的手卡·场上把这张卡当作攻击力上升600的装备魔法卡使用给那只自己怪兽装备。
-- ②：这张卡从场上送去墓地的场合才能发动。从卡组把1张「真红眼」卡加入手卡。
function c93969023.initial_effect(c)
	-- ①：以自己场上1只「真红眼」怪兽为对象才能发动。从自己的手卡·场上把这张卡当作攻击力上升600的装备魔法卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetTarget(c93969023.eqtg)
	e1:SetOperation(c93969023.eqop)
	c:RegisterEffect(e1)
	-- ②：这张卡从场上送去墓地的场合才能发动。从卡组把1张「真红眼」卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCondition(c93969023.thcon)
	e2:SetTarget(c93969023.thtg)
	e2:SetOperation(c93969023.thop)
	c:RegisterEffect(e2)
end
-- 定义装备对象的过滤函数：必须是表侧表示的「真红眼」（0x3b）怪兽。
function c93969023.filter(c)
	return c:IsFaceup() and c:IsSetCard(0x3b)
end
-- ①效果的发动条件检测与取对象处理（注意第28行chkc分支存在漏排除自身的真实缺陷）。
function c93969023.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷 / YGO304】真实缺陷：对象转移校验 if chkc 分支缺少 chkc~=e:GetHandler()，与同函数第30/32行 IsExistingTarget/SelectTarget 排除 e:GetHandler() 不一致；当暗迁士等转移对象效果触发时，若本卡表侧表示在怪兽区且属「真红眼」，可能将对象非法转移至本卡自身导致试图装备给自己。正确写法应加上 and chkc~=e:GetHandler()。
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c93969023.filter(chkc) end
	-- 发动条件检测：确认自己魔法与陷阱区域至少有1个空格用于放置装备状态的本卡。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动条件检测：确认自己怪兽区存在至少1只本卡以外的表侧表示「真红眼」怪兽可作为对象。
		and Duel.IsExistingTarget(c93969023.filter,tp,LOCATION_MZONE,0,1,e:GetHandler()) end
	-- 提示玩家选择要装备的「真红眼」怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己怪兽区选择1只本卡以外的表侧表示「真红眼」怪兽作为效果对象。
	Duel.SelectTarget(tp,c93969023.filter,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
	-- 设置连锁操作信息：登记装备效果（CATEGORY_EQUIP），对象卡为本卡自身，数量1张。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：校验本卡与对象后将本卡当作装备魔法卡装备给对象怪兽，并赋予装备限制与攻击力上升600的效果。
function c93969023.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not c:IsRelateToEffect(e) then return end
	if c:IsLocation(LOCATION_MZONE) and c:IsFacedown() then return end
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 处理前校验：若自己魔陷区无空格、对象控制权已转移给对方、对象变为里侧表示或已不再与本效果关联，则无法装备。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 or tc:IsControler(1-tp) or tc:IsFacedown() or not tc:IsRelateToEffect(e) then
		-- 无法装备时，按规则将本卡作为效果送去墓地并结束处理。
		Duel.SendtoGrave(c,REASON_EFFECT)
		return
	end
	-- 将本卡作为自己魔陷区的装备卡装备给目标「真红眼」怪兽。
	Duel.Equip(tp,c,tc)
	-- 当作装备魔法卡使用给那只自己怪兽装备（注册无法被无效的装备对象限制效果，仅允许装备给当前对象怪兽）。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_EQUIP_LIMIT)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD)
	e1:SetLabelObject(tc)
	e1:SetValue(c93969023.eqlimit)
	c:RegisterEffect(e1)
	-- 当作攻击力上升600的装备魔法卡使用（为装备怪兽注册攻击力上升600的装备效果）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_EQUIP)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetValue(600)
	e2:SetReset(RESET_EVENT+RESETS_STANDARD)
	c:RegisterEffect(e2)
end
-- 装备对象限制的判断函数：仅允许装备给通过 SetLabelObject 记录的原本对象怪兽。
function c93969023.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- ②效果的发动条件：确认本卡送去墓地前的位置是否在场上（含怪兽区及魔陷区，因此当作装备卡在魔陷区送墓也能触发）。
function c93969023.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
end
-- 定义检索过滤函数：必须是「真红眼」（0x3b）卡且能够加入手卡。
function c93969023.thfilter(c)
	return c:IsSetCard(0x3b) and c:IsAbleToHand()
end
-- ②效果的目标处理函数：检查卡组是否存在可检索的「真红眼」卡并登记检索操作信息。
function c93969023.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检测：确认自己卡组存在至少1张符合条件的「真红眼」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c93969023.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置连锁操作信息：登记从自己卡组将1张卡加入手卡的处理。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ②效果的处理函数：从自己卡组选1张「真红眼」卡加入手卡并向对方展示。
function c93969023.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组选择1张符合条件的「真红眼」卡。
	local g=Duel.SelectMatchingCard(tp,c93969023.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入原本持有者的手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家公开确认刚刚加入手卡的卡。
		Duel.ConfirmCards(1-tp,g)
	end
end
