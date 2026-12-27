--狂嵐異解△プルートニオン
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：自己·对方回合，把手卡的这张卡和手卡1张「异解△」卡给对方观看才能发动。那2张里侧除外，自己抽2张。
-- ②：这张卡召唤·特殊召唤的场合发动。从自己卡组上面把7张卡里侧除外。
-- ③：自己·对方回合1次，可以发动。自己的除外状态（里侧）的1只「异解△」怪兽回到卡组。那之后，可以让和那只怪兽属性相同的对方场上1只怪兽回到卡组。
local s,id,o=GetID()
-- 初始化卡片效果：注册①手卡二速观看里侧除外并抽2、②召唤/特召必发里侧除外卡组顶7张（e2与克隆e3）、③场上二速1回合1次回收里侧除外怪兽并可选弹卡组（e4）。【注意真实文本槽Bug】第10行 e1 误用了与 e4 相同的 aux.Stringid(id,2)（"回到卡组"），详见 e1/e4 注释。
function s.initial_effect(c)
	-- ①：自己·对方回合，把手卡的这张卡和手卡1张「异解△」卡给对方观看才能发动。那2张里侧除外，自己抽2张。（这个卡名的①的效果1回合只能使用1次。）【真实脚本缺陷 / YGO261】本效果 e1 第10行误填 `aux.Stringid(id,2)`（"回到卡组"），导致客户端提示与实际效果不符，正确应改为未引用的文本槽 `aux.Stringid(id,0)`（"抽卡"）。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2))  --"回到卡组"
	e1:SetCategory(CATEGORY_REMOVE+CATEGORY_DRAW)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetHintTiming(TIMING_DRAW_PHASE+TIMING_END_PHASE,TIMING_DRAW_PHASE+TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCost(s.drcost)
	e1:SetTarget(s.drtg)
	e1:SetOperation(s.drop)
	c:RegisterEffect(e1)
	-- ②：这张卡召唤·特殊召唤的场合发动。从自己卡组上面把7张卡里侧除外。（e2处理通常召唤成功，e3克隆自e2处理特殊召唤成功。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"除外"
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetTarget(s.rmtg)
	e2:SetOperation(s.rmop)
	c:RegisterEffect(e2)
	local e3=e2:Clone()
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e3)
	-- ③：自己·对方回合1次，可以发动。自己的除外状态（里侧）的1只「异解△」怪兽回到卡组。那之后，可以让和那只怪兽属性相同的对方场上1只怪兽回到卡组。
	local e4=Effect.CreateEffect(c)
	-- 【真实脚本缺陷 / YGO261（根因在 e1）】e4 作为③效果（回到卡组）使用 `aux.Stringid(id,2)`（"回到卡组"）本身是正确的；冲突根因在于第10行 e1（①抽卡效果）疑似复制粘贴忘记改索引，也误用了 `aux.Stringid(id,2)`，导致两个非克隆效果共用描述且 CDB 文本槽 idx=0（"抽卡"）未被引用。影响：客户端发动①效果时会错误显示“回到卡组”，且同时可选时会混淆。正确思路：将第10行 e1 的描述改为 `aux.Stringid(id,0)`。
	e4:SetDescription(aux.Stringid(id,2))  --"回到卡组"
	e4:SetCategory(CATEGORY_TODECK)
	e4:SetType(EFFECT_TYPE_QUICK_O)
	e4:SetCode(EVENT_FREE_CHAIN)
	e4:SetRange(LOCATION_MZONE)
	e4:SetHintTiming(TIMING_END_PHASE,TIMINGS_CHECK_MONSTER+TIMING_MAIN_END+TIMING_END_PHASE)
	e4:SetCountLimit(1)
	e4:SetTarget(s.tdtg)
	e4:SetOperation(s.tdop)
	c:RegisterEffect(e4)
end
-- ①效果代价过滤函数：筛选手卡中未公开、卡名含「异解△」（0x1ed）且能里侧除外的其他卡。
function s.costfilter(c,tp)
	return c:IsSetCard(0x1ed) and not c:IsPublic() and c:IsAbleToRemove(tp,POS_FACEDOWN)
