--森羅の葉心棒 ブレイド
-- 效果：
-- ①：这张卡战斗破坏对方怪兽送去墓地时才能发动。自己卡组最上面的卡翻开，那张卡是植物族怪兽的场合，那只怪兽送去墓地。不是的场合，那张卡回到卡组最下面。
-- ②：卡组的这张卡被效果翻开送去墓地的场合才能发动。墓地的这张卡加入手卡。
function c11682713.initial_effect(c)
	-- ①：这张卡战斗破坏对方怪兽送去墓地时才能发动。自己卡组最上面的卡翻开，那张卡是植物族怪兽的场合，那只怪兽送去墓地。不是的场合，那张卡回到卡组最下面。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(11682713,0))  --"翻开卡组"
	e1:SetCategory(CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_BATTLE_DESTROYING)
	-- 使用aux.bdogcon作为①效果的发动条件，确认这张卡与本次战斗有关、战斗破坏了对方怪兽且该怪兽已送去墓地
	e1:SetCondition(aux.bdogcon)
	e1:SetTarget(c11682713.target)
	e1:SetOperation(c11682713.operation)
	c:RegisterEffect(e1)
	-- ②：卡组的这张卡被效果翻开送去墓地的场合才能发动。墓地的这张卡加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(11682713,1))  --"加入手卡"
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCondition(c11682713.tdcon)
	e2:SetTarget(c11682713.tdtg)
	e2:SetOperation(c11682713.tdop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件检查：确认自己是否能将卡组顶端1张卡送去墓地
function c11682713.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以将卡组最上面1张卡送去墓地（如空卡组或受到禁止堆墓影响时返回false）
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end
end
-- 执行①效果处理：翻开卡组最上面1张卡，若是植物族怪兽则送去墓地，否则放回卡组最下面
function c11682713.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次检查自己是否能将卡组顶端1张卡送去墓地，不能则中止
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 将自己卡组最上面的1张卡翻开确认
	Duel.ConfirmDecktop(tp,1)
	-- 获取自己卡组最上面1张卡构成的卡片组
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	if tc:IsRace(RACE_PLANT) then
		-- 关闭紧接着下一次操作的洗卡检查，以免送去墓地后触发不必要的卡组洗切
		Duel.DisableShuffleCheck()
		-- 将翻开的植物族怪兽以效果且翻开（REASON_EFFECT+REASON_REVEAL）为原因送去墓地
		Duel.SendtoGrave(g,REASON_EFFECT+REASON_REVEAL)
	else
		-- 若翻开的不是植物族怪兽，则将该卡移动到自己卡组最下面
		Duel.MoveSequence(tc,SEQ_DECKBOTTOM)
	end
end
-- 判断②效果的发动条件：这张卡是否是从卡组（LOCATION_DECK）因效果翻开（REASON_REVEAL）而被送去墓地
function c11682713.tdcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_DECK) and c:IsReason(REASON_REVEAL)
end
-- ②效果的发动条件检查与操作信息设置：确认自身可以加入手卡并登记CATEGORY_TOHAND
function c11682713.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToHand() end
	-- 设置操作信息：预计将墓地的这张卡加入手卡（CATEGORY_TOHAND）
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,e:GetHandler(),1,0,0)
end
-- 执行②效果处理：若这张卡仍与效果保持联系，则加入手卡并向对方确认
function c11682713.tdop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将墓地的这张卡以效果为原因加入持有者手卡（【脚本缺陷/YGO402】e2 注册时未调用 e2:SetCategory(CATEGORY_TOHAND)，尽管 tdtg 已设置 CATEGORY_TOHAND 的 OperationInfo，但缺少 SetCategory 可能导致依赖 Effect.IsHasCategory(CATEGORY_TOHAND) 的检测失效，应补充 e2:SetCategory(CATEGORY_TOHAND)）
		Duel.SendtoHand(e:GetHandler(),nil,REASON_EFFECT)
		-- 将加入手卡的这张卡给对方确认
		Duel.ConfirmCards(1-tp,e:GetHandler())
	end
end
