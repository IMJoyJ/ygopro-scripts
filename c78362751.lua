--しらうおの軍貫
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己场上有着「舍利军贯」或者有「舍利军贯」在作为超量素材中的超量怪兽存在的场合才能发动。这张卡从手卡特殊召唤。
-- ②：自己主要阶段才能发动。从手卡把「银鱼军贯」以外的1只「军贯」怪兽特殊召唤。那之后，可以从自己的卡组·墓地选「舍利军贯」任意数量用喜欢的顺序在卡组最上面放置。
function c78362751.initial_effect(c)
	-- 对应效果原文：“这个卡名的①②的效果1回合各能使用1次。①：自己场上有着「舍利军贯」或者有「舍利军贯」在作为超量素材中的超量怪兽存在的场合才能发动。这张卡从手卡特殊召唤。”
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(78362751,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,78362751)
	e1:SetCondition(c78362751.spcon)
	e1:SetTarget(c78362751.sptg)
	e1:SetOperation(c78362751.spop)
	c:RegisterEffect(e1)
	-- 对应效果原文：“这个卡名的①②的效果1回合各能使用1次。②：自己主要阶段才能发动。从手卡把「银鱼军贯」以外的1只「军贯」怪兽特殊召唤。那之后，可以从自己的卡组·墓地选「舍利军贯」任意数量用喜欢的顺序在卡组最上面放置。”（注：第19行 SetCategory 重复相加 CATEGORY_TODECK 导致位进位污染，详见第19行诊断。）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(78362751,1))
	-- 【真实缺陷 / LUA111 & 关联 YGO402】代码使用 + 重复相加了 CATEGORY_TODECK（查 ocgcore/effect.h：CATEGORY_TODECK=0x10，CATEGORY_TOGRAVE=0x20，CATEGORY_SPECIAL_SUMMON=0x200，CATEGORY_GRAVE_ACTION=0x800）。由于 0x10+0x10=0x20，实际掩码变为 0x200+0x20+0x800=0xA20，不仅完全丢失了 CATEGORY_TODECK（直接导致第70行触发 YGO402），还错误污染了相邻位 CATEGORY_TOGRAVE！影响：所有检测 SetCategory 是否含回卡组/送墓地的效果与判定都会误判。正确思路：删除重复项并改用按位或 |，即 e2:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK|CATEGORY_GRAVE_ACTION)。
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK+CATEGORY_TODECK+CATEGORY_GRAVE_ACTION)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,78362752)
	e2:SetTarget(c78362751.sptg2)
	e2:SetOperation(c78362751.spop2)
	c:RegisterEffect(e2)
end
-- 过滤函数：筛选自己场上表侧表示（非里侧）的「舍利军贯」，或者表侧表示的超量怪兽且其超量素材中含有「舍利军贯」的怪兽。
function c78362751.cfilter(c)
	if c:IsFacedown() then return false end
	local oc=c:GetOverlayGroup()
	return c:IsCode(24639891) or c:IsType(TYPE_XYZ) and oc and oc:IsExists(Card.IsCode,1,nil,24639891)
end
-- 效果①的发动条件函数：检测自己怪兽区是否存在满足 cfilter 的怪兽。
function c78362751.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查自己怪兽区是否至少存在1只表侧表示的「舍利军贯」或持有「舍利军贯」作为超量素材的超量怪兽。
	return Duel.IsExistingMatchingCard(c78362751.cfilter,tp,LOCATION_MZONE,0,1,nil)
end
-- 效果①的目标函数：检查自己怪兽区是否有空位且这张卡自身可以特殊召唤，并登记特殊召唤操作信息。
function c78362751.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区有至少1个可用空位（与下一行共同校验自身能否特殊召唤）。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 设置操作信息：本次效果预计特殊召唤这张卡本身（数量1）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果①的处理函数：若这张卡仍与效果关联，则将其以表侧表示特殊召唤到自己场上。
function c78362751.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上。
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 过滤函数：筛选「银鱼军贯」以外、卡名含「军贯」字段（0x166）且可以特殊召唤的怪兽。
function c78362751.spfilter(c,e,tp)
	return c:IsSetCard(0x166) and not c:IsCode(78362751) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果②的目标函数：检查自己怪兽区是否有空位且手卡中存在符合 spfilter 的「军贯」怪兽。
