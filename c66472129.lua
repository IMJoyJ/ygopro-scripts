--ディプシーデビル
-- 效果：
-- 这个卡名的效果1回合只能使用1次。
-- ①：丢弃1张手卡，宣言1个水属性以外的属性才能发动。这张卡从手卡往自己或对方的场上特殊召唤。那之后，这张卡的属性直到回合结束时变成宣言的属性。这个效果在对方场上特殊召唤的场合，可以再把原本属性和宣言的属性不同的1只4星以下的恶魔族怪兽从自己的手卡·墓地往自己场上特殊召唤。这个效果的发动后，直到回合结束时自己不是恶魔族怪兽不能从额外卡组特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册手卡起动的①效果（e1）
function s.initial_effect(c)
	-- 这个卡名的效果1回合只能使用1次。①：丢弃1张手卡，宣言1个水属性以外的属性才能发动。这张卡从手卡往自己或对方的场上特殊召唤。那之后，这张卡的属性直到回合结束时变成宣言的属性。这个效果在对方场上特殊召唤的场合，可以再把原本属性和宣言的属性不同的1只4星以下的恶魔族怪兽从自己的手卡·墓地往自己场上特殊召唤。这个效果的发动后，直到回合结束时自己不是恶魔族怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetCost(s.spcost)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
end
-- ①效果发动代价函数：检查并丢弃手卡中这张卡以外的 1 张可丢弃的卡
function s.spcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 代价检查：自己手卡中是否存在这张卡以外至少 1 张可丢弃的卡
	if chk==0 then return Duel.IsExistingMatchingCard(Card.IsDiscardable,tp,LOCATION_HAND,0,1,e:GetHandler()) end
	-- 支付代价：让玩家 tp 从手卡选择这张卡以外的 1 张卡以代价原因丢弃
	Duel.DiscardHand(tp,Card.IsDiscardable,1,1,REASON_COST+REASON_DISCARD,e:GetHandler())
end
-- ①效果发动准备与属性宣言：检查自己或对方场上有空位能特殊召唤此卡，宣言水属性以外的属性并保存
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 检查自己怪兽区有空位且这张卡能正常特殊召唤到自己场上
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 或检查对方怪兽区有空位且这张卡能以表侧表示特殊召唤到对方场上
		or Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp) end
	-- 向玩家 tp 发送选择提示：请选择要宣言的属性
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATTRIBUTE)  --"请选择要宣言的属性"
	-- 让玩家 tp 从除水属性以外的所有属性中宣言 1 个属性
	local att=Duel.AnnounceAttribute(tp,1,ATTRIBUTE_ALL&~ATTRIBUTE_WATER)
	e:SetLabel(att)
	-- 登记特殊召唤操作信息：预计特殊召唤这张卡自身（1 张）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 追加特召过滤函数：检查卡片是否为原本属性与宣言属性不同的 4 星以下恶魔族怪兽，且能被当前效果特殊召唤
