--グローウィング・ボウガン
-- 效果：
-- 「黑羽」怪兽才能装备。这个卡名的②③的效果1回合各能使用1次。
-- ①：装备怪兽的攻击力·守备力上升500。
-- ②：装备怪兽战斗破坏对方怪兽的场合才能发动。对方手卡随机选1张丢弃。
-- ③：装备怪兽成为同调素材让这张卡被送去墓地的场合才能发动。墓地的这张卡加入手卡。
function c53860621.initial_effect(c)
	-- 「黑羽」怪兽才能装备。发动时以场上1只表侧表示的「黑羽」怪兽为对象，处理时把这张卡装备给那只怪兽。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c53860621.target)
	e1:SetOperation(c53860621.operation)
	c:RegisterEffect(e1)
	-- 「黑羽」怪兽才能装备。
	local e2=Effect.CreateEffect(c)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_EQUIP_LIMIT)
	e2:SetValue(c53860621.eqlimit)
	c:RegisterEffect(e2)
	-- ①：装备怪兽的攻击力上升500。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_EQUIP)
	e3:SetCode(EFFECT_UPDATE_ATTACK)
	e3:SetValue(500)
	c:RegisterEffect(e3)
	-- ①：装备怪兽的守备力上升500。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_EQUIP)
	e4:SetCode(EFFECT_UPDATE_DEFENSE)
	e4:SetValue(500)
	c:RegisterEffect(e4)
	-- 这个卡名的②的效果1回合能使用1次。②：装备怪兽战斗破坏对方怪兽的场合才能发动。对方手卡随机选1张丢弃。（注：descon 存在真缺陷，见第76行）
	local e5=Effect.CreateEffect(c)
	e5:SetDescription(aux.Stringid(53860621,0))
	e5:SetCategory(CATEGORY_HANDES_OPPO)
	e5:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e5:SetCode(EVENT_BATTLE_DESTROYING)
	e5:SetRange(LOCATION_SZONE)
	e5:SetCountLimit(1,53860621)
	e5:SetCondition(c53860621.descon)
	e5:SetTarget(c53860621.destg)
	e5:SetOperation(c53860621.desop)
	c:RegisterEffect(e5)
	-- 这个卡名的③的效果1回合能使用1次。③：装备怪兽成为同调素材让这张卡被送去墓地的场合才能发动。墓地的这张卡加入手卡。
	local e6=Effect.CreateEffect(c)
	e6:SetDescription(aux.Stringid(53860621,1))
	e6:SetCategory(CATEGORY_TOHAND)
	e6:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e6:SetProperty(EFFECT_FLAG_DELAY)
	e6:SetCode(EVENT_TO_GRAVE)
	e6:SetCountLimit(1,53860622)
	e6:SetCondition(c53860621.retcon)
	e6:SetTarget(c53860621.rettg)
	e6:SetOperation(c53860621.retop)
	c:RegisterEffect(e6)
end
-- 定义装备对象限制函数，仅允许卡名包含「黑羽」（0x33）的怪兽装备此卡，未限定控制者。
function c53860621.eqlimit(e,c)
	return c:IsSetCard(0x33)
end
-- 定义装备目标过滤函数，筛选表侧表示且卡名包含「黑羽」（0x33）的怪兽。
function c53860621.eqfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x33)
end
-- 发动时的目标函数，检查并选择场上1只表侧表示的「黑羽」怪兽作为装备对象，并设置装备操作信息。
function c53860621.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c53860621.eqfilter(chkc) end
	-- 发动条件校验：检查双方场上怪兽区域是否存在至少1只满足条件的表侧表示「黑羽」怪兽。
	if chk==0 then return Duel.IsExistingTarget(c53860621.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向己方玩家发送选择装备对象的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让己方从双方场上怪兽区域选择1只表侧表示的「黑羽」怪兽作为连锁对象。
	Duel.SelectTarget(tp,c53860621.eqfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置装备操作信息：将这张卡本身作为CATEGORY_EQUIP的处理目标。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 卡片发动的效果处理函数，确认自身与对象卡仍与效果关联且对象为表侧表示后，执行装备。
function c53860621.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选中的装备对象怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 把这张卡作为装备卡装备给对象怪兽tc。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ②效果的发动条件函数：在装备怪兽战斗破坏怪兽时判断是否满足发动条件（注意：缺少控制者校验，见第76行）。
function c53860621.descon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- [真实缺陷 / YGO398] 卡文写明「战斗破坏对方怪兽」，而 eqlimit 允许装备给对方「黑羽」怪兽，此处仅检查 ec and eg:IsContains(ec)，未校验被战破怪兽是否为对方怪兽或装备怪兽是否为己方控制。若装备给对方怪兽或控制权转移后破坏己方怪兽，也会误触发②效果。应补充校验如 local bc=ec:GetBattleTarget(); return ec and eg:IsContains(ec) and bc and bc:IsPreviousControler(1-tp)（或同时限定 ec:IsControler(tp)）。
	return ec and eg:IsContains(ec)
end
-- ②效果的目标函数：确认对方手卡至少有1张，并设置丢弃对方1张手卡的操作信息。
function c53860621.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动校验：检查对方手卡数量是否大于0。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_HAND)>0 end
	-- 设置丢弃对方手卡的操作信息：目标玩家为对方，数量为1张。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_OPPO,nil,0,1-tp,1)
end
-- ②效果的效果处理函数：获取对方手卡组，若不为空则随机选1张以效果丢弃送去墓地。
function c53860621.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取对方手卡中的全部卡片。
	local g=Duel.GetFieldGroup(tp,0,LOCATION_HAND)
	if g:GetCount()==0 then return end
	local sg=g:RandomSelect(1-tp,1)
	-- 将随机选出的1张对方手卡以效果丢弃的原因送去墓地。
	Duel.SendtoGrave(sg,REASON_DISCARD+REASON_EFFECT)
end
-- ③效果的发动条件函数：检查这张卡是否因失去装备对象（REASON_LOST_TARGET）而送墓，且原装备怪兽是作为同调素材（REASON_SYNCHRO）离场。
function c53860621.retcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ec=c:GetPreviousEquipTarget()
	return c:IsReason(REASON_LOST_TARGET) and ec:IsReason(REASON_SYNCHRO)
end
-- ③效果的目标函数：检查墓地的这张卡能否加入手卡，并设置回手的操作信息。
function c53860621.rettg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置回手操作信息：将这张卡本身作为CATEGORY_TOHAND的目标。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- ③效果的效果处理函数：确认自身仍与效果关联后，将墓地的这张卡加入手卡并向对方展示确认。
function c53860621.retop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡加入持有者的手卡。
		Duel.SendtoHand(c,nil,REASON_EFFECT)
		-- 向对方展示刚加入手卡的这张卡以作确认。
		Duel.ConfirmCards(1-tp,c)
	end
end