end
-- ①效果代价函数：确认自身未公开且手卡存在另一张符合条件的「异解△」卡，选择1张给对方确认，建立与本效果的联系并记录为LabelObject，同时给2张卡打上“被观看”客户端提示标记。
function s.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 代价检查：确认自身未处于公开状态、手卡另有符合 costfilter 的「异解△」卡，且自身也能里侧除外。
	if chk==0 then return not c:IsPublic() and Duel.IsExistingMatchingCard(s.costfilter,tp,LOCATION_HAND,0,1,e:GetHandler(),tp) and c:IsAbleToRemove(tp,POS_FACEDOWN) end
	-- 向发动方提示选择要给对方确认（观看）的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
	-- 让发动方从手卡选择1张符合 costfilter 的「异解△」卡（排除自身）。
	local sc=Duel.SelectMatchingCard(tp,s.costfilter,tp,LOCATION_HAND,0,1,1,e:GetHandler(),tp):GetFirst()
	-- 将选中的那张卡展示给对方确认（发动时自身因发动也进入展示/效果联系）。
	Duel.ConfirmCards(1-tp,sc)
	sc:CreateEffectRelation(e)
	e:SetLabelObject(sc)
	c:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))  --"因「狂岚异解△普戮托尼翁」的效果被观看"
	sc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD+RESET_CHAIN,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,3))  --"因「狂岚异解△普戮托尼翁」的效果被观看"
end
-- ①效果发动检查与操作信息：检查发动方是否可以效果抽2张卡，并登记抽2张的操作信息。
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己可以因效果抽2张卡（Duel.IsPlayerCanDraw(tp,2)）。
	if chk==0 then return Duel.IsPlayerCanDraw(tp,2) end
	-- 设置操作信息：预计自己因效果抽2张卡（CATEGORY_DRAW）。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,2)
end
-- ①效果处理函数：洗切手卡，筛选仍与本连锁有联系的自身与观看卡，若2张都能里侧除外则全部里侧除外，打上①效果除外标记后抽2张卡。
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local sc=e:GetLabelObject()
	local g=Group.FromCards(c,sc)
	-- 洗切发动方的手卡（保护未公开手卡的位置隐私）。
	Duel.ShuffleHand(tp)
	local fg=g:Filter(Card.IsRelateToChain,nil)
	if fg:FilterCount(Card.IsAbleToRemove,nil,tp,POS_FACEDOWN,REASON_EFFECT)==2
		-- 将2张卡片以效果原因里侧除外，并确认实际除外成功数量不为0。
		and Duel.Remove(fg,POS_FACEDOWN,REASON_EFFECT)~=0 then
		-- 遍历实际参与处理的卡片组 fg，准备为里侧除外成功的卡注册标记。
		for tc in aux.Next(fg) do
			if tc:IsFacedown() and tc:IsLocation(LOCATION_REMOVED) then
				tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,5))  --"因「狂岚异解△普戮托尼翁」①被里侧除外"
			end
		end
		-- 让发动方以效果原因抽2张卡。
		Duel.Draw(tp,2,REASON_EFFECT)
	end
end
-- ②效果发动检查与操作信息：取得自己卡组顶7张卡，作为必发效果返回true，登记除外操作信息并向对方提示发动效果描述。
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取发动方卡组最上方最多7张卡的卡片组 dg。
	local dg=Duel.GetDecktopGroup(tp,7)
	if chk==0 then return true end
	-- 设置操作信息：预计将卡组顶部的 dg（数量为 dg:GetCount()）除外。
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,dg,dg:GetCount(),0,0)
	-- 向对方提示发动方选择了当前效果描述。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ②效果处理函数：若卡组顶有卡则禁用洗切检测并将其里侧除外，再为成功里侧除外的卡打上②效果除外标记。
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新获取当前发动方卡组最上方最多7张卡。
	local dg=Duel.GetDecktopGroup(tp,7)
	if dg and dg:GetCount()>0 then
		-- 禁用下一次操作的卡组洗切检测（Duel.DisableShuffleCheck），因为从卡组顶直接除外不应触发洗卡。
		Duel.DisableShuffleCheck()
		-- 将卡组顶的卡片以效果原因里侧除外，并确认成功除外数量不为0。
		if Duel.Remove(dg,POS_FACEDOWN,REASON_EFFECT)~=0 then
			-- 遍历刚被除外的卡片组 dg，准备为其中处于里侧除外区的卡注册标记。
			for tc in aux.Next(dg) do
				if tc:IsFacedown() and tc:IsLocation(LOCATION_REMOVED) then
					tc:RegisterFlagEffect(id,RESET_EVENT+RESETS_STANDARD,EFFECT_FLAG_CLIENT_HINT,1,0,aux.Stringid(id,6))  --"因「狂岚异解△普戮托尼翁」②被里侧除外"
				end
			end
		end
	end
