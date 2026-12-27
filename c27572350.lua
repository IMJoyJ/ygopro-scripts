--深淵の神獣ディス・パテル
-- 效果：
-- 调整＋调整以外的龙族怪兽1只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己或对方的除外状态的1只光·暗属性怪兽为对象才能发动。那只怪兽在自己场上特殊召唤。
-- ②：对方把怪兽的效果发动时，以自己或对方的除外状态的1张卡为对象才能发动。那张卡回到卡组。并且，作为对象的卡的持有者是自己的场合，再把那只怪兽破坏。是对方的场合，再把那个发动的效果无效。
function c27572350.initial_effect(c)
	-- 同调素材要求：调整＋调整以外的龙族怪兽1只以上。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsRace,RACE_DRAGON),1)
	c:EnableReviveLimit()
	-- ①：以自己或对方的除外状态的1只光·暗属性怪兽为对象才能发动。那只怪兽在自己场上特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1,27572350)
	e1:SetTarget(c27572350.sptg)
	e1:SetOperation(c27572350.spop)
	c:RegisterEffect(e1)
	-- ②：对方把怪兽的效果发动时，以对方的除外状态的1张卡为对象才能发动。那张卡回到卡组。并且，再把那个发动的效果无效。（脚本将②效果按持有者拆为e2对方卡无效与e3自己卡破坏两个共享1回合1次的效果）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(27572350,0))  --"以对方除外的卡为对象发动"
	e2:SetCategory(CATEGORY_DISABLE+CATEGORY_TODECK)
	e2:SetCode(EVENT_CHAINING)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,27572351)
	e2:SetCondition(c27572350.discon)
	e2:SetTarget(c27572350.distg)
	e2:SetOperation(c27572350.disop)
	c:RegisterEffect(e2)
	-- ②：对方把怪兽的效果发动时，以自己的除外状态的1张卡为对象才能发动。那张卡回到卡组。并且，再把那只怪兽破坏。（注：第33行SetCategory漏加CATEGORY_TODECK）
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(27572350,1))  --"以自己除外的卡为对象发动"
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetCode(EVENT_CHAINING)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1,27572351)
	e3:SetCondition(c27572350.descon)
	e3:SetTarget(c27572350.destg)
	e3:SetOperation(c27572350.desop)
	c:RegisterEffect(e3)
end
-- ①效果的特殊召唤对象过滤函数：检查卡片是表侧表示的光属性或暗属性怪兽且可以特殊召唤。
function c27572350.spfilter(c,e,tp)
	return c:IsAttribute(ATTRIBUTE_LIGHT+ATTRIBUTE_DARK) and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- ①效果的取对象函数：校验或检测自己/对方的除外区是否存在光·暗属性可特殊召唤怪兽。（附注：第48行if chkc分支误加了chkc:IsControler(tp)，与下方同时检测双方除外区矛盾。）
function c27572350.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and c27572350.spfilter(chkc,e,tp) end
	-- 发动前检测自己主要怪兽区是否有至少1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 且自己或对方的除外区是否存在至少1只满足spfilter条件的光·暗属性怪兽。
		and Duel.IsExistingTarget(c27572350.spfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,nil,e,tp) end
	-- 向自己（tp）发送选择卡片提示：“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让自己从自己或对方的除外区选择1只满足条件的光·暗属性怪兽作为对象。
	local g=Duel.SelectTarget(tp,c27572350.spfilter,tp,LOCATION_REMOVED,LOCATION_REMOVED,1,1,nil,e,tp)
	-- 设置连锁操作信息：将选中的对象怪兽特殊召唤。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的处理函数：若对象怪兽仍与效果关联，则将其以表侧表示特殊召唤到自己场上。
