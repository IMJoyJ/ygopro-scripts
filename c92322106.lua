--海晶乙女の礁湖
local s,id,o=GetID()
-- 初始化卡片效果：注册发动时检索、对方结束阶段回收水属性怪兽以及送墓自身从墓地除外素材进行仪式召唤的3个效果。
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：作为这张卡发动时的效果处理，可以从卡组把1只电子界族·水属性怪兽加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：1回合1次，对方的结束阶段才能发动。从自己墓地·除外状态把1只以上最多3只水属性怪兽回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_END)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(s.tdcon)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
	-- ③：把魔法与陷阱区域表侧表示的这张卡送去墓地才能发动。等级合计直到变成仪式召唤的怪兽的等级以上为止，把自己的墓地的水属性怪兽除外，从手卡把1只电子界族·水属性仪式怪兽仪式召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(s.ritcost)
	-- 设置③效果的目标处理函数，使用终极仪式召唤模板检查并指定以仅从墓地除外水属性怪兽为素材、从手卡仪式召唤等级以上的电子界族·水属性仪式怪兽。
	e3:SetTarget(aux.RitualUltimateTarget(s.ritfilter,Card.GetLevel,"Greater",LOCATION_HAND,s.gyfilter,s.nomat))
	-- 设置③效果的效果处理函数，执行将墓地水属性怪兽除外并从手卡仪式召唤电子界族·水属性仪式怪兽的流程。
	e3:SetOperation(aux.RitualUltimateOperation(s.ritfilter,Card.GetLevel,"Greater",LOCATION_HAND,s.gyfilter,s.nomat))
	c:RegisterEffect(e3)
end
-- 过滤条件：判断是否为可加入手卡的电子界族·水属性怪兽。
function s.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsRace(RACE_CYBERSE) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsAbleToHand()
end
-- ①效果的处理函数：卡组存在满足条件的怪兽且玩家选择发动时，从卡组检索1只电子界族·水属性怪兽加入手卡并向对方公开确认。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己卡组中是否存在可加入手卡的电子界族·水属性怪兽。
	if Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil)
		-- 询问自己是否要执行从卡组检索怪兽的可选处理。
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then
		-- 向自己发送提示信息，要求选择要加入手卡的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		-- 让自己从卡组中选择1只满足条件的电子界族·水属性怪兽。
		local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
		if g:GetCount()>0 then
			-- 以效果为原因将选中的怪兽加入自己手卡。
			Duel.SendtoHand(g,nil,REASON_EFFECT)
			-- 给对方玩家确认加入手卡的怪兽。
			Duel.ConfirmCards(1-tp,g)
		end
	end
end
-- ②效果的发动条件函数：判断是否处于对方的回合。
function s.tdcon(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否不是自己（即对方回合）。
	return Duel.GetTurnPlayer()~=tp
end
-- 过滤条件：判断是否为在墓地或表侧除外状态、可返回卡组的水属性怪兽。
function s.tdfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAttribute(ATTRIBUTE_WATER) and c:IsAbleToDeck()
		and c:IsFaceupEx()
end
-- ②效果的目标设定函数：检查墓地或除外状态是否存在可返回卡组的水属性怪兽，并登记回卡组操作信息。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在发动可行性检查时，确认自己墓地或除外区至少有1只可返回卡组的水属性怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil) end
	-- 向引擎登记连锁操作信息：将自己墓地或除外区的至少1张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE+LOCATION_REMOVED)
end
-- ②效果的处理函数：从自己墓地·除外状态选择1到3只受王家长眠之谷判定保护的水属性怪兽，显示选择动画后洗回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 向自己发送提示信息，要求选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让自己在自己墓地和除外区中选择1到3只不受王家长眠之谷影响的水属性怪兽。
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.tdfilter),tp,LOCATION_GRAVE+LOCATION_REMOVED,0,1,3,nil)
	if g:GetCount()>0 then
		-- 为选中的怪兽播放被选为对象的提示动画。
		Duel.HintSelection(g)
		-- 以效果为原因将选中的怪兽全部洗回持有者的卡组。
		Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
	end
end
-- ③效果的代价函数：检查表侧表示的这张卡能否作为代价送去墓地，并将自身送去墓地。
function s.ritcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsFaceup() and c:IsAbleToGraveAsCost() end
	-- 将效果处理卡（自身）作为发动代价送去墓地。
	Duel.SendtoGrave(c,REASON_COST)
end
-- 仪式怪兽过滤条件：判断是否为电子界族·水属性怪兽。
function s.ritfilter(c)
	return c:IsRace(RACE_CYBERSE) and c:IsAttribute(ATTRIBUTE_WATER)
end
-- 墓地仪式素材过滤条件：判断是否为水属性怪兽。
function s.gyfilter(c)
	return c:IsAttribute(ATTRIBUTE_WATER)
end
-- 常规手卡或场上仪式素材过滤条件：恒返回false，禁止使用墓地除外以外的通常素材。
function s.nomat(c)
	return false
end
