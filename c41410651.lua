--斬機刀ナユタ
-- 效果：
-- 电子界族怪兽才能装备。这个卡名的①②的效果1回合各能使用1次。
-- ①：装备怪兽和对方怪兽进行战斗的伤害计算时，从卡组把1只「斩机」怪兽送去墓地才能发动。装备怪兽的攻击力直到回合结束时上升送去墓地的怪兽的攻击力数值。
-- ②：这张卡从魔法与陷阱区域送去墓地的场合，以「斩机刀 那由他」以外的自己墓地1张「斩机」卡为对象才能发动。那张卡加入手卡。
function c41410651.initial_effect(c)
	-- 电子界族怪兽才能装备。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_CONTINUOUS_TARGET)
	e1:SetTarget(c41410651.target)
	e1:SetOperation(c41410651.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：装备怪兽和对方怪兽进行战斗的伤害计算时，从卡组把1只「斩机」怪兽送去墓地才能发动。装备怪兽的攻击力直到回合结束时上升送去墓地的怪兽的攻击力数值。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_ATKCHANGE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,41410651)
	e2:SetCost(c41410651.atkcost)
	e2:SetCondition(c41410651.atkcon)
	e2:SetTarget(c41410651.atktg)
	e2:SetOperation(c41410651.atkop)
	c:RegisterEffect(e2)
	-- 这个卡名的②的效果1回合只能使用1次。②：这张卡从魔法与陷阱区域送去墓地的场合，以「斩机刀 那由他」以外的自己墓地1张「斩机」卡为对象才能发动。那张卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOHAND)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_TO_GRAVE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,41410652)
	e3:SetCondition(c41410651.thcon)
	e3:SetTarget(c41410651.thtg)
	e3:SetOperation(c41410651.thop)
	c:RegisterEffect(e3)
	-- 电子界族怪兽才能装备。（装备对象限制效果）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE)
	e4:SetCode(EFFECT_EQUIP_LIMIT)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetValue(c41410651.eqlimit)
	c:RegisterEffect(e4)
end
-- 装备限制判定函数：仅允许装备在电子界族（RACE_CYBERSE）怪兽上。
function c41410651.eqlimit(e,c)
	return c:IsRace(RACE_CYBERSE)
end
-- 装备目标过滤函数：筛选出表侧表示的电子界族怪兽。
function c41410651.filter(c)
	return c:IsFaceup() and c:IsRace(RACE_CYBERSE)
