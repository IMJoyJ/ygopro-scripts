--ヴェノム・ショット
-- 效果：
-- 自己场上有「毒蛇王 维诺米隆」「毒蛇神 维诺米纳迦」或者名字带有「蛇毒」的怪兽表侧表示存在时才能发动。从自己卡组把1只爬虫类族怪兽送去墓地，给对方场上表侧表示存在的1只怪兽放置2个毒指示物。
function c60728397.initial_effect(c)
	-- 自己场上有「毒蛇王 维诺米隆」「毒蛇神 维诺米纳迦」或者名字带有「蛇毒」的怪兽表侧表示存在时才能发动。从自己卡组把1只爬虫类族怪兽送去墓地，给对方场上表侧表示存在的1只怪兽放置2个毒指示物。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DECKDES)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCondition(c60728397.condition)
	e1:SetTarget(c60728397.target)
	e1:SetOperation(c60728397.activate)
	c:RegisterEffect(e1)
end
c60728397.mentioned_counter={
	[0x1009]=true,
}
-- 定义过滤函数cfilter：筛选表侧表示的「毒蛇王 维诺米隆」「毒蛇神 维诺米纳迦」或「蛇毒」字段怪兽
function c60728397.cfilter(c)
	return c:IsFaceup() and (c:IsCode(72677437,8062132) or c:IsSetCard(0x50))
end
-- 定义效果e1的发动条件函数condition，检查自己怪兽区是否存在满足cfilter的表侧怪兽
function c60728397.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断自己怪兽区是否存在至少1只满足cfilter的怪兽
	return Duel.IsExistingMatchingCard(c60728397.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 定义过滤函数tgfilter：筛选可送去墓地的爬虫类族怪兽
function c60728397.tgfilter(c)
	return c:IsRace(RACE_REPTILE) and c:IsAbleToGrave()
end
-- 定义效果e1的target函数，校验对象转移、双方目标区域与堆墓/放指示物发动条件
function c60728397.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实缺陷 / YGO304】对象转移校验分支：卡文与同函数Duel.IsExistingTarget均限定对象为对方怪兽区（LOCATION_MZONE），但此处仅校验了IsControler(1-tp)与IsCanAddCounter(0x1009,2)，漏写了chkc:IsLocation(LOCATION_MZONE)；遇到暗迁士等转移对象效果时，可能非法转移到对方魔法·陷阱区等可放置指示物的表侧卡片上。正确写法应补上chkc:IsLocation(LOCATION_MZONE)。
	if chkc then return chkc:IsControler(1-tp) and chkc:IsCanAddCounter(0x1009,2) end
	-- 检查对方怪兽区是否存在至少1只可放置2个毒指示物（0x1009）的对象怪兽
	if chk==0 then return Duel.IsExistingTarget(Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,nil,0x1009,2)
		-- 同时检查自己卡组是否存在至少1只可送去墓地的爬虫类族怪兽
		and Duel.IsExistingMatchingCard(c60728397.tgfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 向玩家tp发送选择提示：请选择表侧表示的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
	-- 让玩家tp从对方怪兽区选择1只可放置2个毒指示物的怪兽作为效果对象
	local g=Duel.SelectTarget(tp,Card.IsCanAddCounter,tp,0,LOCATION_MZONE,1,1,nil,0x1009,2)
	-- 声明当前连锁包含放置毒指示物的CATEGORY_COUNTER操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_COUNTER,nil,1,0,0)
end
-- 定义效果e1的activate函数：从卡组送1只爬虫类族怪兽去墓地，再给对象怪兽放置2个毒指示物并触发蛇毒沼泽自定义事件
function c60728397.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 向玩家tp发送选择提示：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家tp从自己卡组选择1只可送去墓地的爬虫类族怪兽
	local g=Duel.SelectMatchingCard(tp,c60728397.tgfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 以效果原因将选中的爬虫类族怪兽送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT)
		-- 获取当前连锁取对象的对方怪兽tc
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) and tc:IsCanAddCounter(0x1009,2) and g:GetFirst():IsLocation(LOCATION_GRAVE) then
			local atk=tc:GetAttack()
			tc:AddCounter(0x1009,2)
			if atk>0 and tc:IsAttack(0) then
				-- 若毒指示物使tc攻击力由大于0变为0，手动触发自定义事件EVENT_CUSTOM+54306223（供「蛇毒沼泽」等检测破坏）
				Duel.RaiseEvent(tc,EVENT_CUSTOM+54306223,e,0,0,0,0)
			end
		end
	end
end
