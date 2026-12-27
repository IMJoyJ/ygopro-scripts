--ボティス
-- 效果：
-- ①：这张卡召唤成功时才能发动。从自己卡组上面把3张卡翻开。那之中有怪兽的场合，可以通过把那之内的1只除外来把那1只同名怪兽从卡组以及翻开的卡之中加入手卡。剩下的卡回到卡组。
-- ②：通常召唤的这张卡被送去墓地的回合的结束阶段才能发动。从自己卡组上面把3张卡翻开，用喜欢的顺序回到卡组上面。
function c75311421.initial_effect(c)
	-- ①：这张卡召唤成功时才能发动。从自己卡组上面把3张卡翻开。那之中有怪兽的场合，可以通过把那之内的1只除外来把那1只同名怪兽从卡组以及翻开的卡之中加入手卡。剩下的卡回到卡组。【缺陷/YGO402】效果会通过 Duel.Remove 除外怪兽，但 SetCategory 未包含 CATEGORY_REMOVE。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(c75311421.thtg)
	e1:SetOperation(c75311421.thop)
	c:RegisterEffect(e1)
	-- ②：通常召唤的这张卡被送去墓地的回合（记录通常召唤状态从怪兽区送去墓地的标识，供结束阶段的②效果判定）。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(c75311421.regcon)
	e2:SetOperation(c75311421.regop)
	c:RegisterEffect(e2)
	-- ②：通常召唤的这张卡被送去墓地的回合的结束阶段才能发动。从自己卡组上面把3张卡翻开，用喜欢的顺序回到卡组上面。【缺陷】seqtg 错误检测了对方卡组数量(0,LOCATION_DECK)而非自己卡组(LOCATION_DECK,0)。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1)
	e3:SetCondition(c75311421.seqcon)
	e3:SetTarget(c75311421.seqtg)
	e3:SetOperation(c75311421.seqop)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件与目标检查函数。
function c75311421.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查自己卡组是否有至少3张卡，且自己玩家能执行除外操作。
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=3 and Duel.IsPlayerCanRemove(tp) end
end
-- 可除外怪兽过滤函数：检查该卡是否为怪兽、能否被除外，且卡组中是否存在除其自身外的同名可加入手卡的卡。
function c75311421.rmfilter(c,g)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove() and g:IsExists(c75311421.thfilter,1,c,c:GetCode())
end
-- 检索目标过滤函数：检查卡片是否与指定卡号同名且能加入手卡。
function c75311421.thfilter(c,code)
	return c:IsCode(code) and c:IsAbleToHand()
end
-- ①效果的结算处理函数：翻开卡组顶3张，若有符合条件的怪兽则可选除外其中1只并将1只同名怪兽加入手卡，最后洗切卡组。
function c75311421.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次确认自己卡组至少有3张卡，不足3张则直接结束处理。
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)<3 then return end
	-- 翻开并向双方确认自己卡组最上面的3张卡。
	Duel.ConfirmDecktop(tp,3)
	-- 获取自己卡组最上面的3张卡组。
	local g=Duel.GetDecktopGroup(tp,3)
	-- 获取自己卡组内的全部卡片组。
	local dg=Duel.GetFieldGroup(tp,LOCATION_DECK,0)
	local sg=g:Filter(c75311421.rmfilter,nil,dg)
	-- 若翻开的卡中存在可除外且卡组有同名检索对象的怪兽，询问自己是否除外并检索同名卡。
	if sg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(75311421,0)) then  --"是否除外并检索同名卡？"
		-- 向自己发送选择要除外的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		local rc=sg:Select(tp,1,1,nil):GetFirst()
		-- 将选中的怪兽以表侧表示按效果除外。【真实缺陷/YGO402】此处为效果除外(REASON_EFFECT)，但 e1 的 SetCategory 仅写了 CATEGORY_TOHAND+CATEGORY_SEARCH，漏掉了 CATEGORY_REMOVE，可能导致检测除外分类的效果无法正确响应；应改为 CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_REMOVE。
		Duel.Remove(rc,POS_FACEUP,REASON_EFFECT)
		-- 向自己发送选择要加入手卡的卡的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
		local tc=dg:FilterSelect(tp,c75311421.thfilter,1,1,rc,rc:GetCode())
		-- 将选中的同名怪兽按效果加入其持有者（自己）手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的怪兽。
		Duel.ConfirmCards(1-tp,tc)
	end
	-- 洗切自己的卡组（将翻开后剩余的卡回到卡组）。
	Duel.ShuffleDeck(tp)
end
-- ②效果标记的条件函数：检查这张卡是否从怪兽区送去墓地且为通常召唤出场。
function c75311421.regcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_MZONE) and c:IsSummonType(SUMMON_TYPE_NORMAL)
end
-- ②效果标记的操作函数：为自身注册回合结束时重置的标识效果，记录本回合通常召唤后被送去墓地。
function c75311421.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	c:RegisterFlagEffect(75311421,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- ②效果的发动条件函数：检查自身是否带有本回合通常召唤后送墓的标识效果。
function c75311421.seqcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(75311421)>0
end
-- ②效果的发动检查函数：判断能否发动重排卡组顶3张卡的效果。【真实缺陷】函数内误查对方卡组数量，与 seqop 重排自己卡组矛盾。
function c75311421.seqtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【真实缺陷】Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>2 错误地检查对方卡组是否有至少3张卡，而 seqop 调用 Duel.SortDecktop(tp,tp,3) 重排的是自己卡组；会导致自己卡组不足3张但对方够3张时误许发动、或自己够3张但对方不足3张时误禁发动，应改为 Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>2。
	if chk==0 then return Duel.GetFieldGroupCount(tp,0,LOCATION_DECK)>2 end
end
-- ②效果的结算处理函数：按自己喜欢的顺序重新排列自己卡组最上面的3张卡。
function c75311421.seqop(e,tp,eg,ep,ev,re,r,rp)
	-- 让自己在自己的卡组最上方3张卡中进行排序。
	Duel.SortDecktop(tp,tp,3)
end
