--禁呪アラマティア
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己主要阶段才能发动。在自己或者对方场上把1只「勇者衍生物」（天使族·地·4星·攻/守2000）特殊召唤。那之后，选自己1张手卡送去墓地。这个效果发动的回合，自己若非「勇者衍生物」以及有那个衍生物名记述的怪兽则不能特殊召唤。
-- ②：自己场上的怪兽被战斗·效果破坏的场合才能发动。在自己或者对方场上把1只「勇者衍生物」特殊召唤。
function c34690953.initial_effect(c)
	-- 在卡片上记录记述了「勇者衍生物」(3285552) 的卡名，供 aux.IsCodeOrListed 等相关检索/过滤效果判定
	aux.AddCodeList(c,3285552)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：自己主要阶段才能发动。在自己或者对方场上把1只「勇者衍生物」（天使族·地·4星·攻/守2000）特殊召唤。那之后，选自己1张手卡送去墓地。（注意缺陷：e2 的 SetCategory 漏标了 CATEGORY_TOGRAVE，tktg 也未设置对应 SetOperationInfo，详见第 84 行诊断）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(34690953,0))
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,34690953)
	e2:SetCost(c34690953.tkcost)
	e2:SetTarget(c34690953.tktg)
	e2:SetOperation(c34690953.tkop)
	c:RegisterEffect(e2)
	-- ②：自己场上的怪兽被战斗·效果破坏的场合才能发动。在自己或者对方场上把1只「勇者衍生物」特殊召唤。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(34690953,1))  --"特殊召唤衍生物"
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_DESTROYED)
	e3:SetRange(LOCATION_SZONE)
	e3:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,34690954)
	e3:SetCondition(c34690953.spcon)
	e3:SetTarget(c34690953.sptg)
	e3:SetOperation(c34690953.spop)
	c:RegisterEffect(e3)
	-- 为当前卡注册自定义特殊召唤活动计数器，记录玩家本回合是否特殊召唤过「勇者衍生物」或有其卡名记述以外的怪兽
	Duel.AddCustomActivityCounter(34690953,ACTIVITY_SPSUMMON,c34690953.counterfilter)
end
-- 自定义活动计数器的过滤函数，判断怪兽是否为「勇者衍生物」或效果文本中记述了该衍生物名的怪兽
function c34690953.counterfilter(c)
	-- 返回卡片 c 是否为「勇者衍生物」(3285552) 或卡文中记述了该卡名
	return aux.IsCodeOrListed(c,3285552)
end
-- ①效果的发动代价函数：检查本回合自肃前置条件，并在发动时施加本回合的特殊召唤誓约限制
function c34690953.tkcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动前检查本回合玩家 tp 是否未曾特殊召唤过「勇者衍生物」及有其记述的怪兽以外的怪兽
	if chk==0 then return Duel.GetCustomActivityCount(34690953,tp,ACTIVITY_SPSUMMON)==0 end
	-- 这个效果发动的回合，自己若非「勇者衍生物」以及有那个衍生物名记述的怪兽则不能特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetTarget(c34690953.splimit)
	-- 在场上注册本回合生效的特殊召唤限制效果 e1，作用于玩家 tp
	Duel.RegisterEffect(e1,tp)
end
-- 特殊召唤限制的过滤函数：返回 true 表示禁止该怪兽被特殊召唤
function c34690953.splimit(e,c)
	return not c34690953.counterfilter(c)
