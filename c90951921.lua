--先史遺産技術
-- 效果：
-- 选择自己墓地1只名字带有「先史遗产」的怪兽才能发动。选择的怪兽从游戏中除外。那之后，从自己卡组上面把2张卡确认，从那之中选1张加入手卡，剩下的卡送去墓地。「先史遗产技术」在1回合只能发动1张，这张卡发动的回合自己不能把名字带有「先史遗产」的怪兽以外的怪兽特殊召唤。
function c90951921.initial_effect(c)
	-- 选择自己墓地1只名字带有「先史遗产」的怪兽才能发动。选择的怪兽从游戏中除外。那之后，从自己卡组上面把2张卡确认，从那之中选1张加入手卡，剩下的卡送去墓地。「先史遗产技术」在1回合只能发动1张，这张卡发动的回合自己不能把名字带有「先史遗产」的怪兽以外的怪兽特殊召唤。（真实缺陷[YGO402]：e1的SetCategory漏标了CATEGORY_TOGRAVE，与卡文「剩下的卡送去墓地」及结算中的SendtoGrave不一致）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,90951921+EFFECT_COUNT_CODE_OATH)
	e1:SetCost(c90951921.cost)
	e1:SetTarget(c90951921.target)
	e1:SetOperation(c90951921.activate)
	c:RegisterEffect(e1)
	-- 注册自定义特殊召唤活动计数器90951921，用于判定本回合是否已特殊召唤过「先史遗产」以外的怪兽。（规则细节提示[YGO346]：counterfilter仅判定c:IsSetCard(0x70)而未校验c:IsFaceup()，按OCG裁定里侧特召的怪兽不具备公开字段信息，若此前里侧特召了「先史遗产」怪兽可能漏计数，建议补充c:IsFaceup()判定）
	Duel.AddCustomActivityCounter(90951921,ACTIVITY_SPSUMMON,c90951921.counterfilter)
end
-- 定义自定义活动计数器过滤函数：返回该怪兽是否属于「先史遗产」字段。（规则细节提示[YGO346]：未检查c:IsFaceup()，里侧特召的「先史遗产」怪兽不会被正确计为非「先史遗产」特召）
function c90951921.counterfilter(c)
	return c:IsSetCard(0x70)
end
-- 定义发动代价函数：检查本回合此前未进行过「先史遗产」以外的怪兽的特殊召唤，并施加本回合不能再特召「先史遗产」以外怪兽的誓约限制。
function c90951921.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动条件：本回合自己是否没有进行过满足counterfilter为false的特殊召唤。
	if chk==0 then return Duel.GetCustomActivityCount(90951921,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这张卡发动的回合自己不能把名字带有「先史遗产」的怪兽以外的怪兽特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c90951921.splimit)
	-- 向自己注册本回合生效的特殊召唤誓约限制效果e1。
	Duel.RegisterEffect(e1,tp)
end
-- 定义特殊召唤限制目标函数：禁止特殊召唤不带有「先史遗产」字段的怪兽。
function c90951921.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x70)
end
-- 定义墓地取对象过滤函数：筛选可从自己墓地除外的「先史遗产」怪兽。
function c90951921.filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsSetCard(0x70) and c:IsAbleToRemove()
end
-- 定义发动目标函数：检查自己能否将卡组顶端2张卡送去墓地、墓地是否存在符合条件的「先史遗产」怪兽以及卡组顶2张中是否存在可加入手卡的卡，并声明除外和加入手卡的操作信息。
function c90951921.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and c90951921.filter(chkc) end
	if chk==0 then
		-- 检查自己是否可以把卡组顶端2张卡送去墓地。
		if not Duel.IsPlayerCanDiscardDeck(tp,2)
			-- 检查自己墓地是否存在至少1只满足filter条件的可作为对象的「先史遗产」怪兽。
			or not Duel.IsExistingTarget(c90951921.filter,tp,LOCATION_GRAVE,0,1,nil) then return false end
		-- 获取自己卡组最上面的2张卡组成的卡片组。
		local g=Duel.GetDecktopGroup(tp,2)
		return g:FilterCount(Card.IsAbleToHand,nil)>0
	end
	-- 向自己发出选择提示，要求选择要从墓地除外的「先史遗产」怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 从自己墓地选择1只符合条件的「先史遗产」怪兽作为发动对象。
	local g=Duel.SelectTarget(tp,c90951921.filter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 设置操作信息：将选中的对象怪兽从自己墓地除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,tp,LOCATION_GRAVE)
	-- 设置操作信息：从自己卡组把1张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,0,LOCATION_DECK)
end
-- 定义结算操作函数：先将对象怪兽表侧除外，中断效果后确认卡组顶2张卡，选1张加入手卡并将剩余的卡送去墓地。
function c90951921.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的墓地对象怪兽。
	local tc=Duel.GetFirstTarget()
	-- 检查对象怪兽是否仍与效果有联系、将其表侧除外且确认成功，并再次确认自己仍可将卡组顶2张送去墓地。
	if tc:IsRelateToEffect(e) and Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)~=0 and Duel.IsPlayerCanDiscardDeck(tp,2) then
		-- 中断当前效果，使墓地除外与随后的卡组顶翻开处理视为不同时处理。
		Duel.BreakEffect()
		-- 获取自己卡组最上面的2张卡组成的卡片组。
		local g=Duel.GetDecktopGroup(tp,2)
		-- 仅向自己确认卡组最上面的2张卡。
		Duel.ConfirmCards(tp,g)
		if g:GetCount()>0 then
			-- 向自己发出选择提示，要求从翻开的卡中选择1张加入手卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
			local sg=g:FilterSelect(tp,Card.IsAbleToHand,1,1,nil)
			g:Sub(sg)
			if sg:GetCount()>0 then
				-- 禁用紧接着一次操作的洗卡检测，避免加入手卡时打乱剩余卡组顺序。
				Duel.DisableShuffleCheck()
				-- 将选中的1张卡以效果原因加入手卡。
				Duel.SendtoHand(sg,nil,REASON_EFFECT)
			end
			if g:GetCount()>0 then
				-- 禁用紧接着一次操作的洗卡检测。
				Duel.DisableShuffleCheck()
				-- 将剩下的卡以效果原因送去墓地。（真实缺陷[YGO402]：此处调用了Duel.SendtoGrave将剩余卡送去墓地，但e1:SetCategory仅含CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE，漏标了CATEGORY_TOGRAVE，会导致依赖Effect.GetCategory检测送墓分类的效果或AI漏判；应在e1:SetCategory中补充CATEGORY_TOGRAVE）
				Duel.SendtoGrave(g,REASON_EFFECT)
			end
		end
	end
end