function c78362751.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动条件检查：确认自己怪兽区有至少1个可用空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 确认手卡中存在至少1只「银鱼军贯」以外的可特殊召唤的「军贯」怪兽。
		and Duel.IsExistingMatchingCard(c78362751.spfilter,tp,LOCATION_HAND,0,1,nil,e,tp) end
	-- 设置操作信息：预计从自己手卡特殊召唤1只怪兽（具体对象未确定）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND)
end
-- 过滤函数：筛选卡号为24639891（「舍利军贯」）且可以返回卡组的卡。
function c78362751.filter(c)
	return c:IsCode(24639891) and c:IsAbleToDeck()
end
-- 效果②的处理函数：从手卡特殊召唤1只「银鱼军贯」以外的「军贯」怪兽；成功后再询问是否从卡组·墓地选任意数量「舍利军贯」按喜欢的顺序置于卡组最上方。
function c78362751.spop2(e,tp,eg,ep,ev,re,r,rp)
	-- 效果处理时复核自己怪兽区是否仍有空位，没有则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<1 then return end
	-- 向玩家发送选择提示信息“请选择要特殊召唤的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 让玩家从自己手卡选择1只符合条件的「军贯」怪兽。
	local g=Duel.SelectMatchingCard(tp,c78362751.spfilter,tp,LOCATION_HAND,0,1,1,nil,e,tp)
	-- 若成功选到怪兽且将其以表侧表示特殊召唤成功，则继续执行后续“那之后”的处理。
	if #g>0 and Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)~=0 then
		-- 获取自己墓地与卡组中所有可返回卡组、且墓地部分不受王家长眠之谷效果阻拦的「舍利军贯」。
		local sg=Duel.GetMatchingGroup(aux.NecroValleyFilter(c78362751.filter),tp,LOCATION_GRAVE+LOCATION_DECK,0,nil)
		-- 若存在候选的「舍利军贯」，询问玩家是否要将「舍利军贯」放到卡组最上方。
		if #sg>0 and Duel.SelectYesNo(tp,aux.Stringid(78362751,2)) then  --"是否选「舍利军贯」在卡组最上面放置？"
			-- 向玩家发送选择提示信息“请选择要返回卡组的卡”。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)  --"请选择要返回卡组的卡"
			local dg=sg:Select(tp,1,#sg,nil)
			-- 中断效果处理时点，使后续返回/放置卡组顶的操作视为与前面的特殊召唤不同时发生（符合“那之后”文本）。
			Duel.BreakEffect()
			local tc=dg:GetFirst()
			while tc do
				if tc:IsLocation(LOCATION_GRAVE) then
					-- 【受第19行缺陷连带 / YGO402】将墓地中选中的「舍利军贯」以效果原因放回持有者卡组最上方；由于第19行 SetCategory 重复相加 CATEGORY_TODECK 进位变成了 CATEGORY_TOGRAVE（丢失了 0x10），引擎在此正确报出 YGO402（未包含 CATEGORY_TODECK），属真实缺陷而非误报。应修正第19行为 CATEGORY_SPECIAL_SUMMON|CATEGORY_TODECK|CATEGORY_GRAVE_ACTION。
					Duel.SendtoDeck(tc,nil,SEQ_DECKTOP,REASON_EFFECT)
				end
				-- 将卡组中的这张「舍利军贯」移动到卡组最上方（对刚从墓地回到卡组顶的卡则为冗余调用）。
				Duel.MoveSequence(tc,SEQ_DECKTOP)
				tc=dg:GetNext()
			end
			-- 让玩家对卡组最上方刚放置的 #dg 张「舍利军贯」按喜欢的顺序重新排序。
			Duel.SortDecktop(tp,tp,#dg)
		end
	end
end
