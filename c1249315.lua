--聖光の宣告者
-- 效果：
-- 2星怪兽×2
-- 这个卡名的效果1回合只能使用1次。
-- ①：把这张卡1个超量素材取除，以自己墓地1只怪兽为对象才能发动。那只怪兽加入手卡。那之后，选1张手卡回到卡组。
function c1249315.initial_effect(c)
	-- 定义超量召唤手续：使用2只2星怪兽进行叠放超量召唤（2星怪兽×2）
	aux.AddXyzProcedure(c,nil,2,2)
	c:EnableReviveLimit()
	-- 这个卡名的效果1回合只能使用1次。①：把这张卡1个超量素材取除，以自己墓地1只怪兽为对象才能发动。那只怪兽加入手卡。那之后，选1张手卡回到卡组。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1249315,0))  --"加入手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,1249315)
	e2:SetCost(c1249315.thcost)
	e2:SetTarget(c1249315.thtg)
	e2:SetOperation(c1249315.thop)
	c:RegisterEffect(e2)
end
-- ①效果的代价函数：检查并取除这张卡的1个超量素材
function c1249315.thcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- 对象过滤函数：检查墓地卡片是否为怪兽且能加入手卡
function c1249315.thfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToHand()
end
-- ①效果的取对象与发动检查：在自己墓地选择1只符合条件的怪兽作为对象，并登记加入手卡的操作信息
function c1249315.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and c1249315.thfilter(chkc) end
	-- 检查自己墓地是否存在至少1只可成为对象且能加入手卡的怪兽
	if chk==0 then return Duel.IsExistingTarget(c1249315.thfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向己方玩家发送选择提示：“请选择要返回手牌的卡”
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RTOHAND)  --"请选择要返回手牌的卡"
	-- 让己方从自己墓地选择1只满足条件的怪兽设为效果对象
	local g=Duel.SelectTarget(tp,c1249315.thfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：预计将对象怪兽加入手卡
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,1,0,0)
end
-- ①效果的处理函数：将对象怪兽加入手卡，成功进入手卡后再选1张手卡洗回卡组
function c1249315.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地怪兽对象
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡仍与当前效果有关联，且成功加入己方手卡并当前位于手卡中
	if tc:IsRelateToEffect(e) and Duel.SendtoHand(tc,nil,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_HAND) then
		-- 向己方玩家发送选择提示：“请选择要返回卡组的卡”
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		-- 从己方所有手卡中让玩家选择1张卡（含刚加入手卡的那只怪兽）
		local g=Duel.GetFieldGroup(tp,LOCATION_HAND,0):Select(tp,1,1,nil)
		if g:GetCount()>0 then
			-- 中断当前效果处理，使加入手卡与回卡组洗牌视为不同时处理
			Duel.BreakEffect()
			-- 将所选的1张手卡以效果送回持有者卡组并洗牌；【脚本缺陷/YGO402】回到卡组是①效果的必然处理，但 e2:SetCategory(CATEGORY_TOHAND) 漏写了 CATEGORY_TODECK（且 thtg 中也未设置 CATEGORY_TODECK 的 SetOperationInfo），导致依赖回卡组分类检测的连锁效果可能无法正确识别此效果
			Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
		end
	end
end
