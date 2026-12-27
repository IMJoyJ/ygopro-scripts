--ヴァイロン・スフィア
-- 效果：
-- ①：这张卡从怪兽区域送去墓地的场合，支付500基本分，以自己场上1只表侧表示怪兽为对象才能发动。这张卡当作装备卡使用给那只自己怪兽装备。
-- ②：把当作装备卡使用的这张卡送去墓地，以这张卡装备过的怪兽可以装备的自己墓地1张装备魔法卡为对象才能发动。这张卡装备过的怪兽把作为对象的卡装备。
function c75886890.initial_effect(c)
	-- ①：这张卡从怪兽区域送去墓地的场合，支付500基本分，以自己场上1只表侧表示怪兽为对象才能发动。这张卡当作装备卡使用给那只自己怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75886890,0))  --"当成装备卡装备"
	e1:SetCategory(CATEGORY_EQUIP)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_TO_GRAVE)
	e1:SetCondition(c75886890.eqcon)
	e1:SetCost(c75886890.eqcost)
	e1:SetTarget(c75886890.eqtg)
	e1:SetOperation(c75886890.eqop)
	c:RegisterEffect(e1)
	-- ②：把当作装备卡使用的这张卡送去墓地，以这张卡装备过的怪兽可以装备的自己墓地1张装备魔法卡为对象才能发动。这张卡装备过的怪兽把作为对象的卡装备。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(75886890,1))  --"选择一张装备魔法卡装备"
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCategory(CATEGORY_EQUIP)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCost(c75886890.eqcost2)
	e2:SetTarget(c75886890.eqtg2)
	e2:SetOperation(c75886890.eqop2)
	c:RegisterEffect(e2)
end
-- ①效果发动条件：检查这张卡送去墓地之前的位置是否为怪兽区域。
function c75886890.eqcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE)
end
-- ①效果代价函数：检查玩家能否支付500基本分，并在发动时支付。
function c75886890.eqcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否能支付500点基本分。
	if chk==0 then return Duel.CheckLPCost(tp,500) end
	-- 让发动玩家支付500点基本分作为发动代价。
	Duel.PayLPCost(tp,500)
end
-- ①效果发动对象检查函数：检查自己魔陷区是否有空位且自己场上存在可成为对象的表侧表示怪兽。
function c75886890.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and chkc:IsFaceup() end
	-- 检查自己魔法与陷阱区域是否有至少1个可用空格用于当作装备卡置入。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 并检查自己怪兽区域是否存在至少1只可成为对象的表侧表示怪兽。
		and Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示发动玩家选择要装备的目标怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 从自己怪兽区选择1只表侧表示怪兽作为本效果的取对象目标。
	Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,0,1,1,nil)
end
-- ①效果结算函数：若此卡与对象怪兽均与效果有联系且对象表侧表示，则将此卡当作装备卡装备给该怪兽，并赋予装备对象限制。
function c75886890.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取①效果发动时选取的1只自己表侧表示怪兽对象。
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc:IsFaceup() and tc:IsRelateToEffect(e) then
		-- 将墓地中的这张卡当作装备卡装备给目标怪兽。
		Duel.Equip(tp,c,tc)
		-- 为当作装备卡使用的这张卡注册装备对象限制：只允许装备给自己场上的怪兽。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(c75886890.eqlimit)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		c:RegisterEffect(e1)
	end
end
-- 装备限制回调函数：限定只有控制者为该装备卡持有玩家(tp)的怪兽才能装备。
function c75886890.eqlimit(e,c)
	local tp=e:GetHandlerPlayer()
	return c:IsControler(tp)
end
-- ②效果代价函数：检查此卡能否作为代价送去墓地，在送墓前用 LabelObject 记录当前装备怪兽并将自身送去墓地。
function c75886890.eqcost2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	e:SetLabelObject(e:GetHandler():GetEquipTarget())
	-- 将当作装备卡使用的这张卡作为代价送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- 过滤函数：筛选类型为装备魔法且能合法装备给指定怪兽 ec 的卡片；【脚本缺陷/YGO382】缺少 not c:IsForbidden() 校验。
function c75886890.filter2(c,ec)
	return c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- ②效果发动对象检查函数：从自己墓地选择1张当前/此前装备怪兽可以装备的装备魔法卡为对象，并为该装备怪兽建立效果联系。
function c75886890.eqtg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local ec=e:GetHandler():GetEquipTarget()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c75886890.filter2(chkc,ec) end
	-- 检查此前记录的装备怪兽 ec 存在，且自己墓地存在至少1张符合 filter2 的可取对象装备魔法卡。
	if chk==0 then return ec and Duel.IsExistingTarget(c75886890.filter2,tp,LOCATION_GRAVE,0,1,nil,ec) end
	-- 提示发动玩家从墓地选择1张装备魔法卡。
	Duel.Hint(HINT_SELECTMSG,tp,aux.Stringid(75886890,2))  --"请选择一张装备魔法卡"
	-- 从自己墓地选择1张装备怪兽 ec 可以装备的装备魔法卡作为取对象目标。
	Duel.SelectTarget(tp,c75886890.filter2,tp,LOCATION_GRAVE,0,1,1,nil,e:GetLabelObject())
	e:GetLabelObject():CreateEffectRelation(e)
end
-- ②效果结算函数：取出对象装备魔法卡与记录的装备怪兽 ec，若对象卡仍与效果有联系则将其装备给 ec；【脚本缺陷/YGO382】缺少 not tc:IsForbidden() 校验。
function c75886890.eqop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时选取的1张墓地装备魔法卡对象。
	local tc=Duel.GetFirstTarget()
	local ec=e:GetLabelObject()
	if tc:IsRelateToEffect(e) then
		-- 【真实脚本缺陷/YGO382】从墓地等场外位置经 Duel.Equip 置入场上装备时，filter2 与 eqop2 均缺少 not c:IsForbidden() 校验；ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，违背禁止令相关裁定(fid=14185/14310)，应补上 not c:IsForbidden()（且顺带宜校验 ec 是否仍表侧与效果有联系）。
		Duel.Equip(tp,tc,ec)
	end
end