end
-- 发动时的对象选择与合法性检查函数：允许选择场上表侧表示的电子界族怪兽作为装备对象。
function c41410651.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	-- 检查双方怪兽区域（LOCATION_MZONE）是否存在至少1只表侧表示的电子界族怪兽。
	if chk==0 then return Duel.IsExistingTarget(c41410651.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	-- 向自己（tp）发送选择提示：“请选择要装备的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从双方场上选择1只表侧表示的电子界族怪兽作为本卡的装备对象。
	Duel.SelectTarget(tp,c41410651.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	-- 设置操作信息：本次连锁将把自身e:GetHandler()作为装备卡装备（CATEGORY_EQUIP）。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,e:GetHandler(),1,0,0)
end
-- 装备魔法发动处理函数：若自身和目标怪兽仍与本效果关联且目标为表侧表示，则执行装备。
function c41410651.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的唯一目标怪兽。
	local tc=Duel.GetFirstTarget()
	if e:GetHandler():IsRelateToEffect(e) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		-- 将这张卡（e:GetHandler()）装备给目标怪兽tc。
		Duel.Equip(tp,e:GetHandler(),tc)
	end
end
-- ①效果发动条件函数：检查装备怪兽是否正在与对方的表侧表示怪兽进行战斗；【脚本缺陷 YGO330】第64行在判空ec之前就调用了ec:GetBattleTarget()，存在空指针崩溃风险。
function c41410651.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	-- 【脚本缺陷 YGO330】局部可空变量 ec（e:GetHandler():GetEquipTarget()）在尚未判空时就被直接调用 ':GetBattleTarget()'，而第65行才写 `return ec and tc ...`。若 ec 为 nil（无装备目标），此处会提前触发 Lua 运行时崩溃（attempt to index a nil value），后文的判空永远执行不到。正确做法是将判空前置，例如 `if not ec then return false end` 或写成 `local tc=ec and ec:GetBattleTarget()`。
	local tc=ec:GetBattleTarget()
	return ec and tc and tc:IsFaceup() and tc:IsControler(1-tp)
end
-- ①效果代价占位函数：在发动检查阶段将Label设为1，通知atktg执行送墓代价的合法性检测。
function c41410651.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(1)
	return true
end
-- ①效果代价过滤函数：筛选出卡组中原本攻击力大于0、可作为代价送去墓地的「斩机」怪兽（0x132）。
function c41410651.atkfilter(c)
	return c:IsSetCard(0x132) and c:GetBaseAttack()>0 and c:IsAbleToGraveAsCost()
end
-- ①效果目标函数：在chk==0时配合Label判定代价存在；正式发动时从卡组选择1只「斩机」怪兽送去墓地作为代价，并把其攻击力存入Label供atkop使用。
function c41410651.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		if e:GetLabel()~=1 then return false end
		e:SetLabel(0)
		-- 检查自己卡组是否存在至少1只满足atkfilter的「斩机」怪兽。
		return Duel.IsExistingMatchingCard(c41410651.atkfilter,tp,LOCATION_DECK,0,1,nil)
	end
	e:SetLabel(0)
	-- 向自己（tp）发送选择提示：“请选择要送去墓地的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从自己卡组选择1只满足atkfilter的「斩机」怪兽。
	local g=Duel.SelectMatchingCard(tp,c41410651.atkfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 以代价原因（REASON_COST）将所选的「斩机」怪兽送去墓地。
	Duel.SendtoGrave(g,REASON_COST)
	e:SetLabel(g:GetFirst():GetAttack())
end
-- ①效果处理函数：读取Label中记录的攻击力数值，让装备怪兽攻击力直到回合结束时上升该数值（另此处 if ec:IsFaceup() 同样缺少 ec 非空保护）。
function c41410651.atkop(e,tp,eg,ep,ev,re,r,rp)
	local ec=e:GetHandler():GetEquipTarget()
	local atk=e:GetLabel()
	if ec:IsFaceup() then
		-- 装备怪兽的攻击力直到回合结束时上升送去墓地的怪兽的攻击力数值。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(atk)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		ec:RegisterEffect(e1)
	end
end
-- ②效果发动条件函数：检查这张卡送去墓地前的上一个位置是否为魔法与陷阱区域（LOCATION_SZONE）。
function c41410651.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsPreviousLocation(LOCATION_SZONE)
end
-- ②效果过滤函数：筛选出除「斩机刀 那由他」（41410651）以外、可加入手卡的「斩机」卡（0x132）。
function c41410651.thfilter(c)
	return c:IsSetCard(0x132) and not c:IsCode(41410651) and c:IsAbleToHand()
end
-- ②效果对象合法性及发动检查函数：供对象转移（chkc）与发动前确认（chk==0）使用。
function c41410651.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c41410651.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1张满足thfilter的「斩机」卡。
	if chk==0 then return Duel.IsExistingTarget(c41410651.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己（tp）发送选择提示：“请选择要加入手牌的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己墓地选择1张满足thfilter的「斩机」卡作为本效果的对象。
	local g=Duel.SelectTarget(tp,c41410651.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：本次连锁将把目标卡g加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果处理函数：获取目标卡，若其仍与本效果关联则加入自己手卡。
function c41410651.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时选择的唯一目标卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因（REASON_EFFECT）将目标卡加入其持有者手卡（player为nil表示回到持有者手卡）。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
