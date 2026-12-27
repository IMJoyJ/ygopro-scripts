--エクソシスター・バト・マーテル
-- 效果：
-- 这个卡名的①②③的效果1回合各能使用1次。
-- ①：作为这张卡的发动时的效果处理，以下效果适用。
-- ●从卡组把2只「救祓少女」怪兽加入手卡。那之后，选自己1张手卡丢弃。
-- ②：以自己场上1只表侧表示怪兽为对象才能发动。进行1只在那只怪兽有卡名记述的「救祓少女」怪兽的召唤。
-- ③：怪兽被送去对方墓地的场合才能发动（伤害步骤也能发动）。对方把那之内的1只除外。
local s,id,o=GetID()
-- 注册「救祓少女圣母悼歌」的①（发动时检索并丢弃手卡）、②（起动追加召唤）、③（送去对方墓地诱发除外）三个效果，均为同名卡1回合各1次。
function s.initial_effect(c)
	-- 这个卡名的①②③的效果1回合各能使用1次。①：作为这张卡的发动时的效果处理，以下效果适用。●从卡组把2只「救祓少女」怪兽加入手卡。那之后，选自己1张手卡丢弃。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_HANDES_SELF)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- ②：以自己场上1只表侧表示怪兽为对象才能发动。进行1只在那只怪兽有卡名记述的「救祓少女」怪兽的召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"追加召唤"
	e2:SetCategory(CATEGORY_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.sumtg)
	e2:SetOperation(s.sumop)
	c:RegisterEffect(e2)
	-- 为这张卡注册单卡合并延迟事件监听（EVENT_TO_GRAVE），将同一连锁内送去墓地的怪兽合并为一次诱发事件。
	local custom_code=aux.RegisterMergedDelayedEvent_ToSingleCard(c,id,EVENT_TO_GRAVE)
	-- ③：怪兽被送去对方墓地的场合才能发动（伤害步骤也能发动）。对方把那之内的1只除外。（注：处理函数 rmop 第101行提示玩家参数错误，详见第101行）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,2))  --"除外效果"
	e3:SetCategory(CATEGORY_REMOVE)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(custom_code)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_DAMAGE_STEP)
	e3:SetCountLimit(1,id+o*2)
	e3:SetCondition(s.rmcon)
	e3:SetTarget(s.rmtg)
	e3:SetOperation(s.rmop)
	c:RegisterEffect(e3)
end
-- ①效果的检索过滤函数：筛选属于「救祓少女」（0x172）且能加入手卡的怪兽卡。
function s.thfilter(c)
	return c:IsSetCard(0x172) and c:IsAbleToHand() and c:IsType(TYPE_MONSTER)
end
-- ①效果的发动检查与操作信息设置：确认卡组存在至少2只可检索的「救祓少女」怪兽并登记操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在至少2只可加入手卡的「救祓少女」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) end
	-- 设置操作信息：预计从自己卡组将2张卡加入手卡。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,2,tp,LOCATION_DECK)
end
-- ①效果的处理函数：从卡组选2只「救祓少女」怪兽加入手卡并展示确认，随后选自己1张手卡丢弃并洗切手卡。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时再次确认卡组仍有至少2只符合条件的「救祓少女」怪兽，否则中止处理。
	if not Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,2,nil) then return end
	-- 向发动方玩家 tp 发送“请选择要加入手牌的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让发动方玩家 tp 从卡组选择2只「救祓少女」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,2,2,nil)
	-- 若选到卡且至少有1张成功以效果原因加入手卡，则继续执行确认与丢弃手卡步骤。
	if g:GetCount()>0 and Duel.SendtoHand(g,nil,REASON_EFFECT)>0 then
		-- 将加入手卡的「救祓少女」怪兽展示给对方玩家（1-tp）确认。
		Duel.ConfirmCards(1-tp,g)
		-- 向发动方玩家 tp 发送“请选择要丢弃的手牌”的选择提示。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DISCARD)  --"请选择要丢弃的手牌"
		-- 让发动方玩家 tp 从自己手卡选择1张可被效果丢弃的卡。
		local dg=Duel.SelectMatchingCard(tp,Card.IsDiscardable,tp,LOCATION_HAND,0,1,1,nil,REASON_EFFECT)
		-- 洗切发动方玩家 tp 的手卡。
		Duel.ShuffleHand(tp)
		if dg:GetCount()>0 then
			-- 中断效果时序，使“加入手卡”与“丢弃手卡”视为先后不同时处理（对应卡文“那之后”）。
			Duel.BreakEffect()
			-- 将所选的1张手卡以效果和丢弃原因送去墓地。
			Duel.SendtoGrave(dg,REASON_EFFECT+REASON_DISCARD)
		end
	end
