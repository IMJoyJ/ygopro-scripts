--ギガンティック・サンダークロス
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己和对方的除外状态的卡数量差的数量的双方的场上·墓地的怪兽为对象才能发动。那些怪兽除外。那之后，对方可以从自身卡组把1只怪兽特殊召唤。
local s,id,o=GetID()
-- 注册卡片①的发动效果（速攻魔法自由时点发动，这个卡名的卡1回合只能发动1张）
function s.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己和对方的除外状态的卡数量差的数量的双方的场上·墓地的怪兽为对象才能发动。那些怪兽除外。那之后，对方可以从自身卡组把1只怪兽特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON+CATEGORY_DECKDES+CATEGORY_DECK_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id+EFFECT_COUNT_CODE_OATH)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
end
-- 筛选函数：判断卡片是否为怪兽卡且可以被除外
function s.filter(c)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
-- ①效果发动条件与取对象处理：计算双方除外区卡片数量之差ct，要求ct>0且双方场上·墓地合计存在至少ct只可除外怪兽；发动时选定恰好ct只怪兽作为对象并设置除外操作信息
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(0x14) and s.filter(chkc) end
	-- 计算自己与对方除外区（含表侧与里侧）卡片数量的绝对值差
	local ct=math.abs(Duel.GetFieldGroupCount(tp,LOCATION_REMOVED,0)-Duel.GetFieldGroupCount(tp,0,LOCATION_REMOVED))
	-- 判定能否发动：要求双方除外数量差大于0，且双方怪兽区·墓地（0x14）合计存在至少ct只可成为对象的符合filter条件的怪兽
	if chk==0 then return ct>0 and Duel.IsExistingTarget(s.filter,tp,0x14,0x14,ct,nil) end
	-- 向发动玩家tp发送选择提示，提示内容为「请选择要除外的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让玩家tp从双方怪兽区·墓地选择恰好ct只符合filter条件的怪兽作为本次连锁的对象
	local g=Duel.SelectTarget(tp,s.filter,tp,0x14,0x14,ct,ct,nil)
	-- 设置当前连锁的除外操作信息，目标为选定的ct只对象怪兽
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,ct,0,0)
end
-- 筛选函数：判断怪兽能否被指定玩家tp按常规方式（检查召唤条件与苏生限制）通过效果e特殊召唤
function s.sfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果处理函数：将仍与效果保持联系的对象怪兽全部除外；若至少除外了1只且对方怪兽区仍有空位，则询问对方是否从自身卡组特殊召唤1只怪兽，是则让对方选择并特殊召唤（注：第38行Hint错发给tp而非1-tp）
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的全部对象卡，并过滤出仍与本次效果保持联系的卡片
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- 将对象怪兽以表侧表示按效果原因除外；若实际除外数量少于1或对方怪兽区没有空位，则直接结束处理
	if Duel.Remove(g,POS_FACEUP,REASON_EFFECT)<1 or Duel.GetLocationCount(1-tp,LOCATION_MZONE)<1 then return end
	-- 获取对方卡组中所有可被对方（1-tp）通过本效果特殊召唤的怪兽
	local sg=Duel.GetMatchingGroup(s.sfilter,tp,0,LOCATION_DECK,nil,e,1-tp)
	-- 若对方卡组存在符合条件的怪兽，则询问对方（1-tp）是否从卡组特殊召唤
	if #sg>0 and Duel.SelectYesNo(1-tp,aux.Stringid(id,1)) then  --"是否从卡组特殊召唤？"
		-- 【真实缺陷 YGO126】提示对象玩家参数错误：此处向发动方tp发送了「请选择要特殊召唤的卡」的选择提示并覆盖了tp的last_select_hint，但紧接着第39行sg:Select(1-tp,1,1,nil)是由对方1-tp进行操作；导致对方客户端收不到正确提示而发动方错误收到该提示。应修正为Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_SPSUMMON)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		local tg=sg:Select(1-tp,1,1,nil)
		-- 中断效果处理，使此后的特殊召唤与之前的除外视为不同时处理（对应卡文「那之后」）
		Duel.BreakEffect()
		-- 由对方（1-tp）以表侧表示将选中的怪兽特殊召唤到对方自己场上
		Duel.SpecialSummon(tg,0,1-tp,1-tp,false,false,POS_FACEUP)
	end
end
