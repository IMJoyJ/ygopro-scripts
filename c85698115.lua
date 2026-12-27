--幽世離レ
-- 效果：
-- ①：以对方墓地1只怪兽为对象才能发动。那只怪兽在对方场上特殊召唤。那之后，可以把对方场上1只怪兽除外。那个场合，再让对方的除外状态的1只怪兽回到墓地。
-- ②：把这个回合没有送去墓地的这张卡从墓地除外，以自己墓地1只1星怪兽为对象才能发动。那只怪兽回到卡组。那之后，可以从卡组把「常世离」「现世离」「幽世离」的其中1张在自己场上盖放。
local s,id,o=GetID()
-- 初始化卡片效果：注册发动时拉对方墓地怪兽并可选除外对方场上怪兽的①效果（e1），以及墓地除外自身回收1星怪兽并盖放系列卡的②效果（e2）
function c85698115.initial_effect(c)
	-- ①：以对方墓地1只怪兽为对象才能发动。那只怪兽在对方场上特殊召唤。那之后，可以把对方场上1只怪兽除外。那个场合，再让对方的除外状态的1只怪兽回到墓地。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	-- 【真实缺陷/YGO323】在同一线性代码块中对效果 e1 重复调用了 SetCode(EVENT_FREE_CHAIN)（此前第10行已设置过相同的 EVENT_FREE_CHAIN），后一次调用会直接覆盖前值（ocgcore 中不会自动合并）。影响：因两次参数相同，运行时暂无功能差异，但属于冗余/误写代码，存在维护隐患。正确写法：删除多余的第13行。
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：把这个回合没有送去墓地的这张卡从墓地除外，以自己墓地1只1星怪兽为对象才能发动。那只怪兽回到卡组。那之后，可以从卡组把「常世离」「现世离」「幽世离」的其中1张在自己场上盖放。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_TODECK+CATEGORY_SSET)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	-- 设置②效果的发动条件为 aux.exccon（这张卡送去墓地的回合不能发动）
	e2:SetCondition(aux.exccon)
	-- 设置②效果的发动代价为 aux.bfgcost（把墓地的这张卡除外）
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.tdtg)
	e2:SetOperation(s.tdop)
	c:RegisterEffect(e2)
end
-- ①效果的对象过滤函数：检查怪兽是否可以被特殊召唤到对方（1-tp）场上
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
end
-- ①效果的发动检测与取对象函数：校验对象合法性、对方怪兽区空位及对方墓地是否存在可特召怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(1-tp) and s.spfilter(chkc,e,tp) end
	-- 检查对方怪兽区是否至少有1个空位
	if chk==0 then return Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查对方墓地是否存在至少1只满足 s.spfilter 的怪兽可作为对象
		and Duel.IsExistingTarget(s.spfilter,tp,0,LOCATION_GRAVE,1,nil,e,tp) end
	-- 向自己玩家发送提示消息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从对方墓地选择1只满足 s.spfilter 的怪兽并设为连锁对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,0,LOCATION_GRAVE,1,1,nil,e,tp)
	-- 登记本次连锁的特殊召唤操作信息（目标为所选的1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
end
-- ①效果的回墓过滤函数：检查对方除外状态的表侧表示怪兽
function s.rtfilter(c)
	return c:IsType(TYPE_MONSTER) and c:IsFaceup()