function c27572350.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁发动时选取的对象怪兽。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将对象怪兽以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- e2（以对方除外卡为对象分支）的发动条件函数：这张卡未被战斗破坏、对方发动怪兽效果且该效果可被无效。
function c27572350.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查这张卡未处于战斗破坏待移动状态、发动者为对方、激活类型为怪兽效果且连锁ev可被无效。
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and rp==1-tp and re:IsActiveType(TYPE_MONSTER) and Duel.IsChainDisablable(ev)
end
-- e2的取对象函数：选择对方除外状态的1张可回卡组的卡作为对象，并设置回卡组与效果无效操作信息。
function c27572350.distg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验（if chkc）：检查卡片在除外区且可回卡组。【轻微缺陷/防御性提示 YGO304】此处缺少单侧控制者限定chkc:IsControler(1-tp)，与同函数下方只查对方除外区（0,LOCATION_REMOVED）矛盾；因当前OCG暂无非场上除外区转对象卡，实战暂不受影响，但属防御性规范缺失。
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsAbleToDeck() end
	-- 发动前检测对方除外区是否存在至少1张可以回到卡组的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToDeck,tp,0,LOCATION_REMOVED,1,nil) end
	-- 向自己（tp）发送选择卡片提示：“请选择要返回卡组的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让自己选择对方除外区的1张可回卡组的卡作为效果对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,0,LOCATION_REMOVED,1,1,nil)
	-- 设置连锁操作信息：将选中的对象卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	-- 设置连锁操作信息：将触发连锁的对方怪兽效果标记为无效对象。
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
end
-- e2的处理函数：若对象卡仍与效果关联并成功洗回卡组，则使对方的那个发动效果无效。
function c27572350.disop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁发动时选取的对方除外区对象卡。
	local tc=Duel.GetFirstTarget()
	local rc=re:GetHandler()
	-- 确认对象卡仍与效果关联，并尝试将其洗回持有者卡组且返回数量不为0。
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
		-- 使对方对应连锁ev的效果无效。
		Duel.NegateEffect(ev)
	end
end
-- e3（以自己除外卡为对象分支）的发动条件函数：这张卡未被战斗破坏且对方发动怪兽效果。
function c27572350.descon(e,tp,eg,ep,ev,re,r,rp)
	return not e:GetHandler():IsStatus(STATUS_BATTLE_DESTROYED) and rp==1-tp and re:IsActiveType(TYPE_MONSTER)
end
-- e3的取对象函数：选择自己除外状态的1张可回卡组的卡作为对象，并设置回卡组与破坏操作信息。
function c27572350.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 对象转移校验（if chkc）：检查卡片在除外区且可回卡组。【轻微缺陷/防御性提示 YGO304】此处缺少单侧控制者限定chkc:IsControler(tp)，与同函数下方只查自己除外区（LOCATION_REMOVED,0）矛盾；因当前OCG暂无非场上除外区转对象卡，实战暂不受影响，但属防御性规范缺失。
	if chkc then return chkc:IsLocation(LOCATION_REMOVED) and chkc:IsAbleToDeck() end
	-- 发动前检测自己除外区是否存在至少1张可以回到卡组的卡。
	if chk==0 then return Duel.IsExistingTarget(Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,nil) end
	-- 向自己（tp）发送选择卡片提示：“请选择要返回卡组的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让自己选择自己除外区的1张可回卡组的卡作为效果对象。
	local g=Duel.SelectTarget(tp,Card.IsAbleToDeck,tp,LOCATION_REMOVED,0,1,1,nil)
	-- 设置连锁操作信息：将选中的对象卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
	-- 设置连锁操作信息：将触发连锁的对方怪兽标记为破坏对象。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0)
end
-- e3的处理函数：若对象卡仍与效果关联并成功洗回卡组，且发动效果的怪兽仍与其效果关联，则将其破坏。
function c27572350.desop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	-- 获取连锁发动时选取的自己除外区对象卡。
	local tc=Duel.GetFirstTarget()
	-- 确认对象卡仍与效果关联、尝试洗回持有者卡组且对方怪兽仍与效果关联。【真实缺陷 YGO402】此处e3执行了Duel.SendtoDeck且destg设置了CATEGORY_TODECK操作信息，但e3:SetCategory仅写了CATEGORY_DESTROY而漏加CATEGORY_TODECK（对比e2已正确包含），会导致依赖效果分类检查CATEGORY_TODECK的效果漏判e3。
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and rc:IsRelateToEffect(re) then
		-- 以效果原因（REASON_EFFECT）破坏那只发动效果的怪兽。
		Duel.Destroy(rc,REASON_EFFECT)
	end
end