function s.spfilter(c,e,tp,att)
	return c:IsRace(RACE_FIEND) and c:IsLevelBelow(4)
		and c:GetOriginalAttribute()~=att
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- ①效果处理函数：选择往自己或对方场上特殊召唤此卡并变更属性；若特召到对方场上，可再从手卡·墓地特召 1 只符合条件的恶魔族怪兽
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实脚本缺陷 YGO356】顶层早退 return 会跳过函数尾部（77-84 行）的回合自肃 Duel.RegisterEffect(e1,tp)。按 OCG 规则，「这个效果的发动后，直到回合结束时自己不是恶魔族怪兽不能从额外卡组特殊召唤」属于发动后的无条件回合限制，即使处理时此卡已不在手卡/不与效果相关也仍应适用；应将 39-76 行包裹在 if c:IsRelateToEffect(e) then ... end 中，保证尾部自肃始终注册。
	if not c:IsRelateToEffect(e) then return end
	-- 检查处理时自己怪兽区是否有空位且此卡能否正常特殊召唤到自己场上
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
	-- 检查处理时对方怪兽区是否有空位且此卡能否以表侧表示特殊召唤到对方场上
	local b2=Duel.GetLocationCount(1-tp,LOCATION_MZONE)>0 and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP,1-tp)
	local op=-1
	if b1 and b2 then
		-- 双方均有空位时，让玩家 tp 选择在自己场上（0）还是对方场上（1）特殊召唤
		op=Duel.SelectOption(tp,aux.Stringid(id,1),aux.Stringid(id,2))  --"在自己场上特殊召唤/在对方场上特殊召唤"
	elseif b1 then
		-- 仅自己有空位时，让玩家 tp 确认「在自己场上特殊召唤」（0）
		op=Duel.SelectOption(tp,aux.Stringid(id,1))  --"在自己场上特殊召唤"
	elseif b2 then
		-- 仅对方有空位时，让玩家 tp 确认「在对方场上特殊召唤」（映射为 1）
		op=Duel.SelectOption(tp,aux.Stringid(id,2))+1  --"在对方场上特殊召唤"
	else
		-- 双方均无空位或无法特殊召唤时，按规则将手卡的这张卡送去墓地
		Duel.SendtoGrave(c,REASON_RULE)
	end
	local sp=nil
	if op==0 then
		-- 使用分解特召步骤在自己场上以表侧表示特殊召唤这张卡
		sp=Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP)
	elseif op==1 then
		-- 使用分解特召步骤在对方场上以表侧表示特殊召唤这张卡
		sp=Duel.SpecialSummonStep(c,0,tp,1-tp,false,false,POS_FACEUP)
	end
	local att=e:GetLabel()
	if sp~=nil then
		-- 那之后，这张卡的属性直到回合结束时变成宣言的属性。（给这张卡注册改变属性的单一效果，重置包含回合结束）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_ATTRIBUTE)
		e1:SetValue(att)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
	-- 若执行了 SpecialSummonStep（op>=0），则调用 SpecialSummonComplete 完成特殊召唤流程
	if op>=0 then Duel.SpecialSummonComplete() end
	-- 若特殊召唤到了对方场上（op==1），检查排除此卡后自己怪兽区是否仍有空位
	if op==1 and Duel.GetMZoneCount(tp,e:GetHandler())>0
		-- 检查自己手卡·墓地是否存在不受王家长眠之谷影响的、符合条件的恶魔族怪兽
		and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,nil,e,tp,att)
		-- 询问玩家 tp 是否再从手卡·墓地特殊召唤符合条件的恶魔族怪兽
		and Duel.SelectYesNo(tp,aux.Stringid(id,3)) then  --"是否再把恶魔族怪兽特殊召唤？"
		-- 向玩家 tp 发送选择提示：请选择要特殊召唤的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家 tp 从手卡·墓地选择 1 只符合条件且不受王家长眠之谷影响的恶魔族怪兽
		local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.spfilter),tp,LOCATION_HAND+LOCATION_GRAVE,0,1,1,nil,e,tp,att)
		if g:GetCount()>0 then
			-- 插入处理断点，使前后两次特殊召唤视为不同时处理
			Duel.BreakEffect()
			-- 将选中的恶魔族怪兽以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
		end
	end
	-- 这个效果的发动后，直到回合结束时自己不是恶魔族怪兽不能从额外卡组特殊召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetTargetRange(1,0)
	e1:SetTarget(s.splimit)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 向玩家 tp 注册持续到回合结束时的额外卡组特殊召唤限制效果
	Duel.RegisterEffect(e1,tp)
end
-- 特召限制过滤函数：禁止玩家 tp 从额外卡组特殊召唤非恶魔族怪兽
function s.splimit(e,c)
	return not c:IsRace(RACE_FIEND) and c:IsLocation(LOCATION_EXTRA)
end
