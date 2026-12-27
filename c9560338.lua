--魔導冥士 ラモール
-- 效果：
-- 这张卡召唤·特殊召唤成功时才能发动。自己墓地的名字带有「魔导书」的魔法卡种类的以下效果适用。「魔导冥士 拉莫尔」的效果1回合只能使用1次。
-- ●3种类以上：这张卡的攻击力上升600。
-- ●4种类以上：从卡组把1张名字带有「魔导书」的魔法卡加入手卡。
-- ●5种类以上：从卡组把1只魔法师族·暗属性·5星以上的怪兽特殊召唤。
function c9560338.initial_effect(c)
	-- 对应效果原文：「这张卡召唤·特殊召唤成功时才能发动。自己墓地的名字带有「魔导书」的魔法卡种类的以下效果适用。「魔导冥士 拉莫尔」的效果1回合只能使用1次。●3种类以上：这张卡的攻击力上升600。●4种类以上：从卡组把1张名字带有「魔导书」的魔法卡加入手卡。●5种类以上：从卡组把1只魔法师族·暗属性·5星以上的怪兽特殊召唤。」注册诱发选发效果e1（由e2克隆响应特召成功）。【脚本缺陷】：e1:SetCategory遗漏了CATEGORY_SEARCH（克隆的e2也受影响），而4种类以上分支会从卡组检索「魔导书」魔法卡加入手卡且efftg已声明CATEGORY_TOHAND+LOCATION_DECK，应补充CATEGORY_SEARCH
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(9560338,0))  --"多种类效果"
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetCountLimit(1,9560338)
	e1:SetTarget(c9560338.efftg)
	e1:SetOperation(c9560338.effop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
end
-- 种类统计过滤函数：判定卡片c是否为卡名含有「魔导书」（0x106e）的魔法卡
function c9560338.cfilter(c)
	return c:IsSetCard(0x106e) and c:IsType(TYPE_SPELL)
end
-- 检索过滤函数：判定卡片c是否为「魔导书」魔法卡且可以加入手卡
function c9560338.filter1(c)
	return c:IsSetCard(0x106e) and c:IsType(TYPE_SPELL) and c:IsAbleToHand()
end
-- 特召过滤函数：判定卡片c是否为魔法师族、暗属性、5星以上且可被特殊召唤的怪兽
function c9560338.filter2(c,e,tp)
	return c:IsRace(RACE_SPELLCASTER) and c:IsAttribute(ATTRIBUTE_DARK)
		and c:IsLevelAbove(5) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果目标函数：统计己方墓地「魔导书」魔法卡种类数，至少3种类才能发动；4种类以上登记从卡组加入手卡的操作信息，5种类以上登记从卡组特殊召唤的操作信息
function c9560338.efftg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取己方墓地中所有「魔导书」魔法卡组成的卡片组g
	local g=Duel.GetMatchingGroup(c9560338.cfilter,tp,LOCATION_GRAVE,0,nil)
	if chk==0 then return g:GetClassCount(Card.GetCode)>=3 end
	local ct=g:GetClassCount(Card.GetCode)
	if ct>=4 then
		-- 4种类以上时登记当前连锁的操作信息：预计从己方卡组把1张卡加入手卡（CATEGORY_TOHAND）。【脚本缺陷】：此处声明了CATEGORY_TOHAND+LOCATION_DECK且effop确实从卡组检索加入手卡，但e1:SetCategory（及克隆的e2）未包含CATEGORY_SEARCH，会导致依赖CATEGORY_SEARCH判定检索效果的系统/卡片检测失效，应在e1:SetCategory中补充CATEGORY_SEARCH
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
	end
	if ct>=5 then
		-- 5种类以上时登记当前连锁的操作信息：预计从己方卡组特殊召唤1只怪兽
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
	end
end
-- 效果处理函数：按效果处理时自己墓地「魔导书」魔法卡的种类数依次适用攻击力上升600、检索「魔导书」魔法卡、特殊召唤魔法师族·暗属性·5星以上怪兽的效果
function c9560338.effop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取己方墓地中所有「魔导书」魔法卡组成的卡片组g
	local g=Duel.GetMatchingGroup(c9560338.cfilter,tp,LOCATION_GRAVE,0,nil)
	local ct=g:GetClassCount(Card.GetCode)
	if ct>=3 and c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 对应效果原文：「●3种类以上：这张卡的攻击力上升600。」为这张卡注册不可被无效外重置影响的攻击力上升600的自身永续效果
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(600)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
	if ct>=4 then
		-- 调用Duel.BreakEffect()中断效果，使之后的检索处理与前面的攻击力上升视为不同时处理
		Duel.BreakEffect()
		-- 向发动玩家tp发送选择提示消息（HINTMSG_ATOHAND），提示其选择要加入手牌的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让发动玩家tp从己方卡组选择1张满足filter1的「魔导书」魔法卡
		local g=Duel.SelectMatchingCard(tp,c9560338.filter1,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 以效果原因将选中的「魔导书」魔法卡g加入手卡
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 向对方玩家（1-tp）公开确认从卡组加入手卡的卡g
			Duel.ConfirmCards(1-tp,g)
		end
	end
	-- 判定墓地「魔导书」魔法卡种类数是否至少5种类且己方怪兽区存在空位
	if ct>=5 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		-- 调用Duel.BreakEffect()中断效果，使之后的特殊召唤处理与前面的效果视为不同时处理
		Duel.BreakEffect()
		-- 向发动玩家tp发送选择提示消息（HINTMSG_SPSUMMON），提示其选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让发动玩家tp从己方卡组选择1只满足filter2的魔法师族·暗属性·5星以上怪兽
		local g=Duel.SelectMatchingCard(tp,c9560338.filter2,tp,LOCATION_DECK,0,1,1,nil,e,tp)
		if g:GetCount()>0 then
			-- 将选中的怪兽g以表侧表示特殊召唤到己方场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
