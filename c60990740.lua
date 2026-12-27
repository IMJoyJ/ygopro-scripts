--絶対王 バック・ジャック
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：对方回合把墓地的这张卡除外才能发动。自己卡组最上面的卡翻开，那张卡是通常陷阱卡的场合，在自己场上盖放。不是的场合，那张卡送去墓地。这个效果盖放的卡在盖放的回合也能发动。
-- ②：这张卡被送去墓地的场合才能发动。从自己卡组上面把3张卡确认，用喜欢的顺序回到卡组上面。
function c60990740.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：对方回合把墓地的这张卡除外才能发动。自己卡组最上面的卡翻开，那张卡是通常陷阱卡的场合，在自己场上盖放。不是的场合，那张卡送去墓地。这个效果盖放的卡在盖放的回合也能发动。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DECKDES+CATEGORY_SSET)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_GRAVE)
	e1:SetCountLimit(1,60990740)
	e1:SetHintTiming(0,TIMING_END_PHASE)
	e1:SetCondition(c60990740.condition)
	-- 发动代价：将墓地的这张卡表侧表示除外
	e1:SetCost(aux.bfgcost)
	e1:SetTarget(c60990740.target)
	e1:SetOperation(c60990740.operation)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这张卡被送去墓地的场合才能发动。从自己卡组上面把3张卡确认，用喜欢的顺序回到卡组上面。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,60990741)
	e2:SetTarget(c60990740.sdtg)
	e2:SetOperation(c60990740.sdop)
	c:RegisterEffect(e2)
end
-- ①效果的发动条件：仅在对方回合可以发动
function c60990740.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断当前回合玩家是否为对方（不等于效果发动者 tp）
	return Duel.GetTurnPlayer()~=tp
end
-- ①效果的目标设置函数（target）：发动可行性检查，确认自己能从卡组顶送墓1张、魔陷区有空位且玩家允许盖放魔陷
function c60990740.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己是否可以将卡组最上面1张卡送去墓地
	if chk==0 then return Duel.IsPlayerCanDiscardDeck(tp,1)
		-- 检查自己的魔法与陷阱区域是否至少有1个空位
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己是否受到禁止盖放魔法·陷阱卡的效果影响
		and Duel.IsPlayerCanSSet(tp) end
end
-- ①效果的处理函数：翻开卡组最上面1张卡；若是通常陷阱卡则在自己场上盖放并赋予盖放当回合可发动的效果，否则以翻开送墓的原因送去墓地
function c60990740.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时再次确认自己是否能把卡组最上面1张卡送去墓地，不行则终止处理
	if not Duel.IsPlayerCanDiscardDeck(tp,1) then return end
	-- 确认（翻开）自己卡组最上面的1张卡
	Duel.ConfirmDecktop(tp,1)
	-- 获取自己卡组最上面的那1张卡
	local tc=Duel.GetDecktopGroup(tp,1):GetFirst()
	-- 关闭紧接着一次操作的洗卡检查，避免影响后续盖放或送墓的卡组顺序
	Duel.DisableShuffleCheck()
	-- 判断翻开的卡是否为通常陷阱卡并尝试在自己场上盖放（真实缺陷 YGO382：调用 Duel.SSet 前全程未检查 tc:IsSSetable() 或 not tc:IsForbidden()；经核对 ocgcore operations.cpp 的 field::sset_g 与 field.cpp 的 is_player_can_sset 均不检查 STATUS_FORBIDDEN，若翻开的通常陷阱被《禁止令》等宣言，会被非法盖放上场。正确写法应先校验 tc:IsSSetable() 及 not tc:IsForbidden()）
	if tc:GetType()==TYPE_TRAP and Duel.SSet(tp,tc)~=0 then
		-- 这个效果盖放的卡在盖放的回合也能发动。（为盖放的陷阱卡赋予 EFFECT_TRAP_ACT_IN_SET_TURN 效果，直到离开盖放状态等标准重置条件）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(60990740,0))  --"适用「绝对王 背包杰克」的效果来发动"
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_TRAP_ACT_IN_SET_TURN)
		e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc:RegisterEffect(e1)
	else
		-- 翻开的卡不是通常陷阱卡（或盖放失败）的场合，将该卡以效果+翻开（REASON_EFFECT+REASON_REVEAL）的原因送去墓地
		Duel.SendtoGrave(tc,REASON_EFFECT+REASON_REVEAL)
	end
end
-- ②效果的目标设置函数（target）：检查自己卡组数量是否至少有3张
function c60990740.sdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动可行性检查：判断自己卡组中的卡片数量是否大于2（至少3张）
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>2 end
end
-- ②效果的处理函数：确认自己卡组上面3张卡并按喜欢的顺序放回卡组上面
function c60990740.sdop(e,tp,eg,ep,ev,re,r,rp)
	-- 让自己将自己卡组最上面的3张卡按喜欢的顺序重新排序
	Duel.SortDecktop(tp,tp,3)
end
