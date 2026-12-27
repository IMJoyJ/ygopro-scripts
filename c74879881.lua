--ミミックリル
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：自己主要阶段才能发动。自己卡组最上面的卡翻开，那是怪兽的场合，那只怪兽特殊召唤，这张卡回到持有者卡组最下面。不是的场合或者不能特殊召唤的场合，那张卡回到卡组最下面。这个效果特殊召唤的怪兽在结束阶段回到持有者卡组最下面。
function c74879881.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：自己主要阶段才能发动。自己卡组最上面的卡翻开，那是怪兽的场合，那只怪兽特殊召唤，这张卡回到持有者卡组最下面。不是的场合或者不能特殊召唤的场合，那张卡回到卡组最下面。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(74879881,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,74879881)
	e1:SetTarget(c74879881.sptg)
	e1:SetOperation(c74879881.spop)
	c:RegisterEffect(e1)
end
-- 发动目标检测函数（【缺陷】漏设 SetOperationInfo 导致灰流丽无法连锁；且据官方裁定本卡在不能特召时也能发动，此处误加了 IsPlayerCanSpecialSummon、GetLocationCount>0 及 63060238 限制，正确思路应仅检查 GetFieldGroupCount>0 并补充操作信息）
function c74879881.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查（chk==0）：检测玩家是否能特殊召唤怪兽（【与裁定不符】官方 FAQ 明确规定不能特殊召唤怪兽的状况下也能发动此效果，不应以此阻断发动）
	if chk==0 then return Duel.IsPlayerCanSpecialSummon(tp)
		-- 检查自己主要怪兽区是否有至少1个空位（【与裁定不符】官方 FAQ 规定无法特召时仍可发动，翻开后若不能特召则回卡组底）
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查玩家是否受到卡号 63060238 相关效果限制影响；此处同样属于不必要的发动限制
		and not Duel.IsPlayerAffectedByEffect(tp,63060238)
		-- 检查自己卡组是否至少还有1张卡可供翻开
		and Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>0 end
end
-- 效果处理：翻开卡组最上方1张卡，可特殊召唤则特召并注册结束阶段回卡组底效果同时让自身回卡组底，否则将翻开的卡移至卡组底
function c74879881.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若效果处理时自己卡组已无卡，则直接结束处理
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	-- 翻开并向双方确认自己卡组最上方的1张卡
	Duel.ConfirmDecktop(tp,1)
	-- 获取自己卡组最上方的1张卡组成卡片组 g
	local g=Duel.GetDecktopGroup(tp,1)
	local tc=g:GetFirst()
	if tc:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		-- 禁用紧接着下一次操作的自动洗切卡组检测，避免破坏卡组顺序
		Duel.DisableShuffleCheck()
		-- 【真实缺陷/YGO266】本效果包含从卡组特殊召唤怪兽，但 c74879881.sptg 中未调用 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)，会导致《灰流丽》等检测卡组特召操作信息的卡片无法连锁发动。注：卡文不含卡组送墓，故无需声明 CATEGORY_DECKDES；正确思路应在 sptg 中补充 SetOperationInfo 标注 LOCATION_DECK。本行实际执行：将翻开的怪兽以表侧表示特殊召唤到自己场上，成功则进入后续处理
		if Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)~=0 then
			local c=e:GetHandler()
			local fid=c:GetFieldID()
			tc:RegisterFlagEffect(74879881,RESET_EVENT+RESETS_STANDARD,0,1,fid)
			-- 这个效果特殊召唤的怪兽在结束阶段回到持有者卡组最下面。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
			e1:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
			e1:SetCode(EVENT_PHASE+PHASE_END)
			e1:SetCountLimit(1)
			e1:SetLabel(fid)
			e1:SetLabelObject(tc)
			e1:SetCondition(c74879881.retcon)
			e1:SetOperation(c74879881.retop)
			-- 将该结束阶段强制回卡组底的永续效果 e1 注册为以自己为基准的场地效果
			Duel.RegisterEffect(e1,tp)
			if c:IsRelateToEffect(e) then
				-- 若这张卡仍与当前效果关联，则以效果为原因将其回到持有者卡组最下面
				Duel.SendtoDeck(c,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
			end
		end
	else
		-- 若翻开的卡不是怪兽或无法特殊召唤，则将其直接移动到卡组最下面
		Duel.MoveSequence(tc,SEQ_DECKBOTTOM)
	end
end
-- 结束阶段回卡组底的条件检测：若目标怪兽的标记值与记录的 fid 不一致（如已离场或被盖过），则重置此效果并返回 false
function c74879881.retcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	if tc:GetFlagEffectLabel(74879881)~=e:GetLabel() then
		e:Reset()
		return false
	else return true end
end
-- 结束阶段回卡组底的处理函数：将之前特殊召唤的怪兽送回卡组底
function c74879881.retop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	-- 以效果为原因将记录的怪兽 tc 回到持有者卡组最下面
	Duel.SendtoDeck(tc,nil,SEQ_DECKBOTTOM,REASON_EFFECT)
end