end
-- ①效果的处理函数：特殊召唤对象到对方场上后，可选除外对方场上1只怪兽，若成功除外则再选对方除外区1只表侧怪兽回到墓地（注意 SetCategory 漏写 CATEGORY_REMOVE）
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第1个对象卡
	local tc=Duel.GetFirstTarget()
	-- 若对象仍与效果关联，则将其表侧特殊召唤到对方场上并判断是否成功
	if tc:IsRelateToEffect(e) and Duel.SpecialSummon(tc,0,tp,1-tp,false,false,POS_FACEUP)~=0 then
		-- 获取对方怪兽区所有可被除外的怪兽组
		local g=Duel.GetMatchingGroup(Card.IsAbleToRemove,tp,0,LOCATION_MZONE,nil)
		-- 若对方场上有可除外怪兽，则询问玩家是否选1只除外
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,0)) then  --"是否选怪兽除外？"
			-- 向自己玩家发送提示消息：请选择要除外的卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
			local sg=g:Select(tp,1,1,nil)
			-- 为玩家选择的要除外的怪兽 sg 播放选定动画提示
			Duel.HintSelection(sg)
			-- 【真实缺陷/YGO402】以效果原因表侧除外 sg 并判断是否成功；但发动型效果 e1 的 SetCategory 仅设置了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE（且未包含后续可能的 CATEGORY_TOGRAVE）。影响：依赖操作分类检测除外/回墓效果的卡片可能无法正确判定或响应此效果。正确写法：至少应包含 CATEGORY_SPECIAL_SUMMON+CATEGORY_REMOVE。
			if Duel.Remove(sg,POS_FACEUP,REASON_EFFECT)~=0 then
			-- 获取对方除外区所有表侧表示的怪兽组 s.rtfilter
			local rg=Duel.GetMatchingGroup(s.rtfilter,tp,0,LOCATION_REMOVED,nil)
				if rg:GetCount()>0 then
					-- 向自己玩家发送提示消息：请选择要送去墓地的卡
					Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
					local fg=rg:Select(tp,1,1,nil)
					-- 为玩家选择的要回墓的怪兽 fg 播放选定动画提示
					Duel.HintSelection(fg)
					-- 以效果返回原因（REASON_EFFECT+REASON_RETURN）将所选除外怪兽送回墓地
					Duel.SendtoGrave(fg,REASON_EFFECT+REASON_RETURN)
				end
			end
		end
	end
end
-- ②效果的对象过滤函数：检查是否为等级1且可返回卡组的怪兽
function s.rfilter(c)
	return c:IsLevel(1) and c:IsAbleToDeck()
end
-- ②效果的盖放过滤函数：检查是否为「现世离」「常世离」或「幽世离」（id），未被禁止且可盖放
function s.stfilter(c)
	return c:IsCode(63086455,11110218,id) and not c:IsForbidden() and c:IsSSetable()
end
-- ②效果的发动检测与取对象函数：校验对象合法性及自己墓地是否存在1星怪兽，并选择对象登记回卡组操作信息
function s.tdtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.rfilter(chkc) end
	-- 检查自己墓地是否存在至少1只满足 s.rfilter 的1星怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(s.rfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- 向自己玩家发送提示消息：请选择要返回卡组的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
	-- 让玩家从自己墓地选择1只满足 s.rfilter 的1星怪兽并设为连锁对象
	local g=Duel.SelectTarget(tp,s.rfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 登记本次连锁的返回卡组操作信息（目标为所选的1只怪兽）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,g,1,0,0)
end
-- ②效果的处理函数：将对象1星怪兽洗回卡组（确认已回到卡组/额外卡组），中断效果后可选从卡组盖放1张「现世离」「常世离」「幽世离」
function s.tdop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的第1个对象卡
	local rc=Duel.GetFirstTarget()
	-- 若对象仍与效果关联则洗回卡组（SEQ_DECKSHUFFLE），并确认其当前位置在卡组或额外卡组
	if rc:IsRelateToEffect(e) and Duel.SendtoDeck(rc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 and rc:IsLocation(LOCATION_DECK+LOCATION_EXTRA) then
		-- 中断当前效果（Duel.BreakEffect），使后续盖放处理视为不同时处理
		Duel.BreakEffect()
		-- 获取自己卡组中所有满足 s.stfilter 的可盖放「离」魔法陷阱卡组
		local g=Duel.GetMatchingGroup(s.stfilter,tp,LOCATION_DECK,0,nil)
		-- 若存在可盖放卡片，则询问玩家是否从卡组盖放1张
		if g:GetCount()>0 and Duel.SelectYesNo(tp,aux.Stringid(id,1))then  --"是否从卡组盖放？"
		-- 向自己玩家发送提示消息：请选择要盖放的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
		local sg=g:Select(tp,1,1,nil)
			-- 将玩家选中的卡片盖放到自己场上
			Duel.SSet(tp,sg)
		end
	end
end
