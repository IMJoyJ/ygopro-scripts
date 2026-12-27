--新鋭の女戦士
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己的其他的战士族怪兽和对方的表侧表示怪兽进行战斗的攻击宣言时，把手卡·场上的这张卡送去墓地才能发动。那只对方怪兽的攻击力直到回合结束时下降那自身原本攻击力数值。
-- ②：把墓地的这张卡除外，以自己墓地1只战士族·地属性怪兽为对象才能发动。那只怪兽加入手卡。
function c86028783.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：自己的其他的战士族怪兽和对方的表侧表示怪兽进行战斗的攻击宣言时，把手卡·场上的这张卡送去墓地才能发动。那只对方怪兽的攻击力直到回合结束时下降那自身原本攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_HAND+LOCATION_MZONE)
	e1:SetCountLimit(1,86028783)
	e1:SetCondition(c86028783.atkcon)
	e1:SetCost(c86028783.atkcost)
	e1:SetOperation(c86028783.atkop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：把墓地的这张卡除外，以自己墓地1只战士族·地属性怪兽为对象才能发动。那只怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1,86028784)
	-- 设置发动代价：将墓地中的这张卡除外（使用辅助函数aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c86028783.thtg)
	e2:SetOperation(c86028783.thop)
	c:RegisterEffect(e2)
end
-- ①效果发动条件：获取我方与对方进行战斗的怪兽，确认双方存在且我方怪兽不是这张卡自身、双方均为表侧表示且我方怪兽为战士族。【关于YGO399核实】静态分析提示未校验对方怪兽攻击力>0；但本卡实际是使对方攻击力下降其自身原本攻击力(-GetBaseAttack())而非欧尼斯特式增益，且官方FAQ(cid=16947)无相关限制裁定，此处按引擎现有实现属低风险Info提示（严格来说仅在对方当前/原本攻击力为0且无变化时存在可否空发的边界裁定关注点）。
function c86028783.atkcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取由玩家tp操控的正处于战斗中的怪兽a，以及与a进行战斗的对方怪兽d。
	local a,d=Duel.GetBattleMonster(tp)
	return a and d and a~=c and a:IsFaceup() and a:IsRace(RACE_WARRIOR) and d:IsFaceup()
end
-- ①效果发动代价：检查并把手卡或场上的这张卡作为cost送去墓地。
function c86028783.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToGraveAsCost() end
	-- 把这张卡作为发动代价送去墓地。
	Duel.SendtoGrave(e:GetHandler(),REASON_COST)
end
-- ①效果处理：重新获取对方的战斗怪兽，若仍与本次战斗关联，则使其攻击力直到回合结束时下降自身原本攻击力的数值。
function c86028783.atkop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取由对方(1-tp)操控的正处于战斗中的怪兽。
	local tc=Duel.GetBattleMonster(1-tp)
	if tc and tc:IsRelateToBattle() then
		-- 那只对方怪兽的攻击力直到回合结束时下降那自身原本攻击力数值。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(-tc:GetBaseAttack())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		tc:RegisterEffect(e1)
	end
end
-- ②效果目标过滤函数：筛选种族为战士族、属性为地属性且可以加入手卡的怪兽。
function c86028783.filter(c)
	return c:IsRace(RACE_WARRIOR) and c:IsAttribute(ATTRIBUTE_EARTH) and c:IsAbleToHand()
end
-- ②效果目标选择与操作信息设置：校验或让玩家选择自己墓地1只除这张卡自身外的战士族·地属性怪兽作为对象，并设置回手的操作信息。
function c86028783.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c86028783.filter(chkc) end
	-- 发动条件检查：确认自己墓地存在至少1只除这张卡自身外的战士族·地属性且可加入手卡的怪兽。
	if chk==0 then return Duel.IsExistingTarget(c86028783.filter,tp,LOCATION_GRAVE,0,1,e:GetHandler()) end
	-- 提示玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己墓地选择1只除这张卡自身外的战士族·地属性怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,c86028783.filter,tp,LOCATION_GRAVE,0,1,1,e:GetHandler())
	-- 设置连锁操作信息：预计将选中的1张目标卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ②效果处理：取得发动时指定的对象卡，若仍与效果保持关联则将其加入手卡。
function c86028783.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁指定的目标卡。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽以效果原因加入其持有者的手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