end
-- ③效果过滤函数1：筛选自己除外区里侧表示、卡名含「异解△」（0x1ed）的怪兽且能返回卡组的卡。
function s.tdfilter(c)
	return c:IsFacedown() and c:IsSetCard(0x1ed) and c:IsType(TYPE_MONSTER) and c:IsAbleToDeck()
end
-- ③效果过滤函数2：筛选对方场上表侧表示、属性与指定属性（att）相同且能返回卡组的怪兽。
function s.tdfilter2(c,att)
	return c:IsFaceup() and c:IsAttribute(att) and c:IsAbleToDeck()
end
-- ③效果发动检查与操作信息：检查自己除外区是否存在符合条件的里侧「异解△」怪兽，登记回卡组操作信息并向对方提示效果描述。
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己除外区至少有1只符合 tdfilter 的里侧「异解△」怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.tdfilter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 设置操作信息：预计将自己除外区的1张卡返回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_REMOVED)
	-- 向对方提示发动方选择了当前效果描述（"回到卡组"）。
	Duel.Hint(HINT_OPSELECTED,1-tp,e:GetDescription())
end
-- ③效果处理函数：选择自己里侧除外的1只「异解△」怪兽确认并洗回卡组；若成功且对方场上有同属性怪兽，可选择是否经 BreakEffect 后将对方1只同属性怪兽洗回卡组。
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 向发动方提示选择要返回卡组的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让发动方从自己除外区选择1只符合 tdfilter 的里侧「异解△」怪兽。
	local g=Duel.SelectMatchingCard(tp,s.tdfilter,tp,LOCATION_REMOVED,0,1,1,nil)
	if g:GetCount()>0 then
		-- 向双方展示被选中卡片的提示动画（不取对象选择高亮）。
		Duel.HintSelection(g)
		-- 将选中的里侧除外怪兽展示给对方确认（用于公开其「异解△」怪兽身份及属性）。
		Duel.ConfirmCards(1-tp,g)
		-- 将选中的怪兽洗回持有者的卡组（SEQ_DECKSHUFFLE），并确认实际成功。
		if Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
			local att=g:GetFirst():GetAttribute()
			-- 检查对方怪兽区是否存在与刚才回卡组怪兽属性相同的表侧怪兽且可返回卡组。
			if Duel.IsExistingMatchingCard(s.tdfilter2,tp,0,LOCATION_MZONE,1,nil,att)
				-- 询问发动方是否要让那只同属性的对方怪兽回到卡组。
				and Duel.SelectYesNo(tp,aux.Stringid(id,4)) then  --"是否让怪兽回到卡组？"
				-- 向发动方提示选择要返回卡组的对方怪兽。
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
				-- 让发动方从对方怪兽区选择1只符合 tdfilter2（同属性）的怪兽。
				local sg=Duel.SelectMatchingCard(tp,s.tdfilter2,tp,0,LOCATION_MZONE,1,1,nil,att)
				if sg:GetCount()>0 then
					-- 执行效果中断（Duel.BreakEffect()），使对方怪兽回卡组视为“那之后”的非同时处理。
					Duel.BreakEffect()
					-- 向双方展示被选中的对方怪兽的提示动画。
					Duel.HintSelection(sg)
					-- 将选中的对方怪兽洗回持有者的卡组（SEQ_DECKSHUFFLE）。
					Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
				end
			end
		end
	end
end
