--ブラックマンバ
-- 效果：
-- 这个卡名的①的方法的特殊召唤1回合只能有1次，②的效果1回合只能使用1次。
-- ①：自己场上有爬虫类族怪兽存在的场合，这张卡可以从手卡特殊召唤。
-- ②：这张卡召唤·特殊召唤成功的场合，以对方场上1只怪兽为对象才能发动。从卡组把1只爬虫类族怪兽送去墓地，作为对象的怪兽的表示形式变更。
function c86469231.initial_effect(c)
	-- 这个卡名的①的方法的特殊召唤1回合只能有1次。①：自己场上有爬虫类族怪兽存在的场合，这张卡可以从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(86469231,0))
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC)
	e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,86469231+EFFECT_COUNT_CODE_OATH)
	e1:SetCondition(c86469231.spcon)
	c:RegisterEffect(e1)
	-- ②的效果1回合只能使用1次。②：这张卡召唤·特殊召唤成功的场合，以对方场上1只怪兽为对象才能发动。从卡组把1只爬虫类族怪兽送去墓地，作为对象的怪兽的表示形式变更。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(86469231,1))
	e2:SetCategory(CATEGORY_TOGRAVE+CATEGORY_POSITION)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,86469232)
	e2:SetTarget(c86469231.tgtg)
	e2:SetOperation(c86469231.tgop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
end
-- 筛选场上表侧表示的爬虫类族怪兽
function c86469231.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_REPTILE)
end
-- ①特殊召唤手续的发动条件：自己场上有空位且存在表侧爬虫类族怪兽
function c86469231.spcon(e,c)
	if c==nil then return true end
	local tp=c:GetControler()
	-- 检查己方主要怪兽区是否存在可用空位
	return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查己方主要怪兽区是否存在表侧表示的爬虫类族怪兽
		and Duel.IsExistingMatchingCard(c86469231.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 筛选卡组中可送去墓地的爬虫类族怪兽
function c86469231.tgfilter(c)
	return c:IsRace(RACE_REPTILE) and c:IsAbleToGrave()
end
-- 筛选场上可改变表示形式的怪兽
function c86469231.posfilter(c)
	return c:IsCanChangePosition()
end
-- ②效果的对象转移校验与发动条件检查
function c86469231.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【脚本缺陷/YGO304】对象转移校验缺少 chkc:IsControler(1-tp) 单侧控制者限定，与下方 Duel.IsExistingTarget(tp,0,LOCATION_MZONE,...) 及卡文“以对方场上1只怪兽为对象”矛盾；发生对象转移时可能错误允许自己场上的怪兽通过校验，应改为 chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and c86469231.posfilter(chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and c86469231.posfilter(chkc) end
	-- 检查对方主要怪兽区是否存在可成为对象并改变表示形式的怪兽
	if chk==0 then return Duel.IsExistingTarget(c86469231.posfilter,tp,0,LOCATION_MZONE,1,nil)
		-- 检查己方卡组是否存在可送去墓地的爬虫类族怪兽
		and Duel.IsExistingMatchingCard(c86469231.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 提示己方玩家选择要改变表示形式的怪兽
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)  --"请选择要改变表示形式的怪兽"
	-- 从对方主要怪兽区选择1只可改变表示形式的怪兽作为对象
	local g=Duel.SelectTarget(tp,c86469231.posfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 声明从己方卡组把1张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_DECK)
	-- 声明改变对象怪兽表示形式的操作信息
	Duel.SetOperationInfo(0,CATEGORY_POSITION,g,g:GetCount(),0,0)
end
-- ②效果的处理：从卡组将1只爬虫类族怪兽送去墓地，若成功进入墓地则变更对象怪兽表示形式
function c86469231.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示己方玩家选择要送去墓地的卡片
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 从己方卡组选择1只可送去墓地的爬虫类族怪兽
	local g=Duel.SelectMatchingCard(tp,c86469231.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	-- 将所选爬虫类族怪兽以效果原因送去墓地并确认其确实进入了墓地
	if g:GetCount()>0 and Duel.SendtoGrave(g,REASON_EFFECT)~=0 and g:GetFirst():IsLocation(LOCATION_GRAVE) then
		-- 获取发动时选定的对方怪兽对象
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 变更对象怪兽的表示形式（表攻/里攻转守备，表守/里守转表侧攻击）
			Duel.ChangePosition(tc,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
		end
	end
end