end
-- ①效果的发动检查与操作信息设置：判定至少一方怪兽区有空位且能特召衍生物，同时手卡有可送去墓地的卡
function c34690953.tktg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少 1 个空位
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己能否在自己场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH)
	-- 检查对方怪兽区是否存在至少 1 个空位
	local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查自己能否在对方场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH,POS_FACEUP,1-tp)
	if chk==0 then return (b1 or b2)
		-- 检查自己手卡中是否存在至少 1 张可以送去墓地的卡
		and Duel.IsExistingMatchingCard(Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,nil) end
	-- 设置操作信息：预计处理 1 个衍生物效果（CATEGORY_TOKEN）
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 设置操作信息：预计由玩家 tp 特殊召唤 1 只怪兽（此处第 5 参仅写了 tp，未覆盖对方场上情况）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,0)
end
-- ①效果的处理函数：选择特召位置并在场上特殊召唤「勇者衍生物」，成功后从手卡选 1 张卡送去墓地（注意缺陷：第 84 行调用了 Duel.SendtoGrave，但 e2 的 SetCategory 漏标了 CATEGORY_TOGRAVE）
function c34690953.tkop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新检查自己怪兽区是否存在至少 1 个空位
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 重新检查自己能否在自己场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH)
	-- 重新检查对方怪兽区是否存在至少 1 个空位
	local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 重新检查自己能否在对方场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH,POS_FACEUP,1-tp)
	local sel=0
	if b1 or b2 then
		if b1 and b2 then
			-- 若自己和对方场上均可特殊召唤，则弹出选项让玩家选择将衍生物特殊召唤到哪一方场上
			sel=Duel.SelectOption(tp,aux.Stringid(34690953,2),aux.Stringid(34690953,3))  --"在自己场上特殊召唤/在对方场上特殊召唤"
		elseif b2 then
			sel=1
		end
		local to=tp
		if sel==1 then to=1-tp end
		-- 创建 1 张卡号为 34690954 的「勇者衍生物」卡片实例
		local token=Duel.CreateToken(tp,34690954)
		-- 将创建的衍生物以表侧表示特殊召唤到选定玩家 to 的场上，并确认特殊召唤成功
		if Duel.SpecialSummon(token,0,tp,to,false,false,POS_FACEUP)>0 then
			-- 提示玩家 tp 选择要送去墓地的手卡
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
			-- 让玩家 tp 从自己手卡中选择 1 张可以送去墓地的卡
			local g=Duel.SelectMatchingCard(tp,Card.IsAbleToGrave,tp,LOCATION_HAND,0,1,1,nil)
			if #g>0 then
				-- 中断当前效果，使之后的送去墓地处理与前面的特殊召唤衍生物视为不同时处理
				Duel.BreakEffect()
				-- 将选中的手卡以效果原因送去墓地。【真实缺陷/YGO402】发动型效果 e2 的 Operation 调用了 Duel.SendtoGrave，且①效果原文与发动前检查均包含手卡送墓，但第 15 行 e2:SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN，遗漏了 CATEGORY_TOGRAVE（同时 tktg 也漏设对应 SetOperationInfo），可能导致依赖分类或操作信息判定的连锁检测失真；应在 e2:SetCategory 中补上 CATEGORY_TOGRAVE 并在 tktg 补充 Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,nil,1,tp,LOCATION_HAND)。
				Duel.SendtoGrave(g,REASON_EFFECT)
			end
		end
	end
end
-- 破坏事件过滤函数：判断卡片是否因战斗或效果被破坏，且破坏前在玩家 tp 的怪兽区域
function c34690953.cfilter(c,tp)
	return c:IsReason(REASON_BATTLE+REASON_EFFECT) and c:IsPreviousLocation(LOCATION_MZONE) and c:IsPreviousControler(tp)
end
-- ②效果的发动条件：检查本次破坏事件组 eg 中是否存在符合条件的自己场上怪兽
function c34690953.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c34690953.cfilter,1,nil,tp)
end
-- ②效果的发动检查与操作信息设置：判定自己或对方至少一方能特殊召唤「勇者衍生物」
function c34690953.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少 1 个空位
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 检查自己能否在自己场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH)
	-- 检查对方怪兽区是否存在至少 1 个空位
	local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 检查自己能否在对方场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH,POS_FACEUP,1-tp)
	if chk==0 then return b1 or b2 end
	-- 设置操作信息：预计处理 1 个衍生物效果（CATEGORY_TOKEN）
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 设置操作信息：预计在双方任意玩家场上特殊召唤 1 只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,PLAYER_ALL,0)
end
-- ②效果的处理函数：选择自己或对方场上，将 1 只「勇者衍生物」特殊召唤
function c34690953.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 重新检查自己怪兽区是否存在至少 1 个空位
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 重新检查自己能否在自己场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH)
	-- 重新检查对方怪兽区是否存在至少 1 个空位
	local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0
		-- 重新检查自己能否在对方场上以表侧表示特殊召唤「勇者衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,3285552,0,TYPES_TOKEN_MONSTER,2000,2000,4,RACE_FAIRY,ATTRIBUTE_EARTH,POS_FACEUP,1-tp)
	local sel=0
	if b1 or b2 then
		if b1 and b2 then
			-- 若双方场上均可特殊召唤，则弹出选项让玩家选择将衍生物特殊召唤到哪一方场上
			sel=Duel.SelectOption(tp,aux.Stringid(34690953,2),aux.Stringid(34690953,3))  --"在自己场上特殊召唤/在对方场上特殊召唤"
		elseif b2 then
			sel=1
		end
		local to=tp
		if sel==1 then to=1-tp end
		-- 创建 1 张卡号为 34690954 的「勇者衍生物」卡片实例
		local token=Duel.CreateToken(tp,34690954)
		-- 将衍生物以表侧表示特殊召唤到选定玩家 to 的场上
		Duel.SpecialSummon(token,0,tp,to,false,false,POS_FACEUP)
	end
end
