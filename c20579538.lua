--森羅の姫芽君 スプラウト
-- 效果：
-- 「森罗的姬芽君 幼芽」的①②的效果1回合各能使用1次。
-- ①：把这张卡解放才能发动。自己卡组最上面的卡翻开送去墓地。那之后，可以选自己墓地1只「幼芽」怪兽在自己卡组最上面放置。
-- ②：卡组的这张卡被效果翻开送去墓地的场合，宣言1～8的任意等级才能发动。这张卡从墓地特殊召唤，这张卡的等级变成宣言的等级。
function c20579538.initial_effect(c)
	-- ①：把这张卡解放才能发动。自己卡组最上面的卡翻开送去墓地。那之后，可以选自己墓地1只「幼芽」怪兽在自己卡组最上面放置。（缺陷：e1:SetCategory 仅设为 CATEGORY_DECKDES，漏掉了可选后续放置卡组顶处理对应的 CATEGORY_TODECK）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(20579538,0))  --"翻开卡组"
	e1:SetCategory(CATEGORY_DECKDES)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,20579538)
	e1:SetCost(c20579538.cost)
	e1:SetTarget(c20579538.target)
	e1:SetOperation(c20579538.operation)
	c:RegisterEffect(e1)
	-- ②：卡组的这张卡被效果翻开送去墓地的场合，宣言1～8的任意等级才能发动。这张卡从墓地特殊召唤，这张卡的等级变成宣言的等级。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(20579538,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,20579539)
	e2:SetCondition(c20579538.spcon)
	e2:SetTarget(c20579538.sptg)
	e2:SetOperation(c20579538.spop)
	c:RegisterEffect(e2)
end
-- ①效果发动代价：确认这张卡可被解放，并将其作为代价解放
function c20579538.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsReleasable() end
	-- 将这张卡以代价原因解放
	Duel.Release(e:GetHandler(),REASON_COST)
end
-- ①效果目标检查：确认发动玩家可以将卡组最上面1张卡送去墓地
function c20579538.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查发动玩家是否可以把卡组最上方1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1) end
end
-- 过滤条件：筛选自己墓地中可放回卡组最上面的「幼芽」怪兽
function c20579538.tdfilter(c)
	return c:IsSetCard(0xa6) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- ①效果处理：翻开并将自己卡组最上面1张卡送去墓地，成功后可选将墓地1只「幼芽」怪兽放回卡组最上面（注：e1 漏标了 CATEGORY_TODECK）
function c20579538.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 若发动玩家无法再将卡组最上面1张卡送去墓地则终止处理
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 翻开并向双方确认发动玩家卡组最上方1张卡
	Duel.ConfirmDecktop(tp,1)
	-- 获取发动玩家卡组最上方1张卡的卡片组
	local g=Duel.GetDecktopGroup(tp,1)
	-- 禁止紧接着的送墓操作触发洗卡组检测
	Duel.DisableShuffleCheck()
	-- 将翻开的卡组顶卡片以效果及翻开原因送去墓地，若未成功送墓则终止处理
	if Duel.SendtoGrave(g,REASON_EFFECT+REASON_REVEAL)==0 then return end
	-- 获取自己墓地中所有符合条件且不受「王家长眠之谷」影响的「幼芽」怪兽
	local dg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c20579538.tdfilter),tp,LOCATION_GRAVE,0,nil)
	-- 若墓地存在符合条件的怪兽，询问发动玩家是否将1只「幼芽」怪兽放在卡组最上面
	if dg:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(20579538,2)) then  --"是否把自己墓地1只「幼芽」怪兽在卡组最上面放置"
		-- 中断当前效果处理，使放回卡组顶与前面的翻开送墓视为不同时处理
		Duel.BreakEffect()
		-- 提示发动玩家选择要返回卡组最上面的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
		local tg=dg:Select(tp,1,1,nil)
		-- 手动显示选中怪兽被选取的动画提示
		Duel.HintSelection(tg)
		-- 【真实脚本缺陷/YGO402】此处调用 Duel.SendtoDeck 执行卡文①的「那之后，可以选自己墓地1只『幼芽』怪兽在自己卡组最上面放置」，但 e1:SetCategory 仅设置为 CATEGORY_DECKDES，漏写了 CATEGORY_TODECK；会影响依赖效果 Category 判定回卡组效果的规则或 AI（应改为 CATEGORY_DECKDES+CATEGORY_TODECK）
		Duel.SendtoDeck(tg,nil,SEQ_DECKTOP,REASON_EFFECT)
	end
end
-- ②效果发动条件：检查这张卡送去墓地前的位置是否为卡组，且送墓原因是否包含被效果翻开（REASON_REVEAL）
function c20579538.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_DECK) and c:IsReason(REASON_REVEAL)
end
-- ②效果目标与合法性检查：确认自己主要怪兽区有空位且墓地的这张卡可被特殊召唤
function c20579538.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 提示发动玩家宣言等级
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_LVRANK)
	-- 让发动玩家宣言1～8之间的任意等级
	local lv=Duel.AnnounceLevel(tp,1,8)
	e:SetLabel(lv)
	-- 设置操作信息：预计从墓地特殊召唤这张卡
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ②效果处理：将这张卡从墓地表侧表示特殊召唤，并把等级变更为先前宣言的等级
function c20579538.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡仍与本效果相关联，将其从墓地表侧表示特殊召唤到自己场上
	if c:IsRelateToEffect(e) and Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 这张卡的等级变成宣言的等级。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetValue(e:GetLabel())
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE)
		c:RegisterEffect(e1)
	end
end
