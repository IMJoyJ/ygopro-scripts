--御巫かみくらべ
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有「御巫」怪兽存在的场合，以场上1只表侧表示怪兽为对象才能发动。把1张那只怪兽可以装备的装备魔法卡从卡组给那只怪兽装备。
-- ②：这张卡在墓地存在的状态，装备魔法卡被送去自己墓地的场合，把这张卡除外，以自己墓地1张装备魔法卡为对象才能发动。那张卡加入手卡。
function c78199891.initial_effect(c)
	-- ①：自己场上有「御巫」怪兽存在的场合，以场上1只表侧表示怪兽为对象才能发动。把1张那只怪兽可以装备的装备魔法卡从卡组给那只怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(78199891,0))
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,78199891)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCondition(c78199891.condition)
	e1:SetTarget(c78199891.target)
	e1:SetOperation(c78199891.activate)
	c:RegisterEffect(e1)
	-- ②：这张卡在墓地存在的状态，装备魔法卡被送去自己墓地的场合，把这张卡除外，以自己墓地1张装备魔法卡为对象才能发动。那张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(78199891,1))  --"回收装备魔法卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCountLimit(1,78199892)
	e2:SetCondition(c78199891.thcon)
	-- 设置发动代价为将墓地的这张卡除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c78199891.thtg)
	e2:SetOperation(c78199891.thop)
	c:RegisterEffect(e2)
end
-- 过滤表侧表示的「御巫」怪兽。
function c78199891.cfilter(c)
	return c:IsSetCard(0x18d) and c:IsFaceup()
end
-- ①效果的发动条件：检查自己怪兽区是否存在表侧表示的「御巫」怪兽。
function c78199891.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否存在至少1只表侧表示的「御巫」怪兽。
	return Duel.IsExistingMatchingCard(c78199891.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 过滤场上表侧表示且卡组中存在可给其装备的装备魔法卡的怪兽。
function c78199891.filter(c,tp)
	return c:IsFaceup()
		-- 检查自己卡组是否存在可装备给目标怪兽 c 的装备魔法卡。
		and Duel.IsExistingMatchingCard(c78199891.eqfilter,tp,LOCATION_DECK,0,1,nil,tp,c)
end
-- 过滤自己卡组中满足场上唯一性、未被禁止且可装备给 ec 的装备魔法卡。
function c78199891.eqfilter(c,tp,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckUniqueOnField(tp) and not c:IsForbidden() and c:CheckEquipTarget(ec)
end
-- ①效果的发动校验与取对象：检查魔法与陷阱区空位（若从手卡发动等非魔陷区位置则预留自身格子），选择场上1只满足条件的表侧表示怪兽作为对象。
function c78199891.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【缺陷/YGO304】对象转移校验 if chkc then 缺少位置限定 chkc:IsLocation(LOCATION_MZONE)，与同函数 IsExistingTarget 限定的双方怪兽区不一致；当暗迁士等效果尝试转移对象时，可能非法转至魔陷区当作永续魔法表侧表示存在的怪兽等非怪兽区卡片。正确写法：if chkc then return chkc:IsLocation(LOCATION_MZONE) and c78199891.filter(chkc,tp) end。
	if chkc then return c78199891.filter(chkc,tp) end
	if chk==0 then
		-- 获取自己魔法与陷阱区域的可用空位数量。
		local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
		if e:IsHasType(EFFECT_TYPE_ACTIVATE) and not e:GetHandler():IsLocation(LOCATION_SZONE) then ft=ft-1 end
		-- 校验自己魔法与陷阱区域有空位，且双方怪兽区存在至少1只表侧表示且卡组中有可装备魔法卡的对象。
		return ft>0 and Duel.IsExistingTarget(c78199891.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil,tp)
	end
	-- 提示玩家选择效果的对象。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从双方怪兽区选择1只满足条件的表侧表示怪兽作为对象。
	Duel.SelectTarget(tp,c78199891.filter,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil,tp)
end
-- ①效果的处理：若对象仍与效果关联、表侧表示且自己魔法与陷阱区有空位，则从卡组选1张可装备给该怪兽的装备魔法卡并装备。
function c78199891.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果①选取的唯一对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽仍与本效果关联且为表侧表示，同时自己魔法与陷阱区仍有空位。
	if tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then
		-- 提示玩家选择要装备的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
		-- 从自己卡组选择1张可装备给 tc 的装备魔法卡。
		local sc=Duel.SelectMatchingCard(tp,c78199891.eqfilter,tp,LOCATION_DECK,0,1,1,nil,tp,tc):GetFirst()
		if sc then
			-- 将选出的装备魔法卡 sc 从卡组装备给对象怪兽 tc。
			Duel.Equip(tp,sc,tc)
		end
	end
end
-- 过滤事件中被送去自己墓地的装备魔法卡（控制者为 tp 且类型为装备）。
function c78199891.ctfilter(c,tp)
	return c:IsControler(tp) and c:IsType(TYPE_EQUIP)
end
-- ②效果的发动条件：装备魔法卡被送去自己墓地，且这张卡本身不在本次送墓事件卡片组 eg 中。
function c78199891.thcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c78199891.ctfilter,1,nil,tp) and not eg:IsContains(e:GetHandler())
end
-- 过滤可以加入手卡的装备魔法卡。
function c78199891.thfilter(c)
	return c:IsType(TYPE_EQUIP) and c:IsAbleToHand()
end
-- ②效果的发动校验与取对象：以自己墓地1张可以加入手卡的装备魔法卡为对象并设置操作信息。
function c78199891.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c78199891.thfilter(chkc) end
	-- 发动前校验自己墓地是否存在至少1张可以加入手卡的装备魔法卡。
	if chk==0 then return Duel.IsExistingTarget(c78199891.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 提示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1张可以加入手卡的装备魔法卡作为对象。
	local g=Duel.SelectTarget(tp,c78199891.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置连锁操作信息：将对象卡 g 加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果的处理：若对象卡仍与效果关联，则将其加入手卡。
function c78199891.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取效果②选取的墓地装备魔法卡对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 以效果原因将对象装备魔法卡 tc 加入原持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
