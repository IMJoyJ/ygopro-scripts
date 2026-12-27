--ツッパリーチ
-- 效果：
-- ①：自己抽卡阶段通常抽卡时，把那1张卡给对方观看才能发动。那张卡回到卡组最下面，自己从卡组抽1张。
-- ②：自己因效果抽卡时，把那1张卡给对方观看才能发动。这张卡送去墓地，给人观看的卡回到卡组最下面，自己从卡组抽1张。
function c20216608.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己抽卡阶段通常抽卡时，把那1张卡给对方观看才能发动。那张卡回到卡组最下面，自己从卡组抽1张。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(20216608,0))
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DRAW)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCondition(c20216608.drcon)
	e2:SetCost(c20216608.drcost)
	e2:SetTarget(c20216608.drtg)
	e2:SetOperation(c20216608.drop)
	c:RegisterEffect(e2)
	-- ②：自己因效果抽卡时，把那1张卡给对方观看才能发动。这张卡送去墓地，给人观看的卡回到卡组最下面，自己从卡组抽1张。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(20216608,1))
	e3:SetCategory(CATEGORY_TOGRAVE+CATEGORY_TODECK+CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DRAW)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCondition(c20216608.drcon2)
	e3:SetCost(c20216608.drcost)
	e3:SetTarget(c20216608.drtg2)
	e3:SetOperation(c20216608.drop2)
	c:RegisterEffect(e3)
end
-- ①效果的发动条件：检查抽卡玩家（ep）是否为自己（tp），且抽卡原因为规则抽卡（REASON_RULE，即抽卡阶段的通常抽卡）。
function c20216608.drcon(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and r==REASON_RULE
end
-- ①②效果共用的伪代价函数：将效果标签设为100并始终返回true，用于标记已进入发动流程，把“给对方观看”的操作延后至Target函数内处理。
function c20216608.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100)
	return true
end
-- 筛选函数：判定卡片当前未处于公开状态，且可以返回卡组。
function c20216608.tdfilter(c)
	return not c:IsPublic() and c:IsAbleToDeck()
end
-- ①效果的目标处理函数：从抽到的卡片组eg中筛选未公开且可回卡组的卡（此处第45行误传数字1作排除参数，详见诊断注释），检查标签与能否抽卡，选择1张给对方观看后洗切手卡并设为连锁对象与登记操作信息。
function c20216608.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- [脚本小瑕疵/LUA106] 实为真实参数误用（无运行时功能错误）：Group.Filter 的第2个参数（ocgcore libgroup.cpp 中栈索引3）应为排除对象 Card|Group|nil 而非数值占位符 1（作者疑与 IsExists 的数量参数混淆），且 tdfilter 仅接受 1 个参数故末尾 nil 亦被忽略；因 libgroup.cpp 对非 Card/Group 参数会静默忽略，目前不影响实际筛选，但建议清理为 eg:Filter(c20216608.tdfilter,nil)。
	local tg=eg:Filter(c20216608.tdfilter,1,nil)
	-- 发动时（chk==0）检查效果标签为100、筛选出的候选卡至少有1张，且自己能够效果抽1张卡。
	if chk==0 then return e:GetLabel()==100 and #tg>0 and Duel.IsPlayerCanDraw(tp,1) end
	e:SetLabel(0)
	local tc=tg:GetFirst()
	if #tg>1 then
		-- 向自己发送选择提示：请选择给对方确认的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		tc=tg:Select(tp,1,1,nil):GetFirst()
	end
	-- 向对方（1-tp）公开确认选中的卡tc。
	Duel.ConfirmCards(1-tp,tc)
	-- 洗切自己的手卡（同时重置手卡公开检测状态，符合观看手卡后的规则流程）。
	Duel.ShuffleHand(tp)
	-- 将公开确认的卡tc设为当前连锁的处理对象（不取对象的广义关联，供效果处理时判定是否仍在手卡且未离场）。
	Duel.SetTargetCard(tc)
	-- 登记回卡组操作信息：预计将tc（1张）送回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,tc,1,0,0)
	-- 登记抽卡操作信息：预计由自己从卡组抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ①效果的结算函数：取得关联对象tc，若其仍与效果关联且成功返回卡组最下面，则自己从卡组抽1张卡。
