--光の霊堂
-- 效果：
-- ①：只要这张卡在场地区域存在，自己在通常召唤外加上只有1次，自己主要阶段可以把1只光属性·1星调整召唤。
-- ②：1回合1次，以自己场上1只表侧表示怪兽为对象才能发动。从手卡·卡组把1只通常怪兽送去墓地，作为对象的怪兽的攻击力·守备力直到回合结束时上升送去墓地的怪兽的等级×100。
-- ③：把墓地的这张卡除外才能发动。从卡组把1张「毁灭之爆裂疾风弹」加入手卡。
function c24382602.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：只要这张卡在场地区域存在，自己在通常召唤外加上只有1次，自己主要阶段可以把1只光属性·1星调整召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(24382602,0))  --"使用「光之灵堂」的效果召唤"
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_EXTRA_SUMMON_COUNT)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_HAND+LOCATION_MZONE,0)
	e2:SetTarget(c24382602.extg)
	c:RegisterEffect(e2)
	-- ②：1回合1次，以自己场上1只表侧表示怪兽为对象才能发动。从手卡·卡组把1只通常怪兽送去墓地，作为对象的怪兽的攻击力·守备力直到回合结束时上升送去墓地的怪兽的等级×100。【缺陷警告 YGO402】：e3 注册时未调用 SetCategory，缺少 CATEGORY_TOGRAVE（atktg 中已设置 OperationInfo，但 Effect.IsHasCategory 分类检测会漏判送墓属性）。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_FZONE)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCountLimit(1)
	e3:SetTarget(c24382602.atktg)
	e3:SetOperation(c24382602.atkop)
	c:RegisterEffect(e3)
	-- ③：把墓地的这张卡除外才能发动。从卡组把1张「毁灭之爆裂疾风弹」加入手卡。
	local e4=Effect.CreateEffect(c)
	e4:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e4:SetType(EFFECT_TYPE_IGNITION)
	e4:SetRange(LOCATION_GRAVE)
	-- 设置发动代价：将墓地的这张卡除外（使用 aux.bfgcost 快捷函数）。
	e4:SetCost(aux.bfgcost)
	e4:SetTarget(c24382602.thtg)
	e4:SetOperation(c24382602.thop)
	c:RegisterEffect(e4)
end
-- 过滤函数：判定怪兽是否为光属性·1星·调整怪兽。
function c24382602.extg(e,c)
	return c:IsType(TYPE_TUNER) and c:IsAttribute(ATTRIBUTE_LIGHT) and c:IsLevel(1)
end
-- 过滤函数：判定卡片是否为表侧表示。
function c24382602.tgfilter(c)
	return c:IsFaceup()
end
-- 过滤函数：判定卡片是否为可以送去墓地的通常怪兽。
function c24382602.filter(c)
	return c:IsType(TYPE_NORMAL) and c:IsType(TYPE_MONSTER) and c:IsAbleToGrave()
end
-- ②效果的 Target 检查与取对象函数：先校验 chkc 是否为自己场上表侧表示怪兽，再检查发动条件。
function c24382602.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c24382602.tgfilter(chkc) end
	-- 检查自己场上是否存在至少1只表侧表示怪兽可作为对象。
	if chk==0 then return Duel.IsExistingTarget(c24382602.tgfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 并且检查自己手卡·卡组中是否存在至少1只可送去墓地的通常怪兽。
		and Duel.IsExistingMatchingCard(c24382602.filter,tp,LOCATION_DECK+LOCATION_HAND,0,1,nil) end
	-- 向操作玩家发出提示信息：请选择表侧表示的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家从自己怪兽区选择1只表侧表示怪兽作为效果对象。
	Duel.SelectTarget(tp,c24382602.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 设置操作信息：预计从自己手卡·卡组把1张卡送去墓地（CATEGORY_TOGRAVE）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ②效果的 Operation 处理函数：从手卡·卡组把1只通常怪兽送去墓地，若成功且对象仍在场表侧表示，则令对象攻守上升其等级×100直到回合结束。
function c24382602.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 向操作玩家发出提示信息：请选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己卡组·手卡中选择1只符合条件的通常怪兽。
	local g=Duel.SelectMatchingCard(tp,c24382602.filter,tp,LOCATION_DECK+LOCATION_HAND,0,1,1,nil)
	if g:GetCount()>0 then
		local gc=g:GetFirst()
		local lv=gc:GetLevel()
		-- 将选中的通常怪兽以效果送去墓地，并确认其实际进入墓地且原对象仍与效果有关联并处于表侧表示。【缺陷警告 YGO402】：此处调用了 Duel.SendtoGrave，但所属发动型效果 e3 未调用 SetCategory(CATEGORY_TOGRAVE)，导致依赖 Effect.IsHasCategory 的效果或工具无法识别此效果包含送墓分类（atktg 虽已设 OperationInfo）。
		if Duel.SendtoGrave(gc,REASON_EFFECT)~=0 and gc:IsLocation(LOCATION_GRAVE) and tc:IsRelateToEffect(e) and tc:IsFaceup() then
			-- 作为对象的怪兽的攻击力·守备力直到回合结束时上升送去墓地的怪兽的等级×100。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_UPDATE_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			e1:SetValue(lv*100)
			tc:RegisterEffect(e1)
			local e2=e1:Clone()
			e2:SetCode(EFFECT_UPDATE_DEFENSE)
			tc:RegisterEffect(e2)
		end
	end
end
-- 过滤函数：判定卡片是否为卡号 17655904（「毁灭之爆裂疾风弹」）且可加入手卡。
function c24382602.thfilter(c)
	return c:IsCode(17655904) and c:IsAbleToHand()
end
-- ③效果的 Target 函数：检查卡组中是否存在可加入手卡的「毁灭之爆裂疾风弹」并设置操作信息。
function c24382602.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组中是否存在至少1张符合条件的「毁灭之爆裂疾风弹」。
	if chk==0 then return Duel.IsExistingMatchingCard(c24382602.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置操作信息：预计从自己卡组把1张卡加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果的 Operation 函数：从卡组选择1张「毁灭之爆裂疾风弹」加入手卡并给对方确认。
function c24382602.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向操作玩家发出提示信息：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组中选择1张可加入手卡的「毁灭之爆裂疾风弹」。
	local g=Duel.SelectMatchingCard(tp,c24382602.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的「毁灭之爆裂疾风弹」以效果加入手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的卡向对方玩家确认。
		Duel.ConfirmCards(1-tp,g)
	end
end