end
-- ②效果的对象过滤函数：筛选自己场上表侧表示且手卡或怪兽区存在其文本记述卡名的可通常召唤「救祓少女」怪兽的卡。
function s.cfilter(c,tp)
	return c:IsFaceup()
		-- 确认自己手卡或怪兽区存在至少1只符合条件的「救祓少女」怪兽（在该对象卡文本上有卡名记述且可进行通常召唤）。
		and Duel.IsExistingMatchingCard(s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,nil,c)
end
-- ②效果的追加召唤过滤函数：筛选卡名被对象怪兽记述、属于「救祓少女」（0x172）且无视通常召唤次数限制可召唤的怪兽。
function s.sumfilter(c,ec)
	-- 判断候选怪兽的卡号是否被 ec（对象怪兽）文本记述、是否为「救祓少女」字段且满足通常召唤条件（忽略每回合通常召唤次数）。
	return aux.IsCodeListed(ec,c:GetCode()) and c:IsSetCard(0x172) and c:IsSummonable(true,nil)
end
-- ②效果的取对象与操作信息函数：让玩家选择自己场上1只符合条件的表侧表示怪兽作为对象并登记召唤操作信息。
function s.sumtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and s.cfilter(chkc,tp) end
	-- 检查自己怪兽区是否存在可作为②效果对象的表侧表示怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.cfilter,tp,LOCATION_MZONE,0,1,nil,tp) end
	-- 向发动方玩家 tp 发送“请选择效果的对象”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让发动方玩家 tp 选择自己怪兽区1只符合条件的表侧表示怪兽作为本次连锁的对象。
	Duel.SelectTarget(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil,tp)
	-- 设置操作信息：预计进行1次召唤操作。
	Duel.SetOperationInfo(0,CATEGORY_SUMMON,nil,1,0,0)
end
-- ②效果的处理函数：校验对象怪兽仍在场上且表侧表示后，选1只在其文本有卡名记述的「救祓少女」怪兽进行通常召唤。
function s.sumop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时指定的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if not (tc:IsRelateToChain() and tc:IsFaceup() and tc:IsType(TYPE_MONSTER)) then return end
	-- 向发动方玩家 tp 发送“请选择要召唤的卡”的选择提示。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SUMMON)  --"请选择要召唤的卡"
	-- 让发动方玩家 tp 从手卡或自己怪兽区选择1只符合条件的「救祓少女」怪兽。
	local sc=Duel.SelectMatchingCard(tp,s.sumfilter,tp,LOCATION_HAND+LOCATION_MZONE,0,1,1,nil,tc):GetFirst()
	if sc then
		-- 让玩家 tp 忽略每回合通常召唤次数限制，对所选怪兽进行通常召唤。
		Duel.Summon(tp,sc,true,nil)
	end
end
-- ③效果的发动条件函数：确认本次合并事件中有怪兽的控制者是对方（1-tp）。
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(Card.IsControler,1,nil,1-tp)
end
-- ③效果的除外候选过滤函数：筛选当前位于对方墓地、控制者为对方、能被对方除外且属于怪兽卡的卡。
function s.rmfilter(c,tp)
	return c:IsLocation(LOCATION_GRAVE) and c:IsControler(1-tp) and c:IsAbleToRemove(1-tp) and c:IsType(TYPE_MONSTER)
end
-- ③效果的目标检查函数：从事件卡片组中筛出满足条件的怪兽，设为广义连锁对象并登记除外操作信息。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local sg=eg:Filter(s.rmfilter,nil,tp)
	if chk==0 then return sg:GetCount()>0 end
	-- 将事件中满足条件的对方墓地怪兽组记录为本次连锁关联对象（用于处理时 IsRelateToChain 校验）。
	Duel.SetTargetCard(sg)
	-- 设置操作信息：预计从 sg 中除外1张卡。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,sg,1,0,0)
end
-- ③效果的处理函数：重新过滤仍与连锁关联且不受王家长眠之谷影响的对方墓地怪兽，由对方选择1只除外（注：第101行 Hint 发给了错误的玩家，详见第101行）。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 从事件卡片组中筛选仍位于对方墓地、能被对方除外、与当前连锁保持关联且不受王家长眠之谷影响的怪兽。
	local sg=eg:Filter(s.rmfilter,nil,tp):Filter(aux.NecroValleyFilter(Card.IsRelateToChain),nil)
	-- 【真实缺陷/YGO126】此处 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE) 将“请选择要除外的卡”提示发给了发动方 tp，但紧随其后的第102行 sg:Select(1-tp,1,1,nil) 实际由对立玩家 1-tp 操作选择（对应卡文“对方把那之内的1只除外”）。这导致提示发给错误的客户端，真正需要选择的对方收不到提示；正确做法是改为 Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_REMOVE)。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local rg=sg:Select(1-tp,1,1,nil)
	if rg and rg:GetCount()>0 then
		-- 为对方选中的那只怪兽播放被选中的提示动画。
		Duel.HintSelection(rg)
		-- 由对方玩家（1-tp）以效果原因将所选怪兽表侧表示除外。
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT,1-tp)
	end
end