function c20216608.drop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁保存的对象卡tc（即先前给对方观看的那1张卡）。
	local tc=Duel.GetFirstTarget()
	-- 确认tc仍与当前效果关联，将其以效果原因放回持有者卡组最下面（SEQ_DECKBOTTOM），并确认实际移动数量大于0且目前确实位于卡组中。
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_DECK) then
		-- 满足上述前提后，自己因效果从卡组抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
-- ②效果的发动条件：检查抽卡玩家（ep）是否为自己（tp），且抽卡原因为效果抽卡（REASON_EFFECT）。
function c20216608.drcon2(e,tp,eg,ep,ev,re,r,rp)
	return ep==tp and r==REASON_EFFECT
end
-- ②效果的目标处理函数：除与①相同的观看筛选（第70行同样误传数字1作排除参数，详见诊断注释）外，发动时额外检查自身能否以效果送去墓地，并多登记一项自身送去墓地的操作信息。
function c20216608.drtg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- [脚本小瑕疵/LUA106] 实为真实参数误用（无运行时功能错误）：Group.Filter 的第2个参数（ocgcore libgroup.cpp 中栈索引3）应为排除对象 Card|Group|nil 而非数值占位符 1（作者疑与 IsExists 的数量参数混淆），且 tdfilter 仅接受 1 个参数故末尾 nil 亦被忽略；因 libgroup.cpp 对非 Card/Group 参数会静默忽略，目前不影响实际筛选，但建议清理为 eg:Filter(c20216608.tdfilter,nil)。
	local tg=eg:Filter(c20216608.tdfilter,1,nil)
	-- 发动时（chk==0）检查效果标签为100、这张卡自身能否送去墓地、筛选出的候选卡至少有1张，且自己能够效果抽1张卡。
	if chk==0 then return e:GetLabel()==100 and c:IsAbleToGrave() and #tg>0 and Duel.IsPlayerCanDraw(tp,1) end
	e:SetLabel(0)
	local tc=tg:GetFirst()
	if #tg>1 then
		-- 向自己发送选择提示：请选择给对方确认的卡。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		tc=tg:Select(tp,1,1,nil):GetFirst()
	end
	-- 向对方（1-tp）公开确认选中的卡tc。
	Duel.ConfirmCards(1-tp,tc)
	-- 洗切自己的手卡（同时重置手卡公开检测状态）。
	Duel.ShuffleHand(tp)
	-- 将公开确认的卡tc设为当前连锁的处理对象（不取对象的广义关联）。
	Duel.SetTargetCard(tc)
	-- 登记送墓操作信息：预计将这张卡自身（1张）送去墓地。
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,c,1,0,0)
	-- 登记回卡组操作信息：预计将tc（1张）送回卡组。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,tc,1,0,0)
	-- 登记抽卡操作信息：预计由自己从卡组抽1张卡。
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
-- ②效果的结算函数：先确认自身仍与效果关联并成功送入墓地，随后将关联对象tc返回卡组最下面，成功后再抽1张卡。
function c20216608.drop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 若这张卡不再与效果关联、送去墓地失败（数量<=0）或最终未进入墓地，则中断后续处理（不回卡组也不抽卡）。
	if not c:IsRelateToEffect(e) or Duel.SendtoGrave(c,REASON_EFFECT)<=0 or not c:IsLocation(LOCATION_GRAVE) then return end
	-- 获取当前连锁保存的对象卡tc（即先前给对方观看的那1张卡）。
	local tc=Duel.GetFirstTarget()
	-- 确认tc仍与当前效果关联，将其以效果原因放回持有者卡组最下面（SEQ_DECKBOTTOM），并确认实际移动数量大于0且目前确实位于卡组中。
	if tc and tc:IsRelateToEffect(e) and Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)>0 and tc:IsLocation(LOCATION_DECK) then
		-- 满足上述前提后，自己因效果从卡组抽1张卡。
		Duel.Draw(tp,1,REASON_EFFECT)
	end
end
