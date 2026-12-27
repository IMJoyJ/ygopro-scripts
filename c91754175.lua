--犬タウルス
-- 效果：
-- ①：1回合1次，这张卡和对方怪兽进行战斗的伤害计算时才能发动。从手卡·卡组把1只兽族·兽战士族·鸟兽族怪兽送去墓地，这张卡的攻击力直到战斗阶段结束时上升送去墓地的那只怪兽的等级×100。
function c91754175.initial_effect(c)
	-- ①：1回合1次，这张卡和对方怪兽进行战斗的伤害计算时才能发动。从手卡·卡组把1只兽族·兽战士族·鸟兽族怪兽送去墓地，这张卡的攻击力直到战斗阶段结束时上升送去墓地的那只怪兽的等级×100。（注：第39行SetReset缺少RESET_DISABLE，详见id 12）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(91754175,0))  --"是否发动「人犬兽」的效果？"
	e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetCondition(c91754175.condition)
	e1:SetTarget(c91754175.target)
	e1:SetOperation(c91754175.operation)
	c:RegisterEffect(e1)
end
-- 定义①效果的发动条件：这张卡正与对方怪兽进行战斗（存在战斗对象怪兽，非直接攻击）。
function c91754175.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetBattleTarget()
end
-- 过滤条件：筛选属于兽族、兽战士族或鸟兽族且能够以效果送去墓地的怪兽。
function c91754175.tgfilter(c)
	return c:IsRace(RACE_BEAST+RACE_BEASTWARRIOR+RACE_WINDBEAST) and c:IsAbleToGrave()
end
-- ①效果的发动合法性检查与操作信息声明，确认手卡·卡组存在可送墓的指定种族怪兽。
function c91754175.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己手卡或卡组中是否存在至少1只满足种族条件且可送去墓地的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c91754175.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil) end
	-- 声明本效果会把1张卡从自己手卡或卡组送去墓地（不取对象，处理时再选择）。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ①效果的处理流程：从手卡·卡组选1只指定种族怪兽送墓，确认进入墓地且自身仍与战斗关联并呈表侧表示后，使自身攻击力直到战斗阶段结束时上升其等级×100（与官方FAQ同时处理裁定一致；第39行缺少RESET_DISABLE）。
function c91754175.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动方提示选择要送去墓地的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让发动方从自己手卡或卡组中选择1只满足条件的兽族·兽战士族·鸟兽族怪兽。
	local g=Duel.SelectMatchingCard(tp,c91754175.tgfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil)
	local c=e:GetHandler()
	local tc=g:GetFirst()
	-- 以效果将选中的怪兽送去墓地，并确认其实际进入了墓地（若受「大宇宙」等影响被除外则不加攻，符合官方FAQ 17007）。
	if tc and Duel.SendtoGrave(tc,REASON_EFFECT)~=0 and tc:IsLocation(LOCATION_GRAVE)
		and c:IsRelateToBattle() and c:IsFaceup() then
		local lv=tc:GetLevel()
		-- 这张卡的攻击力直到战斗阶段结束时上升送去墓地的那只怪兽的等级×100。（注：第39行SetReset缺少RESET_DISABLE，详见id 12）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(lv*100)
		-- 【真实缺陷/YGO401（低频边界）】该效果是自身发动的怪兽效果且仅提升自身攻击力（EFFECT_TYPE_SINGLE且owner==handler），未包含RESET_DISABLE；据官方FAQ 18191及ocgcore/card.cpp:1749-1750、effect.cpp:76，效果无效期间虽会被暂时屏蔽，但不会被移除重置。若同一战斗阶段内先被无效、随后无效提前解除（如《技能抽取》在同战阶离场），攻击力会错误回弹恢复（持续至回合结束的无限泡影/效果遮蒙者则多与PHASE_BATTLE重置重合）。建议补充+RESET_DISABLE。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_BATTLE)
		c:RegisterEffect(e1)
	end
end
